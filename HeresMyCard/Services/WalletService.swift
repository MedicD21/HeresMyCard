import Foundation
import PassKit
import UIKit
import SwiftUI

// MARK: - WalletService

final class WalletService {

    static let shared = WalletService()
    private init() {}

    var isWalletAvailable: Bool {
        PKAddPassesViewController.canAddPasses()
    }

    // MARK: - Pass Bundle Structure

    /// Builds the folder contents for a .pkpass bundle.
    /// In production, pass.json must be signed with an Apple Developer certificate.
    /// This method returns the unsigned JSON for inspection / server-side signing.
    func buildPassJSON(for card: BusinessCard) -> [String: Any] {
        let passTypeID = "pass.com.heresmycard.contactcard"
        let teamID     = "XXXXXXXXXX" // Replace with your Team ID

        var backFields: [[String: Any]] = [
            ["key": "name",    "label": "Name",    "value": card.name],
            ["key": "title",   "label": "Title",   "value": card.title],
            ["key": "company", "label": "Company", "value": card.company]
        ]

        if !card.email.isEmpty {
            backFields.append(["key": "email", "label": "Email",
                               "value": card.email,
                               "attributedValue": "<a href='mailto:\(card.email)'>\(card.email)</a>"])
        }
        if !card.phone.isEmpty {
            backFields.append(["key": "phone", "label": "Phone",
                               "value": card.phone,
                               "attributedValue": "<a href='tel:\(card.phone)'>\(card.phone)</a>"])
        }
        if !card.website.isEmpty {
            backFields.append(["key": "website", "label": "Website",
                               "value": card.website,
                               "attributedValue": "<a href='https://\(card.website)'>\(card.website)</a>"])
        }

        for field in card.customFields where !field.value.isEmpty {
            backFields.append(["key": field.id.uuidString,
                               "label": field.label,
                               "value": field.value])
        }

        let passDict: [String: Any] = [
            "formatVersion": 1,
            "passTypeIdentifier": passTypeID,
            "serialNumber": card.id.uuidString,
            "teamIdentifier": teamID,
            "organizationName": card.company.isEmpty ? "HeresMyCard" : card.company,
            "description": card.name.isEmpty ? "Business Card" : "\(card.name)'s Card",
            "logoText": card.company,
            "foregroundColor": "rgb(255,255,255)",
            "backgroundColor": rgbString(from: Color(hex: card.accentColorHex) ?? .blue),
            "generic": [
                "primaryFields": [
                    ["key": "name", "value": card.name]
                ],
                "secondaryFields": [
                    ["key": "title", "label": "TITLE", "value": card.title],
                    ["key": "company", "label": "COMPANY", "value": card.company]
                ],
                "auxiliaryFields": [
                    ["key": "email", "label": "EMAIL", "value": card.email],
                    ["key": "phone", "label": "PHONE", "value": card.phone]
                ],
                "backFields": backFields
            ]
        ]
        return passDict
    }

    // MARK: - Pass JSON Export

    func exportPassJSON(for card: BusinessCard) -> Data? {
        let dict = buildPassJSON(for: card)
        return try? JSONSerialization.data(withJSONObject: dict, options: .prettyPrinted)
    }

    // MARK: - Share pass.json via activity sheet

    func sharePassJSON(for card: BusinessCard, from viewController: UIViewController) {
        guard let data = exportPassJSON(for: card) else { return }

        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(card.displayName)-pass.json")
        try? data.write(to: tempURL)

        let activity = UIActivityViewController(activityItems: [tempURL], applicationActivities: nil)
        viewController.present(activity, animated: true)
    }

    // MARK: - Wallet Pass Instructions

    /// Returns step-by-step instructions for creating a signed .pkpass
    var walletSetupInstructions: [WalletStep] {
        [
            WalletStep(number: 1, title: "Download pass.json",
                       detail: "Export your card data as a pass.json file from the button below."),
            WalletStep(number: 2, title: "Get a Pass Type ID",
                       detail: "In Apple Developer Portal, create a Pass Type ID and download the certificate."),
            WalletStep(number: 3, title: "Sign the Pass",
                       detail: "Use signpass tool or a PassKit signing service to create a valid .pkpass bundle."),
            WalletStep(number: 4, title: "Add to Wallet",
                       detail: "Open the .pkpass file on your iPhone — iOS will prompt to add it to Wallet.")
        ]
    }

    // MARK: - Helpers

    private func rgbString(from color: Color) -> String {
        let resolved = color.resolve(in: EnvironmentValues())
        let r = Int(resolved.red * 255)
        let g = Int(resolved.green * 255)
        let b = Int(resolved.blue * 255)
        return "rgb(\(r),\(g),\(b))"
    }
}

// MARK: - WalletStep

struct WalletStep: Identifiable {
    let id = UUID()
    let number: Int
    let title: String
    let detail: String
}
