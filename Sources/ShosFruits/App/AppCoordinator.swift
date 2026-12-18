import SwiftUI

enum AppTab: String, CaseIterable, Identifiable {
    case dashboard
    case customization
    case deviceLab
    case files
    case utilities
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dashboard: return "Dashboard"
        case .customization: return "Customization"
        case .deviceLab: return "Device Lab"
        case .files: return "Files"
        case .utilities: return "Utilities"
        case .settings: return "Settings"
        }
    }

    var symbol: String {
        switch self {
        case .dashboard: return "square.grid.2x2.fill"
        case .customization: return "paintbrush.fill"
        case .deviceLab: return "cpu.fill"
        case .files: return "folder.fill"
        case .utilities: return "wrench.and.screwdriver.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

struct RootTabView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @State private var selectedTab: AppTab = .dashboard

    var body: some View {
        TabView(selection: $selectedTab) {
            ForEach(AppTab.allCases) { tab in
                NavigationStack {
                    destination(for: tab)
                        .navigationTitle(tab.title)
                }
                .tabItem {
                    Label(tab.title, systemImage: tab.symbol)
                }
                .tag(tab)
            }
        }
    }

    @ViewBuilder
    private func destination(for tab: AppTab) -> some View {
        switch tab {
        case .dashboard:
            DashboardView()
        case .customization:
            CustomizationHomeView()
        case .deviceLab:
            DeviceLabHomeView()
        case .files:
            FileManagerView()
        case .utilities:
            UtilitiesHomeView()
        case .settings:
            SettingsView()
        }
    }
}
