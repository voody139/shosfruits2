import SwiftUI
import UniformTypeIdentifiers

struct BackupCenterView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @State private var backups: [AppFileEntry] = []
    @State private var statusMessage: String?
    @State private var isImporterPresented = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Button {
                    createBackup()
                } label: {
                    Label("Создать резервную копию настроек", systemImage: "arrow.down.doc.fill")
                        .frame(maxWidth: .infinity)
                        .padding(14)
                        .liquidGlass(cornerRadius: 16)
                }
                .buttonStyle(.plain)

                Button {
                    isImporterPresented = true
                } label: {
                    Label("Импортировать резервную копию", systemImage: "arrow.up.doc.fill")
                        .frame(maxWidth: .infinity)
                        .padding(14)
                        .liquidGlass(cornerRadius: 16)
                }
                .buttonStyle(.plain)

                SectionHeader(title: "История резервных копий")
                ForEach(backups) { entry in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(entry.name).font(AppFont.body())
                            Text(entry.modifiedAt.formatted(date: .abbreviated, time: .shortened))
                                .font(AppFont.caption())
                                .foregroundColor(settingsStore.theme.secondaryText)
                        }
                        Spacer()
                        Button {
                            restore(entry)
                        } label: {
                            Text("Восстановить")
                        }
                    }
                    .foregroundColor(settingsStore.theme.primaryText)
                    .padding(14)
                    .liquidGlass(cornerRadius: 16)
                }

                if let statusMessage {
                    Text(statusMessage)
                        .font(AppFont.caption())
                        .foregroundColor(settingsStore.theme.secondaryText)
                }
            }
            .padding(20)
        }
        .background(settingsStore.theme.background.ignoresSafeArea())
        .navigationTitle("Backup Center")
        .onAppear { reload() }
        .fileImporter(isPresented: $isImporterPresented, allowedContentTypes: [.json]) { result in
            handleImport(result)
        }
    }

    private func reload() {
        backups = BackupService.listBackups()
    }

    private func createBackup() {
        let snapshot = settingsStore.makeSnapshot()
        do {
            _ = try BackupService.exportSnapshot(snapshot)
            statusMessage = "Резервная копия создана"
            reload()
        } catch {
            statusMessage = "Ошибка: \(error.localizedDescription)"
        }
    }

    private func restore(_ entry: AppFileEntry) {
        do {
            let snapshot = try BackupService.importSnapshot(from: entry.url)
            settingsStore.apply(snapshot)
            statusMessage = "Настройки восстановлены из \(entry.name)"
        } catch {
            statusMessage = "Не удалось восстановить: \(error.localizedDescription)"
        }
    }

    private func handleImport(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            guard url.startAccessingSecurityScopedResource() else { return }
            defer { url.stopAccessingSecurityScopedResource() }
            do {
                let snapshot = try BackupService.importSnapshot(from: url)
                settingsStore.apply(snapshot)
                statusMessage = "Импортировано и применено: \(url.lastPathComponent)"
            } catch {
                statusMessage = "Ошибка импорта: \(error.localizedDescription)"
            }
        case .failure(let error):
            statusMessage = error.localizedDescription
        }
    }
}
