import SwiftUI

// MARK: - HeresMyCardWatchApp
// watchOS companion app entry point.

@main
struct HeresMyCardWatchApp: App {
    @State private var store = WatchCardStore()

    var body: some Scene {
        WindowGroup {
            WatchContentView()
                .environment(store)
        }
    }
}
