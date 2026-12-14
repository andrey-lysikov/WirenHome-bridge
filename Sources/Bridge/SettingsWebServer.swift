//  Copyright © AndreyLysikov
//  SPDX-License-Identifier: Apache-2.0

import Common
#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
import NIOCore
import NIOHTTP1
import NIOPosix

protocol SettingsWebHandler: Sendable {
    func webSettings() async -> Data
    func saveWebSettings(_ data: Data) async -> Bool
}

extension BridgeApp: SettingsWebHandler {}

struct SettingsWebResponse: Sendable {
    let status: Int
    let contentType: String?
    let body: Data

    init(_ status: Int, contentType: String? = nil, body: Data = Data()) {
        self.status = status
        self.contentType = contentType
        self.body = body
    }
}

final class SettingsWebServer: Sendable {
    static let defaultPort = 18080
    static let maxBody = 2 * 1024 * 1024

    private let handler: any SettingsWebHandler

    init(handler: any SettingsWebHandler) {
        self.handler = handler
    }

    func run(port: Int = SettingsWebServer.defaultPort, onListening: @Sendable (Int) async -> Void = { _ in }) async throws {
        let channel = try await ServerBootstrap(group: MultiThreadedEventLoopGroup.singleton)
            .serverChannelOption(ChannelOptions.socketOption(.so_reuseaddr), value: 1)
            .childChannelOption(ChannelOptions.tcpOption(.tcp_nodelay), value: 1)
            .bind(host: "127.0.0.1", port: port) { child in
                child.eventLoop.makeCompletedFuture {
                    try child.pipeline.syncOperations.configureHTTPServerPipeline()
                    return try NIOAsyncChannel<HTTPServerRequestPart, HTTPServerResponsePart>(wrappingChannelSynchronously: child)
                }
            }
        let actualPort = channel.channel.localAddress?.port ?? port
        Log.info("Settings web server listening on 127.0.0.1:\(actualPort)")
        await onListening(actualPort)

        try await withThrowingDiscardingTaskGroup { group in
            try await channel.executeThenClose { inbound in
                for try await connection in inbound {
                    group.addTask {
                        await self.serve(connection)
                    }
                }
            }
        }
    }

    private func serve(_ connection: NIOAsyncChannel<HTTPServerRequestPart, HTTPServerResponsePart>) async {
        do {
            try await connection.executeThenClose { inbound, outbound in
                var request: HTTPRequestHead?
                var body: [UInt8] = []
                var tooLarge = false
                for try await part in inbound {
                    switch part {
                    case .head(let head):
                        request = head
                        body = []
                        tooLarge = false
                    case .body(var chunk):
                        if body.count + chunk.readableBytes > Self.maxBody {
                            tooLarge = true
                        } else if !tooLarge {
                            body += chunk.readBytes(length: chunk.readableBytes) ?? []
                        }
                    case .end:
                        guard let head = request else { return }
                        let response = tooLarge
                            ? SettingsWebResponse(413, contentType: "text/plain; charset=utf-8", body: Data("Request too large".utf8))
                            : await Self.respond(to: head, body: body, handler: handler)
                        var headers = HTTPHeaders()
                        headers.add(name: "Content-Length", value: String(response.body.count))
                        headers.add(name: "Cache-Control", value: "no-store")
                        headers.add(name: "X-Content-Type-Options", value: "nosniff")
                        headers.add(name: "Content-Security-Policy", value: "default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; connect-src 'self'; img-src 'self' data:; base-uri 'none'; form-action 'self'; frame-ancestors 'none'")
                        headers.add(name: "Connection", value: "close")
                        if let contentType = response.contentType {
                            headers.add(name: "Content-Type", value: contentType)
                        }
                        let responseHead = HTTPResponseHead(
                            version: head.version,
                            status: HTTPResponseStatus(statusCode: response.status),
                            headers: headers
                        )
                        try await outbound.write(.head(responseHead))
                        if !response.body.isEmpty {
                            try await outbound.write(.body(.byteBuffer(ByteBuffer(bytes: response.body))))
                        }
                        try await outbound.write(.end(nil))
                        return
                    }
                }
            }
        } catch {
            Log.debug("Settings web connection ended: \(error)")
        }
    }

    static func respond(to request: HTTPRequestHead, body: [UInt8], handler: any SettingsWebHandler) async -> SettingsWebResponse {
        let path = String(request.uri.split(separator: "?", maxSplits: 1).first ?? "/")
        switch (request.method, path) {
        case (.GET, "/"), (.GET, "/index.html"):
            return SettingsWebResponse(200, contentType: "text/html; charset=utf-8", body: Data(SettingsWebAssets.indexHTML.utf8))
        case (.GET, "/api/settings"):
            return SettingsWebResponse(200, contentType: "application/json; charset=utf-8", body: await handler.webSettings())
        case (.PUT, "/api/settings"):
            guard request.headers.first(name: "Content-Type")?.split(separator: ";").first?.trimmed == "application/json" else {
                return SettingsWebResponse(415, contentType: "text/plain; charset=utf-8", body: Data("Expected application/json".utf8))
            }
            guard await handler.saveWebSettings(Data(body)) else {
                return SettingsWebResponse(400, contentType: "text/plain; charset=utf-8", body: Data("Invalid settings".utf8))
            }
            return SettingsWebResponse(204)
        case (.GET, _), (.PUT, _):
            return SettingsWebResponse(404, contentType: "text/plain; charset=utf-8", body: Data("Not found".utf8))
        default:
            return SettingsWebResponse(405, contentType: "text/plain; charset=utf-8", body: Data("Method not allowed".utf8))
        }
    }
}
