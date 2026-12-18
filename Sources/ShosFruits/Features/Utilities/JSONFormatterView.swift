import SwiftUI

struct JSONFormatterView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @State private var input = "{\"shosfruits\": true}"
    @State private var output = ""
    @State private var errorMessage: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                TextField("Вставьте JSON", text: $input, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(6...12)

                HStack(spacing: 12) {
                    Button("Format") { format() }
                        .frame(maxWidth: .infinity).padding(12).liquidGlass(cornerRadius: 14)
                    Button("Minify") { minify() }
                        .frame(maxWidth: .infinity).padding(12).liquidGlass(cornerRadius: 14)
                }
                .buttonStyle(.plain)
                .foregroundColor(settingsStore.theme.primaryText)

                if let errorMessage {
                    Text(errorMessage).font(AppFont.caption()).foregroundColor(.orange)
                }

                ScrollView(.horizontal) {
                    Text(output)
                        .font(AppFont.monospacedBody())
                        .textSelection(.enabled)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .liquidGlass(cornerRadius: 16)
            }
            .padding(20)
        }
        .background(settingsStore.theme.background.ignoresSafeArea())
        .navigationTitle("JSON Formatter")
    }

    private func format() {
        process(options: [.prettyPrinted, .sortedKeys])
    }

    private func minify() {
        process(options: [])
    }

    private func process(options: JSONSerialization.WritingOptions) {
        errorMessage = nil
        guard let data = input.data(using: .utf8) else {
            errorMessage = "Не удалось прочитать ввод"
            return
        }
        do {
            let object = try JSONSerialization.jsonObject(with: data)
            let result = try JSONSerialization.data(withJSONObject: object, options: options)
            output = String(data: result, encoding: .utf8) ?? ""
        } catch {
            errorMessage = "Невалидный JSON: \(error.localizedDescription)"
        }
    }
}
