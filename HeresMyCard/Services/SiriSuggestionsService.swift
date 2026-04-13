import Foundation
import Intents

// MARK: - SiriSuggestionsService
//
// Donates INInteractions so Siri can proactively surface "Show My Card"
// at relevant times (after meetings, at known venues, etc.).

final class SiriSuggestionsService {

    static let shared = SiriSuggestionsService()
    private init() {}

    // MARK: - Donate share interaction

    func donateCardShare(_ card: BusinessCard) {
        let intent = INSendMessageIntent(
            recipients: nil,
            outgoingMessageType: .outgoingMessageText,
            content: card.vCardString,
            speakableGroupName: INSpeakableString(spokenPhrase: card.displayName),
            conversationIdentifier: card.id.uuidString,
            serviceName: "HeresMyCard",
            sender: nil,
            attachments: nil
        )

        let interaction = INInteraction(intent: intent, response: nil)
        interaction.identifier = "share-\(card.id.uuidString)"
        interaction.donate { error in
            if let error { print("[Siri] Donate error: \(error)") }
        }
    }

    // MARK: - Donate QR view

    func donateQRView(_ card: BusinessCard) {
        // Shortcut donation via user activity
        let activity = NSUserActivity(activityType: "com.heresmycard.showQR")
        activity.title = "Show \(card.displayName) QR Code"
        activity.isEligibleForSearch       = true
        activity.isEligibleForPrediction   = true
        activity.isEligibleForHandoff      = false
        activity.userInfo = ["cardId": card.id.uuidString]
        activity.suggestedInvocationPhrase = "Show my card"
        activity.becomeCurrent()
    }

    // MARK: - Delete all donations for a card

    func deleteInteractions(for card: BusinessCard) {
        INInteraction.delete(with: ["share-\(card.id.uuidString)"]) { _ in }
    }

    // MARK: - Delete all

    func deleteAll() {
        INInteraction.deleteAll { _ in }
    }
}
