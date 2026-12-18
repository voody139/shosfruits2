import SwiftUI

struct LiquidGlassBackground: ViewModifier {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    var cornerRadius: CGFloat = 24

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return content
            .background(
                shape
                    .fill(.ultraThinMaterial)
                    .overlay(
                        shape.stroke(settingsStore.theme.materialStrokeColor, lineWidth: 1)
                    )
            )
            .clipShape(shape)
            .shadow(color: Color.black.opacity(settingsStore.theme == .black ? 0.35 : 0.08), radius: 14, x: 0, y: 8)
    }
}

extension View {
    func liquidGlass(cornerRadius: CGFloat = 24) -> some View {
        modifier(LiquidGlassBackground(cornerRadius: cornerRadius))
    }
}
