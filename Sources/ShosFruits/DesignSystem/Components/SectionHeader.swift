import SwiftUI

struct SectionHeader: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(AppFont.headline())
                .foregroundColor(settingsStore.theme.primaryText)
            if let subtitle {
                Text(subtitle)
                    .font(AppFont.caption())
                    .foregroundColor(settingsStore.theme.secondaryText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
    }
}
