import AppIntents
import SwiftUI

// MARK: - CardFocusFilter
//
// Lets users assign a specific card to each Focus mode.
// E.g. Work Focus → work card, Personal Focus → personal card.
// iOS reads this intent and calls perform() when a Focus activates.

struct CardFocusFilter: SetFocusFilterIntent {

    static var title: LocalizedStringResource = "Set Active Card"
    static var description = IntentDescription(
        "Automatically switch to a specific business card when this Focus is active.",
        categoryName: "HeresMyCard"
    )

    // The card ID to activate
    @Parameter(title: "Card", description: "Which card to show during this Focus mode")
    var cardName: String?

    // Display hint shown in Focus settings
    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(
            title: cardName.map { "Show \($0)" } ?? "Show primary card",
            subtitle: "HeresMyCard"
        )
    }

    func perform() async throws -> some IntentResult {
        // Store the selected card name in shared UserDefaults so the app reads it
        UserDefaults(suiteName: CardStore.appGroupID)?.set(cardName, forKey: "focusActiveCardName")
        return .result()
    }

    // Called when the Focus ends — revert to no override
    static func onFocusDisable() {
        UserDefaults(suiteName: CardStore.appGroupID)?.removeObject(forKey: "focusActiveCardName")
    }
}

// MARK: - FocusCardResolver
//
// The main app calls this to find which card is active for the current Focus.

enum FocusCardResolver {
    static var activeFocusCardName: String? {
        UserDefaults(suiteName: CardStore.appGroupID)?.string(forKey: "focusActiveCardName")
    }

    static func resolveCard(from store: CardStore) -> BusinessCard? {
        guard let name = activeFocusCardName else { return store.cards.first }
        return store.cards.first { $0.name.localizedCaseInsensitiveContains(name) }
            ?? store.cards.first
    }
}
