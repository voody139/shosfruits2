import SwiftUI
import Combine

final class AppSettingsStore: ObservableObject {
    @AppStorage("shosfruits.theme") private var storedTheme: String = AppTheme.black.rawValue
    @AppStorage("shosfruits.cornerRadius") var cornerRadius: Double = 24
    @AppStorage("shosfruits.transparencyEnabled") var transparencyEnabled: Bool = true
    @AppStorage("shosfruits.animationsEnabled") var animationsEnabled: Bool = true
    @AppStorage("shosfruits.textScale") var textScale: Double = 1.0
    @AppStorage("shosfruits.favoriteTools") private var storedFavoriteTools: String = ""

    var theme: AppTheme {
        get { AppTheme(rawValue: storedTheme) ?? .black }
        set {
            objectWillChange.send()
            storedTheme = newValue.rawValue
        }
    }

    var favoriteToolIdentifiers: [String] {
        get {
            storedFavoriteTools.split(separator: ",").map(String.init)
        }
        set {
            objectWillChange.send()
            storedFavoriteTools = newValue.joined(separator: ",")
        }
    }

    func toggleFavorite(_ identifier: String) {
        var current = Set(favoriteToolIdentifiers)
        if current.contains(identifier) {
            current.remove(identifier)
        } else {
            current.insert(identifier)
        }
        favoriteToolIdentifiers = Array(current)
    }

    func makeSnapshot() -> BackupSnapshot {
        BackupSnapshot(
            theme: theme,
            cornerRadius: cornerRadius,
            transparencyEnabled: transparencyEnabled,
            animationsEnabled: animationsEnabled,
            textScale: textScale,
            favoriteToolIdentifiers: favoriteToolIdentifiers
        )
    }

    func apply(_ snapshot: BackupSnapshot) {
        theme = snapshot.theme
        cornerRadius = snapshot.cornerRadius
        transparencyEnabled = snapshot.transparencyEnabled
        animationsEnabled = snapshot.animationsEnabled
        textScale = snapshot.textScale
        favoriteToolIdentifiers = snapshot.favoriteToolIdentifiers
    }
}
