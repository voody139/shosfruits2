import SwiftUI
import UniformTypeIdentifiers

struct HashCalculatorView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @State private var input = ""
    @State private var algorithm: HashAlgorithm = .sha256
    @State private var result = ""
    @State private var isImporterPresented = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Picker("Алгоритм", selection: $algorithm) {
                    ForEach(HashAlgorithm.allCases) { algo in
                        Text(algo.rawValue).tag(algo)
                    }
                }
                .pickerStyle(.segmented)

                TextField("Текст", text: $input, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(4...8)
                    .onChange(of: input) { _, _ in computeFromText() }
                    .onChange(of: algorithm) { _, _ in computeFromText() }

                Button {
                    isImporterPresented = true
                } label: {
                    Label("Вычислить хэш файла", systemImage: "doc.badge.gearshape")
                        .frame(maxWidth: .infinity).padding(14).liquidGlass(cornerRadius: 16)
                }
                .buttonStyle(.plain)
                .foregroundColor(settingsStore.theme.primaryText)

                Text(result)
                    .font(AppFont.monospacedBody())
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .liquidGlass(cornerRadius: 16)
            }
            .padding(20)
        }
        .background(settingsStore.theme.background.ignoresSafeArea())
        .navigationTitle("Hash Calculator")
        .fileImporter(isPresented: $isImporterPresented, allowedContentTypes: [.item]) { res in
            if case .success(let url) = res {
                if url.startAccessingSecurityScopedResource() {
                    defer { url.stopAccessingSecurityScopedResource() }
                    result = HashService.hash(fileAt: url, algorithm: algorithm) ?? "Не удалось прочитать файл"
                }
            }
        }
    }

    private func computeFromText() {
        result = HashService.hash(input, algorithm: algorithm)
    }
}
