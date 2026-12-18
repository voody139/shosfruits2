import SwiftUI

struct RegexTesterView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @State private var pattern = "[A-Z][a-z]+"
    @State private var testText = "ShosFruits Example Text"
    @State private var errorMessage: String?

    private var matches: [String] {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        let range = NSRange(testText.startIndex..., in: testText)
        return regex.matches(in: testText, range: range).compactMap {
            Range($0.range, in: testText).map { String(testText[$0]) }
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                TextField("Регулярное выражение", text: $pattern)
                    .textFieldStyle(.roundedBorder)
                    .font(AppFont.monospacedBody())

                TextField("Текст для проверки", text: $testText, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(4...8)

                if let errorMessage {
                    Text(errorMessage).font(AppFont.caption()).foregroundColor(.orange)
                }

                SectionHeader(title: "Совпадения (\(matches.count))")
                ForEach(Array(matches.enumerated()), id: \.offset) { _, match in
                    Text(match)
                        .font(AppFont.monospacedBody())
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                        .liquidGlass(cornerRadius: 12)
                }
            }
            .padding(20)
        }
        .foregroundColor(settingsStore.theme.primaryText)
        .background(settingsStore.theme.background.ignoresSafeArea())
        .navigationTitle("Regex Tester")
        .onChange(of: pattern) { _, newValue in
            errorMessage = (try? NSRegularExpression(pattern: newValue)) == nil ? "Некорректное выражение" : nil
        }
    }
}
