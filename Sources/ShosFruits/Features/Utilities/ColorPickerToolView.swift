import SwiftUI
import UIKit

struct ColorPickerToolView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @State private var selectedColor: Color = .white

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(selectedColor)
                    .frame(height: 160)

                ColorPicker("Выберите цвет", selection: $selectedColor, supportsOpacity: true)
                    .padding(14)
                    .liquidGlass(cornerRadius: 16)

                VStack(alignment: .leading, spacing: 8) {
                    row("HEX", hexString)
                    row("RGB", rgbString)
                }
                .padding(14)
                .liquidGlass(cornerRadius: 16)
            }
            .padding(20)
        }
        .background(settingsStore.theme.background.ignoresSafeArea())
        .navigationTitle("Color Picker")
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).foregroundColor(settingsStore.theme.secondaryText)
            Spacer()
            Text(value).font(AppFont.monospacedBody()).textSelection(.enabled)
        }
        .foregroundColor(settingsStore.theme.primaryText)
    }

    private var components: (r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat) {
        let uiColor = UIColor(selectedColor)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        uiColor.getRed(&r, green: &g, blue: &b, alpha: &a)
        return (r, g, b, a)
    }

    private var hexString: String {
        let c = components
        return String(format: "#%02X%02X%02X", Int(c.r * 255), Int(c.g * 255), Int(c.b * 255))
    }

    private var rgbString: String {
        let c = components
        return "\(Int(c.r * 255)), \(Int(c.g * 255)), \(Int(c.b * 255))"
    }
}
