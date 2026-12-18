import SwiftUI

struct DashboardView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @State private var deviceInfo = DeviceInfoService.currentDeviceInfo()
    @State private var storageInfo = StorageService.currentStorageInfo()
    @State private var hasAppeared = false

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header

                SectionHeader(title: "Device", subtitle: deviceInfo.name)
                LazyVGrid(columns: columns, spacing: 14) {
                    StatCard(symbol: "iphone", title: "Model", value: deviceInfo.modelIdentifier)
                    StatCard(symbol: "gearshape.2", title: "iOS Version", value: deviceInfo.systemVersion)
                    StatCard(symbol: "internaldrive", title: "Storage Used", value: storageSummary)
                    StatCard(symbol: "battery.100", title: "Battery", value: batterySummary)
                }
                .padding(.horizontal, 20)

                SectionHeader(title: "Quick Actions")
                quickActions

                SectionHeader(title: "Favorite Tools")
                favoriteTools
            }
            .padding(.vertical, 20)
            .opacity(hasAppeared ? 1 : 0)
            .offset(y: hasAppeared ? 0 : 12)
            .animation(settingsStore.animationsEnabled ? .easeOut(duration: 0.4) : nil, value: hasAppeared)
        }
        .background(settingsStore.theme.background.ignoresSafeArea())
        .onAppear {
            deviceInfo = DeviceInfoService.currentDeviceInfo()
            storageInfo = StorageService.currentStorageInfo()
            hasAppeared = true
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("ShosFruits")
                .font(AppFont.title())
                .foregroundColor(settingsStore.theme.primaryText)
            Text("Персонализация и обслуживание iPhone")
                .font(AppFont.body())
                .foregroundColor(settingsStore.theme.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
    }

    private var quickActions: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                NavigationLink {
                    WallpaperStudioView()
                } label: {
                    QuickActionChip(symbol: "photo.fill", title: "Wallpaper Studio")
                }
                NavigationLink {
                    StorageAnalyzerView()
                } label: {
                    QuickActionChip(symbol: "chart.pie.fill", title: "Storage Analyzer")
                }
                NavigationLink {
                    BackupCenterView()
                } label: {
                    QuickActionChip(symbol: "arrow.triangle.2.circlepath", title: "Backup Center")
                }
                NavigationLink {
                    UtilitiesHomeView()
                } label: {
                    QuickActionChip(symbol: "wrench.and.screwdriver.fill", title: "Utilities")
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private var favoriteTools: some View {
        Group {
            if settingsStore.favoriteToolIdentifiers.isEmpty {
                Text("Отметьте инструменты избранными в разделе Utilities, чтобы увидеть их здесь.")
                    .font(AppFont.caption())
                    .foregroundColor(settingsStore.theme.secondaryText)
                    .padding(.horizontal, 20)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(settingsStore.favoriteToolIdentifiers, id: \.self) { identifier in
                            if let tool = UtilityTool.all.first(where: { $0.id == identifier }) {
                                QuickActionChip(symbol: tool.symbol, title: tool.title)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
    }

    private var storageSummary: String {
        let usedString = FileSizeFormatter.string(fromBytes: storageInfo.usedBytes)
        let totalString = FileSizeFormatter.string(fromBytes: storageInfo.totalBytes)
        return "\(usedString) / \(totalString)"
    }

    private var batterySummary: String {
        guard deviceInfo.batteryLevel >= 0 else { return "N/A" }
        return "\(Int(deviceInfo.batteryLevel * 100))% · \(deviceInfo.batteryState)"
    }
}

private struct QuickActionChip: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    let symbol: String
    let title: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .semibold))
            Text(title)
                .font(AppFont.caption())
                .multilineTextAlignment(.center)
        }
        .foregroundColor(settingsStore.theme.primaryText)
        .frame(width: 96, height: 84)
        .liquidGlass(cornerRadius: 18)
    }
}
