import SwiftUI

enum AppFont {
    static func title() -> Font {
        .system(size: 28, weight: .bold, design: .rounded)
    }

    static func headline() -> Font {
        .system(size: 18, weight: .semibold, design: .rounded)
    }

    static func body() -> Font {
        .system(size: 15, weight: .regular, design: .default)
    }

    static func caption() -> Font {
        .system(size: 12, weight: .medium, design: .default)
    }

    static func monospacedBody() -> Font {
        .system(size: 14, weight: .regular, design: .monospaced)
    }
}
