import SwiftUI
import AppIntents

@main
struct HeresMyCardApp: App {
    @State private var cardStore = CardStore()

    init() {
        // Register App Shortcuts so they appear in Shortcuts.app
        // and can be assigned to the Action Button on iPhone 15 Pro+
        HeresMyCardShortcuts.updateAppShortcutParameters()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(cardStore)
        }
    }
}
