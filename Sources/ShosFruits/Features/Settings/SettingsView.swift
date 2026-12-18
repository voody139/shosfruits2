import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                section("Appearance") {
                    NavigationLink {
                        InterfaceStudioView()
                    } label: {
                        settingsRow(symbol: "paintpalette.fill", title: "Interface Studio")
                    }
                }

                section("Modules") {
                    NavigationLink {
                        PluginsView()
                    } label: {
                        settingsRow(symbol: "puzzlepiece.extension.fill", title: "Plugins")
                    }
                    Button {
                        SystemLinks.openAppSettings()
                    } label: {
                        settingsRow(symbol: "gearshape.fill", title: "Системные разрешения приложения")
                    }
                }

                section("Backup") {
                    NavigationLink {
                        BackupCenterView()
                    } label: {
                        settingsRow(symbol: "arrow.triangle.2.circlepath", title: "Backup Center")
                    }
                }

                section("Diagnostics") {
                    NavigationLink {
                        DiagnosticsView()
                    } label: {
                        settingsRow(symbol: "stethoscope", title: "System Diagnostics")
                    }
                }

                section("About") {
                    infoRow("Версия", AppConfiguration.marketingVersion)
                    infoRow("Сборка", AppConfiguration.buildNumber)
                    infoRow("Разработчик", AppConfiguration.developerHandle)
                }
            }
            .padding(20)
        }
        .background(settingsStore.theme.background.ignoresSafeArea())
        .navigationTitle("Settings")
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased())
                .font(AppFont.caption())
                .foregroundColor(settingsStore.theme.secondaryText)
                .padding(.horizontal, 4)
            VStack(spacing: 10) {
                content()
            }
        }
    }

    private func settingsRow(symbol: String, title: String) -> some View {
        HStack {
            Image(systemName: symbol).frame(width: 28)
            Text(title)
            Spacer()
            Image(systemName: "chevron.right").foregroundColor(settingsStore.theme.secondaryText)
        }
        .foregroundColor(settingsStore.theme.primaryText)
        .padding(14)
        .liquidGlass(cornerRadius: 14)
    }

    private func infoRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).foregroundColor(settingsStore.theme.secondaryText)
            Spacer()
            Text(value).foregroundColor(settingsStore.theme.primaryText)
        }
        .padding(14)
        .liquidGlass(cornerRadius: 14)
    }
}
