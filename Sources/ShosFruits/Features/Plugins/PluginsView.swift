import SwiftUI

struct PluginsView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @StateObject private var pluginManager = PluginManager()

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("iOS не допускает загрузку произвольного стороннего кода во время выполнения без пересборки приложения через App Store Connect или Xcode. Plugin System управляет встроенными модулями и их разрешениями; загрузка внешних .plugin-пакетов не поддерживается системой.")
                    .font(AppFont.caption())
                    .foregroundColor(settingsStore.theme.secondaryText)

                ForEach(pluginManager.plugins) { plugin in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(plugin.displayName).font(AppFont.headline())
                                Text("v\(plugin.version)").font(AppFont.caption()).foregroundColor(settingsStore.theme.secondaryText)
                            }
                            Spacer()
                            Toggle("", isOn: Binding(
                                get: { plugin.isEnabled },
                                set: { pluginManager.setEnabled($0, for: plugin.id) }
                            ))
                            .labelsHidden()
                        }
                        if !plugin.requiredPermissions.isEmpty {
                            Text("Разрешения: \(plugin.requiredPermissions.joined(separator: ", "))")
                                .font(AppFont.caption())
                                .foregroundColor(settingsStore.theme.secondaryText)
                        }
                    }
                    .foregroundColor(settingsStore.theme.primaryText)
                    .padding(16)
                    .liquidGlass(cornerRadius: settingsStore.cornerRadius)
                }
            }
            .padding(20)
        }
        .background(settingsStore.theme.background.ignoresSafeArea())
        .navigationTitle("Plugins")
    }
}
