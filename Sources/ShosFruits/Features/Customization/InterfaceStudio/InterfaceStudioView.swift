import SwiftUI

struct InterfaceStudioView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                preview

                VStack(spacing: 16) {
                    Picker("Тема", selection: Binding(
                        get: { settingsStore.theme },
                        set: { settingsStore.theme = $0 }
                    )) {
                        Text("Black").tag(AppTheme.black)
                        Text("White").tag(AppTheme.white)
                    }
                    .pickerStyle(.segmented)

                    sliderRow(title: "Скругления", value: $settingsStore.cornerRadius, range: 8...36)
                    sliderRow(title: "Размер текста", value: $settingsStore.textScale, range: 0.85...1.3)

                    Toggle("Прозрачность (Liquid Glass)", isOn: $settingsStore.transparencyEnabled)
                    Toggle("Анимации", isOn: $settingsStore.animationsEnabled)
                }
                .padding(16)
                .liquidGlass(cornerRadius: settingsStore.cornerRadius)

                Text("Эти настройки применяются только к интерфейсу ShosFruits. iOS не позволяет сторонним приложениям менять системный интерфейс, иконки или шрифты напрямую — для этого используйте стандартные настройки Apple.")
                    .font(AppFont.caption())
                    .foregroundColor(settingsStore.theme.secondaryText)
            }
            .padding(20)
        }
        .background(settingsStore.theme.background.ignoresSafeArea())
        .navigationTitle("Interface Studio")
    }

    private var preview: some View {
        VStack(spacing: 10) {
            Text("Предпросмотр")
                .font(.system(size: 16 * settingsStore.textScale, weight: .semibold))
            Text("Так будут выглядеть карточки ShosFruits")
                .font(.system(size: 12 * settingsStore.textScale))
                .foregroundColor(settingsStore.theme.secondaryText)
        }
        .foregroundColor(settingsStore.theme.primaryText)
        .frame(maxWidth: .infinity)
        .padding(24)
        .liquidGlass(cornerRadius: settingsStore.cornerRadius)
    }

    private func sliderRow(title: String, value: Binding<Double>, range: ClosedRange<Double>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(AppFont.caption())
                .foregroundColor(settingsStore.theme.secondaryText)
            Slider(value: value, in: range)
        }
    }
}
