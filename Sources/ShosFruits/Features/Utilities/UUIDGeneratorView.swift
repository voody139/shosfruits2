import SwiftUI

struct UUIDGeneratorView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    @State private var uuids: [String] = [UUID().uuidString]
    @State private var count = 1

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Stepper("Количество: \(count)", value: $count, in: 1...50)

                Button {
                    uuids = (0..<count).map { _ in UUID().uuidString }
                } label: {
                    Label("Сгенерировать", systemImage: "arrow.clockwise")
                        .frame(maxWidth: .infinity).padding(14).liquidGlass(cornerRadius: 16)
                }
                .buttonStyle(.plain)
                .foregroundColor(settingsStore.theme.primaryText)

                ForEach(uuids, id: \.self) { value in
                    Text(value)
                        .font(AppFont.monospacedBody())
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .liquidGlass(cornerRadius: 12)
                }
            }
            .padding(20)
        }
        .background(settingsStore.theme.background.ignoresSafeArea())
        .navigationTitle("UUID Generator")
    }
}
