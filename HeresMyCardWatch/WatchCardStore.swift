import Foundation
import Observation

// MARK: - WatchCardStore
// Reads card data from the shared App Group container written by the iOS app.
// Watch-only: read-only access, no write capability.

@Observable
final class WatchCardStore {

    var cards: [WatchCard] = []
    var primaryCard: WatchCard? { cards.first }

    private static let appGroupID = "group.com.heresmycard.shared"

    init() { load() }

    func load() {
        guard let containerURL = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: Self.appGroupID
        ) else { return }

        let fileURL = containerURL.appendingPathComponent("cards.json")
        guard let data = try? Data(contentsOf: fileURL) else { return }

        // Decode the same BusinessCard JSON that the iOS app writes,
        // but map only the fields the Watch needs.
        if let decoded = try? JSONDecoder().decode([WatchCard].self, from: data) {
            cards = decoded
        }
    }
}

// MARK: - WatchCard
// Lightweight card model for Watch — no logo data to keep memory footprint small.

struct WatchCard: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    var title: String
    var company: String
    var email: String
    var phone: String
    var website: String
    var accentColorHex: String

    // vCard string for QR encoding
    var vCardString: String {
        var lines = ["BEGIN:VCARD", "VERSION:3.0"]
        if !name.isEmpty    { lines.append("FN:\(name)") }
        if !title.isEmpty   { lines.append("TITLE:\(title)") }
        if !company.isEmpty { lines.append("ORG:\(company)") }
        if !email.isEmpty   { lines.append("EMAIL:\(email)") }
        if !phone.isEmpty   { lines.append("TEL:\(phone)") }
        if !website.isEmpty { lines.append("URL:\(website)") }
        lines.append("END:VCARD")
        return lines.joined(separator: "\r\n")
    }
}
