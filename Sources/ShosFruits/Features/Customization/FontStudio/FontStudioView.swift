import SwiftUI
import UniformTypeIdentifiers
import CoreText
import CoreGraphics

struct FontStudioView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @State private var previewText: String = "ShosFruits Aa 123"
    @State private var isImporterPresented = false
    @State private var importedFontNames: [String] = []
    @State private var statusMessage: String?

    private var systemFamilies: [String] {
        UIFont.familyNames.sorted()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("iOS не позволяет сторонним приложениям заменить системный шрифт целиком. Font Studio показывает доступные шрифты и даёт предпросмотр импортированных файлов внутри самого ShosFruits.")
                    .font(AppFont.caption())
                    .foregroundColor(settingsStore.theme.secondaryText)

                TextField("Текст для предпросмотра", text: $previewText)
                    .textFieldStyle(.roundedBorder)

                Button {
                    isImporterPresented = true
                } label: {
                    Label("Импортировать шрифт (.ttf / .otf)", systemImage: "doc.badge.plus")
                        .frame(maxWidth: .infinity)
                        .padding(14)
                        .liquidGlass(cornerRadius: 16)
                }
                .buttonStyle(.plain)

                if !importedFontNames.isEmpty {
                    SectionHeader(title: "Импортированные шрифты")
                    ForEach(importedFontNames, id: \.self) { name in
                        fontRow(name)
                    }
                }

                SectionHeader(title: "Системные шрифты (\(systemFamilies.count))")
                ForEach(systemFamilies.prefix(25), id: \.self) { family in
                    fontRow(family)
                }
                if systemFamilies.count > 25 {
                    Text("и ещё \(systemFamilies.count - 25)…")
                        .font(AppFont.caption())
                        .foregroundColor(settingsStore.theme.secondaryText)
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
        .navigationTitle("Font Studio")
        .fileImporter(isPresented: $isImporterPresented, allowedContentTypes: [.font]) { result in
            handleImport(result)
        }
    }

    private func fontRow(_ familyName: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(familyName)
                .font(AppFont.caption())
                .foregroundColor(settingsStore.theme.secondaryText)
            Text(previewText)
                .font(.custom(familyName, size: 20))
                .foregroundColor(settingsStore.theme.primaryText)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .liquidGlass(cornerRadius: 16)
    }

    private func handleImport(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            guard url.startAccessingSecurityScopedResource() else {
                statusMessage = "Нет доступа к файлу"
                return
            }
            defer { url.stopAccessingSecurityScopedResource() }

            guard let data = try? Data(contentsOf: url),
                  let provider = CGDataProvider(data: data as CFData),
                  let cgFont = CGFont(provider) else {
                statusMessage = "Не удалось прочитать файл шрифта"
                return
            }

            var error: Unmanaged<CFError>?
            if CTFontManagerRegisterGraphicsFont(cgFont, &error) {
                if let postScriptName = cgFont.postScriptName as String? {
                    importedFontNames.append(postScriptName)
                    statusMessage = "Шрифт \(postScriptName) доступен для предпросмотра"
                }
            } else {
                statusMessage = "Шрифт уже зарегистрирован или не поддерживается"
            }
        case .failure(let error):
            statusMessage = error.localizedDescription
        }
    }
}
