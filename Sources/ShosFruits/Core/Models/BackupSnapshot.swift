import Foundation

struct BackupSnapshot: Codable, Identifiable {
    let id: UUID
    let createdAt: Date
    let theme: AppTheme
    let cornerRadius: Double
    let transparencyEnabled: Bool
    let animationsEnabled: Bool
    let textScale: Double
    let favoriteToolIdentifiers: [String]

    init(
        id: UUID = UUID(),
        createdAt: Date = Date(),
        theme: AppTheme,
        cornerRadius: Double,
        transparencyEnabled: Bool,
        animationsEnabled: Bool,
        textScale: Double,
        favoriteToolIdentifiers: [String]
    ) {
        self.id = id
        self.createdAt = createdAt
        self.theme = theme
        self.cornerRadius = cornerRadius
        self.transparencyEnabled = transparencyEnabled
        self.animationsEnabled = animationsEnabled
        self.textScale = textScale
        self.favoriteToolIdentifiers = favoriteToolIdentifiers
    }
}
