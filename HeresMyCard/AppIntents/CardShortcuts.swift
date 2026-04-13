import AppIntents
import SwiftUI
import UIKit

// MARK: - App Shortcuts Provider
// Registers shortcuts visible in Shortcuts.app and assignable to Action Button.

struct HeresMyCardShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: ShowMyCardQRIntent(),
            phrases: [
                "Show my card in \(.applicationName)",
                "Open my QR code in \(.applicationName)",
                "Share my business card with \(.applicationName)"
            ],
            shortTitle: "Show My Card",
            systemImageName: "qrcode"
        )
        AppShortcut(
            intent: ShareMyCardNFCIntent(),
            phrases: [
                "Write my card to NFC with \(.applicationName)",
                "Share via NFC in \(.applicationName)"
            ],
            shortTitle: "NFC Share",
            systemImageName: "wave.3.forward.circle.fill"
        )
        AppShortcut(
            intent: CopyMyCardIntent(),
            phrases: [
                "Copy my contact card in \(.applicationName)",
                "Copy vCard with \(.applicationName)"
            ],
            shortTitle: "Copy Contact",
            systemImageName: "doc.on.doc"
        )
    }
}

// MARK: - Show QR Code Intent

struct ShowMyCardQRIntent: AppIntent {
    static var title: LocalizedStringResource = "Show My Card QR"
    static var description = IntentDescription("Displays the QR code for your primary business card.")
    static var openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult & ProvidesDialog {
        return .result(dialog: "Opening your business card QR code…")
    }
}

// MARK: - NFC Share Intent

struct ShareMyCardNFCIntent: AppIntent {
    static var title: LocalizedStringResource = "Share Card via NFC"
    static var description = IntentDescription("Opens NFC writer to share your primary business card.")
    static var openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult & ProvidesDialog {
        return .result(dialog: "Opening NFC writer for your card…")
    }
}

// MARK: - Copy vCard Intent

struct CopyMyCardIntent: AppIntent {
    static var title: LocalizedStringResource = "Copy My Contact Card"
    static var description = IntentDescription("Copies your primary card's vCard data to the clipboard.")
    static var openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let store = CardStore()
        guard let card = store.cards.first else {
            return .result(dialog: "No cards found. Please create a card in HeresMyCard first.")
        }
        await MainActor.run {
            UIPasteboard.general.string = card.vCardString
        }
        return .result(dialog: "Copied \(card.displayName)'s contact card to clipboard.")
    }
}

// MARK: - Get Card Info Intent (Parametric)

struct GetCardInfoIntent: AppIntent {
    static var title: LocalizedStringResource = "Get Card Info"
    static var description = IntentDescription("Returns the contact details from your primary card as text.")

    @Parameter(title: "Field", default: CardInfoField.name)
    var field: CardInfoField

    func perform() async throws -> some IntentResult & ReturnsValue<String> & ProvidesDialog {
        let store = CardStore()
        guard let card = store.cards.first else {
            return .result(value: "", dialog: "No cards found.")
        }
        let value: String = {
            switch field {
            case .name:    return card.name
            case .title:   return card.title
            case .company: return card.company
            case .email:   return card.email
            case .phone:   return card.phone
            case .website: return card.website
            case .vcard:   return card.vCardString
            }
        }()
        return .result(value: value, dialog: "\(field.rawValue.capitalized): \(value)")
    }
}

enum CardInfoField: String, AppEnum {
    case name, title, company, email, phone, website, vcard

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Card Field"
    static var caseDisplayRepresentations: [CardInfoField: DisplayRepresentation] = [
        .name:    "Name",
        .title:   "Job Title",
        .company: "Company",
        .email:   "Email",
        .phone:   "Phone",
        .website: "Website",
        .vcard:   "Full vCard"
    ]
}
