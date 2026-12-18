import SwiftUI

struct Base64View: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @State private var input = ""
    @State private var output = ""
    @State private var errorMessage: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                TextField("Введите текст или Base64", text: $input, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(5...10)

                HStack(spacing: 12) {
                    Button("Encode") { encode() }
                        .frame(maxWidth: .infinity).padding(12).liquidGlass(cornerRadius: 14)
                    Button("Decode") { decode() }
                        .frame(maxWidth: .infinity).padding(12).liquidGlass(cornerRadius: 14)
                }
                .buttonStyle(.plain)
                .foregroundColor(settingsStore.theme.primaryText)

                if let errorMessage {
                    Text(errorMessage).font(AppFont.caption()).foregroundColor(.orange)
                }

                Text(output)
                    .font(AppFont.monospacedBody())
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .liquidGlass(cornerRadius: 16)
            }
            .padding(20)
        }
        .background(settingsStore.theme.background.ignoresSafeArea())
        .navigationTitle("Base64")
    }

    private func encode() {
        errorMessage = nil
        output = Data(input.utf8).base64EncodedString()
    }

    private func decode() {
        guard let data = Data(base64Encoded: input), let string = String(data: data, encoding: .utf8) else {
            errorMessage = "Некорректная Base64-строка"
            return
        }
        errorMessage = nil
        output = string
    }
}
