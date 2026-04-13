import Foundation
import SwiftUI

// MARK: - WidgetSharedStore
//
// Lightweight read-only card store for the Widget extension.
// Reads from the shared App Group container written by the main app.

struct WidgetSharedStore {
    static let appGroupID = "group.com.heresmycard.shared"

    static var fileURL: URL? {
        FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: appGroupID
        )?.appendingPathComponent("cards.json")
    }

    static func loadCards() -> [BusinessCard] {
        guard let url = fileURL,
              FileManager.default.fileExists(atPath: url.path),
              let data = try? Data(contentsOf: url),
              let cards = try? JSONDecoder().decode([BusinessCard].self, from: data)
        else {
            return [BusinessCard.sample]
        }
        return cards
    }

    static var primaryCard: BusinessCard {
        loadCards().first ?? BusinessCard.sample
    }
}
