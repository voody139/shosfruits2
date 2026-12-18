import Foundation
import WidgetKit

struct WidgetStyleConfig: Codable {
    var theme: AppTheme
    var use24HourFormat: Bool
    var showDate: Bool
}

enum WidgetConfigStore {
    private static let key = "shosfruits.widget.style"

    static func load() -> WidgetStyleConfig {
        guard let defaults = UserDefaults(suiteName: SharedAppGroup.identifier),
              let data = defaults.data(forKey: key),
              let config = try? JSONDecoder().decode(WidgetStyleConfig.self, from: data) else {
            return WidgetStyleConfig(theme: .black, use24HourFormat: true, showDate: true)
        }
        return config
    }

    static func save(_ config: WidgetStyleConfig) {
        guard let defaults = UserDefaults(suiteName: SharedAppGroup.identifier),
              let data = try? JSONEncoder().encode(config) else { return }
        defaults.set(data, forKey: key)
        WidgetCenter.shared.reloadAllTimelines()
    }
}
