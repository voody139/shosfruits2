import SwiftUI

struct StorageAnalyzerView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @State private var entries: [AppFileEntry] = []
    @State private var searchText = ""
    @State private var sortBySize = true

    private var documentsURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    private var filteredEntries: [AppFileEntry] {
        let filtered = searchText.isEmpty ? entries : entries.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        return sortBySize ? filtered.sorted { $0.sizeBytes > $1.sizeBytes } : filtered.sorted { $0.name < $1.name }
    }

    private var totalAppDataSize: Int64 {
        StorageService.directorySizeBytes(at: documentsURL)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                StatCard(symbol: "internaldrive", title: "Данные ShosFruits (Documents)", value: FileSizeFormatter.string(fromBytes: totalAppDataSize))

                HStack {
                    TextField("Поиск по имени файла", text: $searchText)
                        .textFieldStyle(.roundedBorder)
                    Button {
                        sortBySize.toggle()
                    } label: {
                        Image(systemName: sortBySize ? "arrow.down.square" : "textformat")
                    }
                }

                ForEach(filteredEntries) { entry in
                    HStack {
                        Image(systemName: entry.isDirectory ? "folder.fill" : "doc.fill")
                        VStack(alignment: .leading) {
                            Text(entry.name).font(AppFont.body())
                            Text(entry.modifiedAt.formatted(date: .abbreviated, time: .shortened))
                                .font(AppFont.caption())
                                .foregroundColor(settingsStore.theme.secondaryText)
                        }
                        Spacer()
                        Text(FileSizeFormatter.string(fromBytes: entry.isDirectory ? StorageService.directorySizeBytes(at: entry.url) : entry.sizeBytes))
                            .font(AppFont.caption())
                            .foregroundColor(settingsStore.theme.secondaryText)
                    }
                    .foregroundColor(settingsStore.theme.primaryText)
                    .padding(14)
                    .liquidGlass(cornerRadius: 16)
                }

                if entries.isEmpty {
                    Text("В папке приложения пока нет файлов.")
                        .font(AppFont.caption())
                        .foregroundColor(settingsStore.theme.secondaryText)
                }
            }
            .padding(20)
        }
        .background(settingsStore.theme.background.ignoresSafeArea())
        .navigationTitle("Storage Analyzer")
        .onAppear { entries = StorageService.listAppFiles(in: documentsURL) }
    }
}
