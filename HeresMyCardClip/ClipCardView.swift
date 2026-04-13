import SwiftUI
import Contacts
import ContactsUI

// MARK: - ClipCardView
// The main App Clip UI. Shows the received card with contact info
// and two CTAs: Save to Contacts and Get the Full App.

struct ClipCardView: View {
    let card: ClipCard
    @Binding var showGetApp: Bool

    @State private var saveState: SaveState = .idle
    @State private var showContactsSheet = false

    enum SaveState { case idle, saving, success, failure }

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                // Card visual
                cardVisual
                    .padding(.top, 24)

                // Action buttons
                actionButtons
                    .padding(.horizontal, 24)

                // Contact details
                if hasContactInfo {
                    contactDetails
                        .padding(.horizontal, 24)
                }

                // App Clip badge
                clipBadge
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)
            }
        }
        .background(Color(.systemGroupedBackground))
        .sheet(isPresented: $showContactsSheet) {
            ContactsPermissionView(card: card, onSave: handleSave)
        }
    }

    // MARK: - Card Visual

    private var cardVisual: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [accentColor, accentColor.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: accentColor.opacity(0.35), radius: 20, x: 0, y: 10)

            VStack(alignment: .leading, spacing: 8) {
                Spacer()
                if !card.name.isEmpty {
                    Text(card.name)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(.white)
                }
                if !card.title.isEmpty {
                    Text(card.title)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.white.opacity(0.85))
                }
                if !card.company.isEmpty {
                    Text(card.company)
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.7))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
        }
        .frame(height: 190)
        .padding(.horizontal, 24)
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button {
                showContactsSheet = true
            } label: {
                HStack {
                    Image(systemName: saveState == .success ? "checkmark.circle.fill" : "person.crop.circle.badge.plus")
                    Text(saveButtonLabel)
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(saveState == .success ? Color.green : accentColor)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .animation(.spring(response: 0.3), value: saveState)
            }
            .disabled(saveState == .saving || saveState == .success)

            Button {
                showGetApp = true
            } label: {
                HStack {
                    Image(systemName: "arrow.down.app.fill")
                    Text("Get HeresMyCard Free")
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(accentColor)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(accentColor.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
    }

    private var saveButtonLabel: String {
        switch saveState {
        case .idle:    return "Save to Contacts"
        case .saving:  return "Saving…"
        case .success: return "Saved!"
        case .failure: return "Try Again"
        }
    }

    // MARK: - Contact Details

    private var hasContactInfo: Bool {
        !card.email.isEmpty || !card.phone.isEmpty || !card.website.isEmpty
    }

    private var contactDetails: some View {
        VStack(spacing: 0) {
            if !card.email.isEmpty {
                contactRow(icon: "envelope.fill", value: card.email)
                if !card.phone.isEmpty || !card.website.isEmpty {
                    Divider().padding(.leading, 44)
                }
            }
            if !card.phone.isEmpty {
                contactRow(icon: "phone.fill", value: card.phone)
                if !card.website.isEmpty {
                    Divider().padding(.leading, 44)
                }
            }
            if !card.website.isEmpty {
                contactRow(icon: "globe", value: card.website)
            }
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }

    private func contactRow(icon: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(accentColor)
                .frame(width: 28)
                .padding(.leading, 16)

            Text(value)
                .font(.system(size: 14))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .padding(.vertical, 14)

            Spacer()
        }
    }

    // MARK: - App Clip Badge

    private var clipBadge: some View {
        HStack(spacing: 8) {
            Image(systemName: "app.badge.checkmark")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
            Text("Shared via HeresMyCard")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }

    // MARK: - Helpers

    private var accentColor: Color {
        Color(hex: card.colorHex) ?? .accentColor
    }

    private func handleSave(authorized: Bool) {
        guard authorized else { saveState = .failure; return }
        saveState = .saving
        Task {
            let store = CNContactStore()
            let contact = CNMutableContact()
            contact.givenName  = card.name.components(separatedBy: " ").first ?? card.name
            contact.familyName = card.name.components(separatedBy: " ").dropFirst().joined(separator: " ")
            contact.jobTitle   = card.title
            contact.organizationName = card.company
            if !card.email.isEmpty {
                contact.emailAddresses = [CNLabeledValue(label: CNLabelWork, value: card.email as NSString)]
            }
            if !card.phone.isEmpty {
                contact.phoneNumbers = [CNLabeledValue(label: CNLabelWork, value: CNPhoneNumber(stringValue: card.phone))]
            }
            if !card.website.isEmpty {
                let url = card.website.hasPrefix("http") ? card.website : "https://\(card.website)"
                contact.urlAddresses = [CNLabeledValue(label: CNLabelWork, value: url as NSString)]
            }
            let req = CNSaveRequest()
            req.add(contact, toContainerWithIdentifier: nil)
            do {
                try store.execute(req)
                await MainActor.run { saveState = .success }
            } catch {
                await MainActor.run { saveState = .failure }
            }
        }
    }
}

// MARK: - Color(hex:)

extension Color {
    init?(hex: String) {
        let h = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        guard h.count == 6, let rgb = UInt64(h, radix: 16) else { return nil }
        self.init(
            red:   Double((rgb >> 16) & 0xFF) / 255,
            green: Double((rgb >>  8) & 0xFF) / 255,
            blue:  Double( rgb        & 0xFF) / 255
        )
    }
}

// MARK: - ContactsPermissionView

struct ContactsPermissionView: View {
    let card: ClipCard
    let onSave: (Bool) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "person.crop.circle.badge.plus")
                .font(.system(size: 56, weight: .light))
                .foregroundStyle(.accentColor)

            VStack(spacing: 8) {
                Text("Save to Contacts")
                    .font(.title2.bold())
                Text("Add \(card.name.isEmpty ? "this contact" : card.name) to your address book.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }

            Spacer()

            VStack(spacing: 12) {
                Button {
                    Task {
                        let store = CNContactStore()
                        let status = await store.requestAccess(for: .contacts)
                        dismiss()
                        onSave(status)
                    }
                } label: {
                    Text("Allow & Save")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color.accentColor)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }

                Button("Not Now") {
                    dismiss()
                    onSave(false)
                }
                .font(.system(size: 15))
                .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
    }
}

// MARK: - GetFullAppSheet

struct GetFullAppSheet: View {
    @Environment(\.dismiss) private var dismiss

    private let appStoreURL = URL(string: "https://apps.apple.com/app/heresmycard/id000000000")!

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            // App icon placeholder
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color.accentColor)
                    .frame(width: 90, height: 90)
                Image(systemName: "rectangle.stack.fill")
                    .font(.system(size: 40, weight: .bold))
                    .foregroundStyle(.white)
            }

            VStack(spacing: 10) {
                Text("HeresMyCard")
                    .font(.system(size: 26, weight: .bold))
                Text("Create and share beautiful digital\nbusiness cards with NFC, QR codes,\nApple Wallet, and more.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            VStack(spacing: 8) {
                featureRow("wave.3.forward.circle.fill", "One-tap NFC sharing")
                featureRow("qrcode", "Customizable QR codes")
                featureRow("wallet.pass.fill", "Apple Wallet integration")
                featureRow("rectangle.stack.fill", "Multiple card profiles")
            }
            .padding(.horizontal, 40)

            Spacer()

            VStack(spacing: 12) {
                Link(destination: appStoreURL) {
                    Text("Download on the App Store")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color.accentColor)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }

                Button("Maybe Later") { dismiss() }
                    .font(.system(size: 15))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
    }

    private func featureRow(_ icon: String, _ label: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(.accentColor)
                .frame(width: 24)
            Text(label)
                .font(.system(size: 15))
            Spacer()
        }
    }
}
