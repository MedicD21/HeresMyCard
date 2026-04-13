import SwiftUI
import AppIntents

@main
struct HeresMyCardApp: App {
    @State private var cardStore = CardStore()
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    init() {
        HeresMyCardShortcuts.updateAppShortcutParameters()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(cardStore)
                .fullScreenCover(isPresented: .constant(!hasCompletedOnboarding)) {
                    OnboardingView()
                        .environment(cardStore)
                }
        }
    }
}
