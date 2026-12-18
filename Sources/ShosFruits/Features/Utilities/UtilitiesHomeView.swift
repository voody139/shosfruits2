import SwiftUI

struct UtilityTool: Identifiable {
    let id: String
    let title: String
    let symbol: String

    static let all: [UtilityTool] = [
        UtilityTool(id: "qr_generator", title: "QR Generator", symbol: "qrcode"),
        UtilityTool(id: "qr_scanner", title: "QR Scanner", symbol: "qrcode.viewfinder"),
        UtilityTool(id: "base64", title: "Base64 Encoder / Decoder", symbol: "textformat.abc"),
        UtilityTool(id: "json", title: "JSON Formatter", symbol: "curlybraces"),
        UtilityTool(id: "uuid", title: "UUID Generator", symbol: "number"),
        UtilityTool(id: "hash", title: "Hash Calculator", symbol: "lock.square.fill"),
        UtilityTool(id: "unit", title: "Unit Converter", symbol: "ruler.fill"),
        UtilityTool(id: "color", title: "Color Picker", symbol: "eyedropper"),
        UtilityTool(id: "date", title: "Date Calculator", symbol: "calendar"),
        UtilityTool(id: "regex", title: "Regex Tester", symbol: "text.magnifyingglass")
    ]
}

struct UtilitiesHomeView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(UtilityTool.all) { tool in
                    NavigationLink {
                        destination(for: tool.id)
                    } label: {
                        card(tool)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(20)
        }
        .background(settingsStore.theme.background.ignoresSafeArea())
    }

    @ViewBuilder
    private func destination(for id: String) -> some View {
        switch id {
        case "qr_generator": QRGeneratorView()
        case "qr_scanner": QRScannerView()
        case "base64": Base64View()
        case "json": JSONFormatterView()
        case "uuid": UUIDGeneratorView()
        case "hash": HashCalculatorView()
        case "unit": UnitConverterView()
        case "color": ColorPickerToolView()
        case "date": DateCalculatorView()
        case "regex": RegexTesterView()
        default: EmptyView()
        }
    }

    private func card(_ tool: UtilityTool) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: tool.symbol).font(.system(size: 20, weight: .semibold))
                Spacer()
                Button {
                    settingsStore.toggleFavorite(tool.id)
                } label: {
                    Image(systemName: settingsStore.favoriteToolIdentifiers.contains(tool.id) ? "star.fill" : "star")
                }
            }
            Text(tool.title).font(AppFont.body())
        }
        .foregroundColor(settingsStore.theme.primaryText)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .liquidGlass(cornerRadius: settingsStore.cornerRadius)
    }
}
