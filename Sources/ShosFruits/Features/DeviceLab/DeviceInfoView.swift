import SwiftUI

struct DeviceLabHomeView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                NavigationLink {
                    DeviceInfoView()
                } label: {
                    row(symbol: "iphone", title: "Device Information", subtitle: "Модель, iOS, память, батарея")
                }
                .buttonStyle(.plain)

                NavigationLink {
                    StorageAnalyzerView()
                } label: {
                    row(symbol: "chart.pie.fill", title: "Storage Analyzer", subtitle: "Файлы и размеры данных приложения")
                }
                .buttonStyle(.plain)

                NavigationLink {
                    DiagnosticsView()
                } label: {
                    row(symbol: "stethoscope", title: "System Diagnostics", subtitle: "Проверка состояния модулей")
                }
                .buttonStyle(.plain)
            }
            .padding(20)
        }
        .background(settingsStore.theme.background.ignoresSafeArea())
    }

    private func row(symbol: String, title: String, subtitle: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: symbol).font(.system(size: 20, weight: .semibold)).frame(width: 36)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(AppFont.headline())
                Text(subtitle).font(AppFont.caption()).foregroundColor(settingsStore.theme.secondaryText)
            }
            Spacer()
            Image(systemName: "chevron.right").foregroundColor(settingsStore.theme.secondaryText)
        }
        .foregroundColor(settingsStore.theme.primaryText)
        .padding(16)
        .liquidGlass(cornerRadius: settingsStore.cornerRadius)
    }
}

struct DeviceInfoView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @State private var info = DeviceInfoService.currentDeviceInfo()
    @State private var storage = StorageService.currentStorageInfo()

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                row("Модель", info.modelIdentifier)
                row("Устройство", info.name)
                row("Система", "\(info.systemName) \(info.systemVersion)")
                row("Ядер процессора", "\(info.processorCount)")
                row("Память (физическая)", FileSizeFormatter.string(fromBytes: Int64(info.physicalMemoryBytes)))
                row("Хранилище всего", FileSizeFormatter.string(fromBytes: storage.totalBytes))
                row("Хранилище свободно", FileSizeFormatter.string(fromBytes: storage.freeBytes))
                row("Батарея", info.batteryLevel >= 0 ? "\(Int(info.batteryLevel * 100))%" : "N/A")
                row("Состояние батареи", info.batteryState)
            }
            .padding(20)
        }
        .background(settingsStore.theme.background.ignoresSafeArea())
        .navigationTitle("Device Information")
        .onAppear {
            info = DeviceInfoService.currentDeviceInfo()
            storage = StorageService.currentStorageInfo()
        }
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).foregroundColor(settingsStore.theme.secondaryText)
            Spacer()
            Text(value).foregroundColor(settingsStore.theme.primaryText).fontWeight(.medium)
        }
        .font(AppFont.body())
        .padding(14)
        .liquidGlass(cornerRadius: 16)
    }
}
