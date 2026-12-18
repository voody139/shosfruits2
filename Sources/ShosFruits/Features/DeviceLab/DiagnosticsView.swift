import SwiftUI

private struct DiagnosticCheck: Identifiable {
    let id = UUID()
    let title: String
    let passed: Bool
    let detail: String
}

struct DiagnosticsView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @State private var checks: [DiagnosticCheck] = []
    @State private var lastRunAt: Date?

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Button {
                    runDiagnostics()
                } label: {
                    Label("Запустить диагностику", systemImage: "play.circle.fill")
                        .frame(maxWidth: .infinity)
                        .padding(14)
                        .liquidGlass(cornerRadius: 16)
                }
                .buttonStyle(.plain)

                if let lastRunAt {
                    Text("Последний запуск: \(lastRunAt.formatted(date: .abbreviated, time: .standard))")
                        .font(AppFont.caption())
                        .foregroundColor(settingsStore.theme.secondaryText)
                }

                ForEach(checks) { check in
                    HStack(alignment: .top) {
                        Image(systemName: check.passed ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                            .foregroundColor(check.passed ? .green : .orange)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(check.title).font(AppFont.body())
                            Text(check.detail).font(AppFont.caption()).foregroundColor(settingsStore.theme.secondaryText)
                        }
                        Spacer()
                    }
                    .foregroundColor(settingsStore.theme.primaryText)
                    .padding(14)
                    .liquidGlass(cornerRadius: 16)
                }
            }
            .padding(20)
        }
        .background(settingsStore.theme.background.ignoresSafeArea())
        .navigationTitle("System Diagnostics")
        .onAppear {
            if checks.isEmpty { runDiagnostics() }
        }
    }

    private func runDiagnostics() {
        let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let storage = StorageService.currentStorageInfo()
        let appGroupReachable = UserDefaults(suiteName: SharedAppGroup.identifier) != nil

        checks = [
            DiagnosticCheck(
                title: "Доступ к Documents",
                passed: FileManager.default.fileExists(atPath: documentsURL.path),
                detail: documentsURL.path
            ),
            DiagnosticCheck(
                title: "Свободное место на устройстве",
                passed: storage.freeBytes > 200 * 1024 * 1024,
                detail: FileSizeFormatter.string(fromBytes: storage.freeBytes) + " свободно"
            ),
            DiagnosticCheck(
                title: "App Group для виджета",
                passed: appGroupReachable,
                detail: appGroupReachable ? SharedAppGroup.identifier : "Группа недоступна — проверьте Signing & Capabilities в Xcode"
            ),
            DiagnosticCheck(
                title: "Резервные копии",
                passed: FileManager.default.fileExists(atPath: BackupService.backupsDirectory().path),
                detail: "\(BackupService.listBackups().count) файлов"
            )
        ]
        lastRunAt = Date()
    }
}
