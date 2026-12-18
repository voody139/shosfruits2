import SwiftUI

@main
struct ShosFruitsApp: App {
    @StateObject private var settingsStore = AppSettingsStore()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(settingsStore)
                .preferredColorScheme(settingsStore.theme.colorScheme)
                .tint(settingsStore.theme.accentColor)
        }
    }
}
