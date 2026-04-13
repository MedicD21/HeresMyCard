import SwiftUI

// MARK: - ClipRootView
// Handles the incoming URL and routes to the card viewer.

struct ClipRootView: View {
    @State private var card: ClipCard?
    @State private var showGetApp = false

    var body: some View {
        Group {
            if let card {
                ClipCardView(card: card, showGetApp: $showGetApp)
            } else {
                loadingView
            }
        }
        .onOpenURL { url in
            card = ClipCard(from: url)
        }
        .onContinueUserActivity(NSUserActivityTypes.browsingWeb) { activity in
            if let url = activity.webpageURL {
                card = ClipCard(from: url)
            }
        }
        .sheet(isPresented: $showGetApp) {
            GetFullAppSheet()
        }
    }

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.3)
            Text("Loading card…")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}

// NSUserActivityTypes constant for App Clip universal link activation
private enum NSUserActivityTypes {
    static let browsingWeb = "NSUserActivityTypeBrowsingWeb"
}
