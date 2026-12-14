//  Copyright © AndreyLysikov
//  SPDX-License-Identifier: Apache-2.0

import Foundation
import NIOHTTP1
import Testing
@testable import Bridge

actor FakeSettingsWebHandler: SettingsWebHandler {
    var settings = Data(#"{"info":{"version":"0.1"}}"#.utf8)
    var saved: Data?
    var saveResult = true

    func webSettings() async -> Data {
        settings
    }

    func saveWebSettings(_ data: Data) async -> Bool {
        saved = data
        return saveResult
    }
}

private func webRequest(
    _ method: HTTPMethod,
    uri: String = "/api/settings",
    contentType: String? = nil
) -> HTTPRequestHead {
    var request = HTTPRequestHead(version: .http1_1, method: method, uri: uri)
    if let contentType {
        request.headers.add(name: "Content-Type", value: contentType)
    }
    return request
}

@Test func servesTheSettingsPageWithWirenBoardPreferences() async {
    let response = await SettingsWebServer.respond(to: webRequest(.GET, uri: "/"), body: [], handler: FakeSettingsWebHandler())
    let html = String(decoding: response.body, as: UTF8.self)
    #expect(response.status == 200)
    #expect(response.contentType == "text/html; charset=utf-8")
    #expect(html.contains("preferences.get(\"language\")"))
    #expect(html.contains("preferences.get(\"theme\")"))
    #expect(html.contains("[data-theme=\"dark\"]"))
    #expect(html.contains("[data-theme=\"bootstrap\"]"))
    #expect(html.contains("systemTheme.addEventListener"))
}

@Test func servesAndSavesSettingsJSON() async throws {
    let handler = FakeSettingsWebHandler()
    let get = await SettingsWebServer.respond(to: webRequest(.GET), body: [], handler: handler)
    #expect(get.status == 200)
    let expected = await handler.settings
    #expect(get.body == expected)

    let payload = Data(#"{"pairing":{"reset":false}}"#.utf8)
    let put = await SettingsWebServer.respond(
        to: webRequest(.PUT, contentType: "application/json; charset=utf-8"), body: Array(payload), handler: handler
    )
    #expect(put.status == 204)
    let saved = await handler.saved
    #expect(saved == payload)
}

@Test func rejectsInvalidWebRequests() async {
    let handler = FakeSettingsWebHandler()
    await handler.setSaveResult(false)
    let wrongType = await SettingsWebServer.respond(to: webRequest(.PUT, contentType: "text/plain"), body: [], handler: handler)
    #expect(wrongType.status == 415)
    let invalid = await SettingsWebServer.respond(
        to: webRequest(.PUT, contentType: "application/json"), body: [], handler: handler
    )
    #expect(invalid.status == 400)
    #expect((await SettingsWebServer.respond(to: webRequest(.GET, uri: "/missing"), body: [], handler: handler)).status == 404)
    #expect((await SettingsWebServer.respond(to: webRequest(.POST), body: [], handler: handler)).status == 405)
}

@Test func savesSettingsThroughTheWebAPI() async throws {
    let h = Harness()
    await h.app.handle(.connected)
    await h.app.refreshDashboards()
    let data = Data(#"{"pairing":{"reset":false},"panel_kitchen":{"enabled":true,"roles":{"light":1}},"advanced":{"mqtt":{"host":"localhost","port":1883}}}"#.utf8)

    #expect(await h.app.saveWebSettings(data))
    #expect(await h.app.currentState.dashboards == ["kitchen"])
    #expect(await h.app.currentState.roles == ["light": .light])
    let saved = try json(await h.page.settings)
    #expect((saved["panel_kitchen"] as? [String: Any])?["enabled"] as? Bool == true)
}

@Test func validatesSettingsFromTheWebAPI() async {
    let h = Harness()
    await h.app.handle(.connected)
    await h.app.refreshDashboards()
    let before = await h.page.settings

    #expect(await h.app.saveWebSettings(Data("not json".utf8)) == false)
    #expect(await h.app.saveWebSettings(Data(#"{"advanced":{"mqtt":{"port":70000}}}"#.utf8)) == false)
    #expect(await h.app.saveWebSettings(Data(#"{"pairing":{},"panel_kitchen":{"roles":{"light":999}}}"#.utf8)) == false)
    #expect(await h.page.settings == before)
}

extension FakeSettingsWebHandler {
    func setSaveResult(_ value: Bool) {
        saveResult = value
    }
}
