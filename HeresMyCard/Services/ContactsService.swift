import Foundation
import Contacts
import ContactsUI
import SwiftUI

// MARK: - ContactsService

@Observable
final class ContactsService: NSObject {
    var authorizationStatus: CNAuthorizationStatus = CNContactStore.authorizationStatus(for: .contacts)
    var isSaving = false
    var lastError: String?
    var lastSavedName: String?

    private let store = CNContactStore()

    // MARK: - Authorization

    func requestAccess() async -> Bool {
        guard authorizationStatus == .notDetermined else {
            return authorizationStatus == .authorized
        }
        do {
            let granted = try await store.requestAccess(for: .contacts)
            await MainActor.run { authorizationStatus = CNContactStore.authorizationStatus(for: .contacts) }
            return granted
        } catch {
            await MainActor.run { lastError = error.localizedDescription }
            return false
        }
    }

    var isAuthorized: Bool { authorizationStatus == .authorized }
    var isDenied: Bool {
        authorizationStatus == .denied || authorizationStatus == .restricted
    }

    // MARK: - Save BusinessCard → CNContact

    func saveToContacts(_ card: BusinessCard) async -> Bool {
        guard await requestAccess() else { return false }
        await MainActor.run { isSaving = true }
        defer { Task { @MainActor in isSaving = false } }

        let contact = CNMutableContact()

        // Name
        let nameParts = card.name.split(separator: " ", maxSplits: 1)
        contact.givenName  = nameParts.first.map(String.init) ?? card.name
        contact.familyName = nameParts.count > 1 ? String(nameParts[1]) : ""

        // Job
        contact.jobTitle        = card.title
        contact.organizationName = card.company

        // Email
        if !card.email.isEmpty {
            contact.emailAddresses = [
                CNLabeledValue(label: CNLabelWork, value: card.email as NSString)
            ]
        }

        // Phone
        if !card.phone.isEmpty {
            contact.phoneNumbers = [
                CNLabeledValue(label: CNLabelWork,
                               value: CNPhoneNumber(stringValue: card.phone))
            ]
        }

        // URL
        if !card.website.isEmpty {
            let urlStr = card.website.hasPrefix("http") ? card.website : "https://\(card.website)"
            contact.urlAddresses = [
                CNLabeledValue(label: CNLabelWork, value: urlStr as NSString)
            ]
        }

        // Address
        if !card.address.isEmpty {
            let postal = CNMutablePostalAddress()
            postal.street = card.address
            contact.postalAddresses = [
                CNLabeledValue(label: CNLabelWork, value: postal)
            ]
        }

        // Social profiles
        var socials: [CNLabeledValue<CNSocialProfile>] = []
        if !card.linkedIn.isEmpty {
            socials.append(CNLabeledValue(
                label: "LinkedIn",
                value: CNSocialProfile(urlString: nil, username: card.linkedIn,
                                       userIdentifier: nil, service: CNSocialProfileServiceLinkedIn)
            ))
        }
        if !card.twitter.isEmpty {
            let handle = card.twitter.hasPrefix("@") ? String(card.twitter.dropFirst()) : card.twitter
            socials.append(CNLabeledValue(
                label: "Twitter",
                value: CNSocialProfile(urlString: nil, username: handle,
                                       userIdentifier: nil, service: CNSocialProfileServiceTwitter)
            ))
        }
        if !card.instagram.isEmpty {
            socials.append(CNLabeledValue(
                label: "Instagram",
                value: CNSocialProfile(urlString: nil, username: card.instagram,
                                       userIdentifier: nil, service: nil)
            ))
        }
        if !card.github.isEmpty {
            socials.append(CNLabeledValue(
                label: "GitHub",
                value: CNSocialProfile(urlString: "https://github.com/\(card.github)",
                                       username: card.github, userIdentifier: nil, service: nil)
            ))
        }
        contact.socialProfiles = socials

        // Note (custom fields)
        if !card.customFields.isEmpty {
            let noteLines = card.customFields.filter { !$0.value.isEmpty }.map { "\($0.label): \($0.value)" }
            contact.note = noteLines.joined(separator: "\n")
        }

        // Logo as contact image
        if let data = card.logoData {
            contact.imageData = data
        }

        // Save
        let saveRequest = CNSaveRequest()
        saveRequest.add(contact, toContainerWithIdentifier: nil)
        do {
            try store.execute(saveRequest)
            await MainActor.run { lastSavedName = card.displayName }
            return true
        } catch {
            await MainActor.run { lastError = error.localizedDescription }
            return false
        }
    }

    // MARK: - Import CNContact → BusinessCard

    func importContact(_ contact: CNContact) -> BusinessCard {
        var card = BusinessCard()

        let firstName = contact.givenName
        let lastName  = contact.familyName
        card.name = [firstName, lastName].filter { !$0.isEmpty }.joined(separator: " ")
        card.title   = contact.jobTitle
        card.company = contact.organizationName

        card.email   = contact.emailAddresses.first?.value as String? ?? ""
        card.phone   = contact.phoneNumbers.first?.value.stringValue ?? ""
        card.website = contact.urlAddresses.first?.value as String? ?? ""

        if let addr = contact.postalAddresses.first?.value {
            card.address = [addr.street, addr.city, addr.state]
                .filter { !$0.isEmpty }
                .joined(separator: ", ")
        }

        for profile in contact.socialProfiles {
            let service = profile.value.service?.lowercased() ?? ""
            let username = profile.value.username
            switch true {
            case service.contains("linkedin"):  card.linkedIn  = username
            case service.contains("twitter"):   card.twitter   = "@\(username)"
            case service.contains("instagram"): card.instagram = username
            default:
                if !username.isEmpty {
                    card.customFields.append(CustomField(label: profile.label ?? "Profile", value: username))
                }
            }
        }

        if let imageData = contact.imageData {
            card.logoData = imageData
        }

        return card
    }

    // MARK: - Fetch all contacts (for import picker)

    func fetchAllContacts() throws -> [CNContact] {
        let keys: [CNKeyDescriptor] = [
            CNContactGivenNameKey    as CNKeyDescriptor,
            CNContactFamilyNameKey   as CNKeyDescriptor,
            CNContactJobTitleKey     as CNKeyDescriptor,
            CNContactOrganizationNameKey as CNKeyDescriptor,
            CNContactEmailAddressesKey   as CNKeyDescriptor,
            CNContactPhoneNumbersKey     as CNKeyDescriptor,
            CNContactUrlAddressesKey     as CNKeyDescriptor,
            CNContactPostalAddressesKey  as CNKeyDescriptor,
            CNContactSocialProfilesKey   as CNKeyDescriptor,
            CNContactThumbnailImageDataKey as CNKeyDescriptor,
            CNContactImageDataAvailableKey as CNKeyDescriptor
        ]
        let request = CNContactFetchRequest(keysToFetch: keys)
        request.sortOrder = .givenName
        var contacts: [CNContact] = []
        try store.enumerateContacts(with: request) { contact, _ in contacts.append(contact) }
        return contacts
    }
}
