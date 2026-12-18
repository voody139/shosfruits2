import SwiftUI
import UniformTypeIdentifiers
import QuickLook

struct FileManagerView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @State private var currentDirectory: URL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    @State private var entries: [AppFileEntry] = []
    @State private var searchText = ""
    @State private var isCreatingFolder = false
    @State private var newFolderName = ""
    @State private var isImporterPresented = false
    @State private var statusMessage: String?
    @State private var quickLookURL: URL?

    private var filteredEntries: [AppFileEntry] {
        let filtered = searchText.isEmpty ? entries : entries.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        return filtered.sorted { lhs, rhs in
            if lhs.isDirectory != rhs.isDirectory { return lhs.isDirectory }
            return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            toolbar

            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(filteredEntries) { entry in
                        row(entry)
                    }
                    if entries.isEmpty {
                        Text("Папка пуста")
                            .font(AppFont.caption())
                            .foregroundColor(settingsStore.theme.secondaryText)
                            .padding(.top, 40)
                    }
                }
                .padding(16)
            }

            if let statusMessage {
                Text(statusMessage)
                    .font(AppFont.caption())
                    .foregroundColor(settingsStore.theme.secondaryText)
                    .padding(.bottom, 10)
            }
        }
        .background(settingsStore.theme.background.ignoresSafeArea())
        .onAppear { reload() }
        .alert("Новая папка", isPresented: $isCreatingFolder) {
            TextField("Имя папки", text: $newFolderName)
            Button("Создать") { createFolder() }
            Button("Отмена", role: .cancel) {}
        }
        .fileImporter(isPresented: $isImporterPresented, allowedContentTypes: [.item], allowsMultipleSelection: true) { result in
            handleImport(result)
        }
        .quickLookPreview($quickLookURL)
    }

    private var toolbar: some View {
        HStack(spacing: 14) {
            if currentDirectory.path != FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].path {
                Button {
                    currentDirectory = currentDirectory.deletingLastPathComponent()
                    reload()
                } label: {
                    Image(systemName: "chevron.left")
                }
            }
            TextField("Поиск", text: $searchText).textFieldStyle(.roundedBorder)
            Menu {
                Button("Новая папка") { isCreatingFolder = true }
                Button("Импортировать") { isImporterPresented = true }
            } label: {
                Image(systemName: "plus.circle.fill")
            }
        }
        .padding(16)
        .foregroundColor(settingsStore.theme.primaryText)
    }

    private func row(_ entry: AppFileEntry) -> some View {
        HStack {
            Image(systemName: entry.isDirectory ? "folder.fill" : "doc.fill")
            VStack(alignment: .leading) {
                Text(entry.name).font(AppFont.body())
                Text(FileSizeFormatter.string(fromBytes: entry.sizeBytes))
                    .font(AppFont.caption())
                    .foregroundColor(settingsStore.theme.secondaryText)
            }
            Spacer()
        }
        .foregroundColor(settingsStore.theme.primaryText)
        .padding(14)
        .liquidGlass(cornerRadius: 16)
        .contentShape(Rectangle())
        .onTapGesture {
            if entry.isDirectory {
                currentDirectory = entry.url
                reload()
            } else {
                quickLookURL = entry.url
            }
        }
        .contextMenu {
            Button("Удалить", role: .destructive) {
                try? FileManagerService.delete(entry.url)
                reload()
            }
        }
    }

    private func reload() {
        entries = StorageService.listAppFiles(in: currentDirectory)
    }

    private func createFolder() {
        guard !newFolderName.isEmpty else { return }
        do {
            try FileManagerService.createFolder(named: newFolderName, in: currentDirectory)
            statusMessage = nil
        } catch {
            statusMessage = "Не удалось создать папку: \(error.localizedDescription)"
        }
        newFolderName = ""
        reload()
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            for url in urls {
                do {
                    try FileManagerService.importFile(from: url, into: currentDirectory)
                } catch {
                    statusMessage = "Ошибка импорта: \(error.localizedDescription)"
                }
            }
            reload()
        case .failure(let error):
            statusMessage = error.localizedDescription
        }
    }
}
