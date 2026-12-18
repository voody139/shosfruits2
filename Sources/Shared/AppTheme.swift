import SwiftUI

enum AppTheme: String, CaseIterable, Identifiable, Codable {
    case black
    case white

    var id: String { rawValue }

    var colorScheme: ColorScheme {
        switch self {
        case .black: return .dark
        case .white: return .light
        }
    }

    var background: Color {
        switch self {
        case .black: return Color.black
        case .white: return Color(white: 0.97)
        }
    }

    var surface: Color {
        switch self {
        case .black: return Color(white: 0.12)
        case .white: return Color.white
        }
    }

    var primaryText: Color {
        switch self {
        case .black: return Color.white
        case .white: return Color.black
        }
    }

    var secondaryText: Color {
        switch self {
        case .black: return Color(white: 0.65)
        case .white: return Color(white: 0.4)
        }
    }

    var accentColor: Color {
        switch self {
        case .black: return Color.white
        case .white: return Color.black
        }
    }

    var materialStrokeColor: Color {
        switch self {
        case .black: return Color.white.opacity(0.14)
        case .white: return Color.black.opacity(0.08)
        }
    }
}
