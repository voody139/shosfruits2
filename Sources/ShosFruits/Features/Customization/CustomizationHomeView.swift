import SwiftUI

struct CustomizationHomeView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore

    private struct Item: Identifiable {
        let id = UUID()
        let symbol: String
        let title: String
        let subtitle: String
    }

    private let items: [Item] = [
        Item(symbol: "photo.fill", title: "Wallpaper Studio", subtitle: "Импорт, фильтры, экспорт обоев"),
        Item(symbol: "app.badge", title: "Icon Studio", subtitle: "Каталог и подготовка иконок"),
        Item(symbol: "textformat", title: "Font Studio", subtitle: "Шрифты и предпросмотр"),
        Item(symbol: "widget.small", title: "Widget Studio", subtitle: "Редактор виджетов"),
        Item(symbol: "paintpalette.fill", title: "Interface Studio", subtitle: "Внешний вид ShosFruits")
    ]

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                ForEach(items) { item in
                    NavigationLink {
                        destination(for: item.title)
                    } label: {
                        row(item)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(20)
        }
        .background(settingsStore.theme.background.ignoresSafeArea())
    }

    @ViewBuilder
    private func destination(for title: String) -> some View {
        switch title {
        case "Wallpaper Studio": WallpaperStudioView()
        case "Icon Studio": IconStudioView()
        case "Font Studio": FontStudioView()
        case "Widget Studio": WidgetStudioView()
        case "Interface Studio": InterfaceStudioView()
        default: EmptyView()
        }
    }

    private func row(_ item: Item) -> some View {
        HStack(spacing: 16) {
            Image(systemName: item.symbol)
                .font(.system(size: 20, weight: .semibold))
                .frame(width: 36)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(AppFont.headline())
                Text(item.subtitle)
                    .font(AppFont.caption())
                    .foregroundColor(settingsStore.theme.secondaryText)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(settingsStore.theme.secondaryText)
        }
        .foregroundColor(settingsStore.theme.primaryText)
        .padding(16)
        .liquidGlass(cornerRadius: settingsStore.cornerRadius)
    }
}
