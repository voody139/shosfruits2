import SwiftUI

struct WidgetStudioView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @State private var config = WidgetConfigStore.load()

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("Виджет ShosFruits (Date & Clock) добавляется стандартным способом iOS: долгое нажатие на главном экране → «+» → ShosFruits. Здесь вы настраиваете его стиль.")
                    .font(AppFont.caption())
                    .foregroundColor(settingsStore.theme.secondaryText)

                WidgetClockPreview(config: config)
                    .frame(width: 160, height: 160)
                    .liquidGlass(cornerRadius: 24)

                VStack(spacing: 14) {
                    Picker("Тема виджета", selection: $config.theme) {
                        Text("Black").tag(AppTheme.black)
                        Text("White").tag(AppTheme.white)
                    }
                    .pickerStyle(.segmented)

                    Toggle("24-часовой формат", isOn: $config.use24HourFormat)
                    Toggle("Показывать дату", isOn: $config.showDate)
                }
                .padding(16)
                .liquidGlass(cornerRadius: settingsStore.cornerRadius)
                .onChange(of: config.theme) { _, _ in WidgetConfigStore.save(config) }
                .onChange(of: config.use24HourFormat) { _, _ in WidgetConfigStore.save(config) }
                .onChange(of: config.showDate) { _, _ in WidgetConfigStore.save(config) }
            }
            .padding(20)
        }
        .background(settingsStore.theme.background.ignoresSafeArea())
        .navigationTitle("Widget Studio")
    }
}
