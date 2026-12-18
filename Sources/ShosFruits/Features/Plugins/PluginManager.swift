import Foundation

protocol ShosFruitsPlugin {
    var identifier: String { get }
    var displayName: String { get }
    var version: String { get }
    var requiredPermissions: [String] { get }
}

struct RegisteredPlugin: Identifiable {
    let id: String
    let displayName: String
    let version: String
    let requiredPermissions: [String]
    var isEnabled: Bool
}

final class PluginManager: ObservableObject {
    @Published private(set) var plugins: [RegisteredPlugin]
    private let defaults = UserDefaults.standard
    private let enabledKeyPrefix = "shosfruits.plugin.enabled."

    init() {
        let builtIns: [RegisteredPlugin] = [
            RegisteredPlugin(id: "core.hashing", displayName: "Hashing Tools", version: "1.0.0", requiredPermissions: [], isEnabled: true),
            RegisteredPlugin(id: "core.qrkit", displayName: "QR Kit", version: "1.0.0", requiredPermissions: ["Camera"], isEnabled: true)
        ]
        plugins = builtIns.map { plugin in
            var mutable = plugin
            if defaults.object(forKey: enabledKeyPrefix + plugin.id) != nil {
                mutable.isEnabled = defaults.bool(forKey: enabledKeyPrefix + plugin.id)
            }
            return mutable
        }
    }

    func setEnabled(_ enabled: Bool, for id: String) {
        defaults.set(enabled, forKey: enabledKeyPrefix + id)
        if let index = plugins.firstIndex(where: { $0.id == id }) {
            plugins[index].isEnabled = enabled
        }
    }
}
