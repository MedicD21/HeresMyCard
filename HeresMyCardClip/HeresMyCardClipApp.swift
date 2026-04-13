import SwiftUI

// MARK: - HeresMyCardClipApp
// App Clip entry point. Recipients tap an NFC tag or scan a QR code
// and are taken directly to the card viewer without installing the full app.
//
// Invocation URL format:
//   https://heresmycard.app/clip?name=John%20Doe&title=Engineer&company=Acme
//   &email=john@acme.com&phone=%2B15551234&website=acme.com&color=6C47FF

@main
struct HeresMyCardClipApp: App {
    var body: some Scene {
        WindowGroup {
            ClipRootView()
        }
    }
}
