//  Copyright © AndreyLysikov
//  SPDX-License-Identifier: Apache-2.0

import Common
#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
import HAPKit
import WBKit

public enum BridgeStatus: Int, CaseIterable, Sendable {
    case loading, waitingForPairing, running, stopped

    var title: Translations {
        switch self {
        case .loading: ["ru": "Загрузка", "en": "Loading"]
        case .waitingForPairing: ["ru": "Ожидание сопряжения", "en": "Waiting for pairing"]
        case .running: ["ru": "Работает", "en": "Running"]
        case .stopped: ["ru": "Остановлен", "en": "Stopped"]
        }
    }
}

struct SettingsFile: Equatable, Codable {
    struct MQTT: Equatable, Codable {
        var host = "localhost"
        var port = 1883
        var username = ""
        var password = ""

        init() {}

        init(from decoder: any Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            host = (try? c.decodeIfPresent(String.self, forKey: .host)) ?? host
            port = (try? c.decodeIfPresent(Int.self, forKey: .port)) ?? port
            username = (try? c.decodeIfPresent(String.self, forKey: .username)) ?? ""
            password = (try? c.decodeIfPresent(String.self, forKey: .password)) ?? ""
        }
    }

    struct Dashboard: Equatable, Codable {
        var enabled = false
        var roles: [String: Int] = [:]

        init(enabled: Bool = false, roles: [String: Int] = [:]) {
            self.enabled = enabled
            self.roles = roles
        }

        init(from decoder: any Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            enabled = (try? c.decodeIfPresent(Bool.self, forKey: .enabled)) ?? false
            roles = (try? c.decodeIfPresent([String: Int].self, forKey: .roles)) ?? [:]
        }
    }

    var mqtt = MQTT()
    var dashboards: [String: Dashboard]?
    var resetPairing = false

    static let panelPrefix = "panel_"

    struct Key: CodingKey {
        let stringValue: String
        var intValue: Int? { nil }
        init(_ string: String) { stringValue = string }
        init?(stringValue: String) { self.stringValue = stringValue }
        init?(intValue: Int) { nil }
    }

    struct Pairing: Codable {
        var reset = false

        init(reset: Bool = false) {
            self.reset = reset
        }

        init(from decoder: any Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            reset = (try? c.decodeIfPresent(Bool.self, forKey: .reset)) ?? false
        }
    }

    struct Advanced: Codable {
        var mqtt: MQTT?
    }

    init() {}

    init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: Key.self)
        let pairing = try? c.decodeIfPresent(Pairing.self, forKey: Key("pairing"))
        resetPairing = pairing?.reset ?? false
        let advanced = try? c.decodeIfPresent(Advanced.self, forKey: Key("advanced"))
        mqtt = advanced?.mqtt ?? MQTT()
        var panels: [String: Dashboard] = [:]
        for key in c.allKeys where key.stringValue.hasPrefix(Self.panelPrefix) {
            panels[String(key.stringValue.dropFirst(Self.panelPrefix.count))] = (try? c.decode(Dashboard.self, forKey: key)) ?? Dashboard()
        }
        dashboards = pairing == nil && panels.isEmpty ? nil : panels
    }

    func encode(to encoder: any Encoder) throws {
        var c = encoder.container(keyedBy: Key.self)
        try c.encode(Pairing(reset: resetPairing), forKey: Key("pairing"))
        for (id, dashboard) in dashboards ?? [:] {
            try c.encode(dashboard, forKey: Key(Self.panelPrefix + id))
        }
        try c.encode(Advanced(mqtt: mqtt), forKey: Key("advanced"))
    }

    func encoded() -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return (try? encoder.encode(self)) ?? Data()
    }

    static func dashboards(from state: BridgeState, config: WebUIConfig) -> [String: Dashboard] {
        var result: [String: Dashboard] = [:]
        for (dashboard, widgets) in SettingsPage.owners(in: config) {
            var roles: [String: Int] = [:]
            for widget in widgets where state.role(of: widget.id) != .auto {
                roles[widget.id] = state.role(of: widget.id).code
            }
            result[dashboard.id] = Dashboard(enabled: state.dashboards.contains(dashboard.id), roles: roles)
        }
        return result
    }
}

struct SettingsPageInfo: Equatable {
    var status: BridgeStatus
    var accessories: Int
    var issues: [WidgetIssue]
    var version: String
    var pinCode: String
    var setupURI: String
    var qrSVG: String?
}

struct SettingsWebModel: Encodable {
    struct Issue: Encodable {
        let title: Translations
    }

    struct Info: Encodable {
        let status: Translations
        let accessories: Int
        let warnings: Int
        let version: String
        let pinCode: String
        let setupURI: String
        let qrSVG: String?
        let issues: [Issue]
    }

    struct Role: Encodable {
        let code: Int
        let title: Translations
    }

    struct Widget: Encodable {
        let id: String
        let name: String
        let role: Int
        let issues: [Issue]
    }

    struct Dashboard: Encodable {
        let id: String
        let name: String
        let enabled: Bool
        let widgets: [Widget]
    }

    let info: Info
    let roles: [Role]
    let dashboards: [Dashboard]
    let mqtt: SettingsFile.MQTT
}

enum SettingsPage {
    static let roles = AccessoryRole.allCases.sorted { $0.code < $1.code }

    static func owners(in config: WebUIConfig) -> [(WebUIConfig.Dashboard, [WebUIConfig.Widget])] {
        var seen = Set<String>()
        return DashboardSelection.dashboards(in: config).map { dashboard in
            let widgets = DashboardSelection.widgets(in: config, selected: [dashboard.id]).filter { seen.insert($0.id).inserted }
            return (dashboard, widgets)
        }
    }

    static func build(info: SettingsPageInfo, config: WebUIConfig?, state: BridgeState, mqtt: SettingsFile.MQTT) -> Data {
        let dashboards = (config.map(owners) ?? []).map { dashboard, widgets in
            SettingsWebModel.Dashboard(
                id: dashboard.id,
                name: dashboard.name,
                enabled: state.dashboards.contains(dashboard.id),
                widgets: widgets.map { widget in
                    SettingsWebModel.Widget(
                        id: widget.id,
                        name: widget.name,
                        role: state.role(of: widget.id).code,
                        issues: info.issues.filter { $0.widget == widget.id }.map { .init(title: $0.issue.title) }
                    )
                }
            )
        }
        let model = SettingsWebModel(
            info: .init(
                status: info.status.title,
                accessories: info.accessories,
                warnings: info.issues.count,
                version: info.version,
                pinCode: info.pinCode,
                setupURI: info.setupURI,
                qrSVG: info.qrSVG,
                issues: info.issues.filter { $0.widget == nil }.map { .init(title: $0.issue.title) }
            ),
            roles: roles.map { .init(code: $0.code, title: $0.title) },
            dashboards: dashboards,
            mqtt: mqtt
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return (try? encoder.encode(model)) ?? Data()
    }
}

public protocol SettingsPageStore: Sendable {
    func readSettings() async -> Data?
    func writeSettings(_ data: Data) async
}

public struct FileSettingsPage: SettingsPageStore {
    let settingsPath: String

    public init(settingsPath: String) {
        self.settingsPath = settingsPath
    }

    public func readSettings() async -> Data? {
        try? Data(contentsOf: URL(fileURLWithPath: settingsPath))
    }

    public func writeSettings(_ data: Data) async {
        let url = URL(fileURLWithPath: settingsPath)
        do {
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try data.write(to: url, options: .atomic)
            try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: settingsPath)
        } catch {
            Log.error("Cannot write \(settingsPath): \(error)")
        }
    }
}

public protocol QRRenderer: Sendable {
    func svg(for text: String) async -> String?
}

public struct QREncodeRenderer: QRRenderer {
    let executable: String

    public init(executable: String = "/usr/bin/qrencode") {
        self.executable = executable
    }

    public func svg(for text: String) async -> String? {
        guard FileManager.default.fileExists(atPath: executable) else { return nil }
        let result = await Subprocess.run(executable, ["-t", "SVG", "-s", "6", "-m", "2", "-o", "-", text])
        guard result.status == 0, let start = result.output.firstRange(of: "<svg") else {
            Log.warning("qrencode failed: \(result.output)")
            return nil
        }
        return String(result.output[start.lowerBound...]).trimmed
    }
}
