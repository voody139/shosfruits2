import SwiftUI

struct StatCard: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    let symbol: String
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(settingsStore.theme.primaryText)
            Text(value)
                .font(AppFont.headline())
                .foregroundColor(settingsStore.theme.primaryText)
            Text(title)
                .font(AppFont.caption())
                .foregroundColor(settingsStore.theme.secondaryText)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .liquidGlass(cornerRadius: settingsStore.cornerRadius)
    }
}
