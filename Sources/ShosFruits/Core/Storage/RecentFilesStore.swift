import Foundation
import Combine

final class RecentFilesStore: ObservableObject {
    @Published private(set) var recentWallpaperIdentifiers: [String] = []
    @Published private(set) var recentIconIdentifiers: [String] = []

    private let maxEntries = 20
    private let defaults = UserDefaults.standard
    private let wallpaperKey = "shosfruits.recent.wallpapers"
    private let iconKey = "shosfruits.recent.icons"

    init() {
        recentWallpaperIdentifiers = defaults.stringArray(forKey: wallpaperKey) ?? []
        recentIconIdentifiers = defaults.stringArray(forKey: iconKey) ?? []
    }

    func registerWallpaper(_ identifier: String) {
        recentWallpaperIdentifiers = updated(recentWallpaperIdentifiers, adding: identifier)
        defaults.set(recentWallpaperIdentifiers, forKey: wallpaperKey)
    }

    func registerIcon(_ identifier: String) {
        recentIconIdentifiers = updated(recentIconIdentifiers, adding: identifier)
        defaults.set(recentIconIdentifiers, forKey: iconKey)
    }

    private func updated(_ list: [String], adding identifier: String) -> [String] {
        var result = list.filter { $0 != identifier }
        result.insert(identifier, at: 0)
        if result.count > maxEntries {
            result.removeLast(result.count - maxEntries)
        }
        return result
    }
}
