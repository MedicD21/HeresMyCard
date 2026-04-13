import SwiftUI
import Contacts
import ContactsUI

// MARK: - ContactsImportView
// Browse and import contacts from the address book as new business cards.

struct ContactsImportView: View {
    @Environment(CardStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var service = ContactsService()
    @State private var contacts: [CNContact] = []
    @State private var searchText = ""
    @State private var isLoading = true
    @State private var error: String?
    @State private var importedCard: BusinessCard?
    @State private var showPreview = false

    private var filtered: [CNContact] {
        guard !searchText.isEmpty else { return contacts }
        return contacts.filter {
            let name = "\($0.givenName) \($0.familyName)".lowercased()
            let org  = $0.organizationName.lowercased()
            let q    = searchText.lowercased()
            return name.contains(q) || org.contains(q)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    loadingView
                } else if service.isDenied {
                    deniedView
                } else if let err = error {
                    errorView(err)
                } else if contacts.isEmpty {
                    emptyView
                } else {
                    contactList
                }
            }
            .navigationTitle("Import Contact")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Search contacts…")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .sheet(isPresented: $showPreview) {
                if let card = importedCard {
                    ImportPreviewSheet(card: card) { finalized in
                        store.add(finalized)
                        dismiss()
                    }
                }
            }
            .task { await loadContacts() }
        }
    }

    // MARK: - Contact List

    private var contactList: some View {
        List(filtered, id: \.identifier) { contact in
            Button {
                importedCard = service.importContact(contact)
                showPreview = true
            } label: {
                HStack(spacing: AppTheme.Spacing.md) {
                    // Avatar
                    contactAvatar(contact)

                    VStack(alignment: .leading, spacing: 3) {
                        Text("\(contact.givenName) \(contact.familyName)")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.primary)
                            .lineLimit(1)

                        if !contact.organizationName.isEmpty || !contact.jobTitle.isEmpty {
                            let sub = [contact.jobTitle, contact.organizationName]
                                .filter { !$0.isEmpty }.joined(separator: " · ")
                            Text(sub)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }

                    Spacer()

                    Image(systemName: "plus.circle")
                        .font(.system(size: 18))
                        .foregroundStyle(Color.accentColor)
                }
                .padding(.vertical, 4)
            }
            .buttonStyle(.plain)
        }
    }

    private func contactAvatar(_ contact: CNContact) -> some View {
        ZStack {
            Circle()
                .fill(Color.accentColor.opacity(0.12))
                .frame(width: 42, height: 42)

            if contact.imageDataAvailable, let data = contact.thumbnailImageData,
               let ui = UIImage(data: data) {
                Image(uiImage: ui)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 42, height: 42)
                    .clipShape(Circle())
            } else {
                let initials = String(contact.givenName.prefix(1)) + String(contact.familyName.prefix(1))
                Text(initials.isEmpty ? "?" : initials)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.accentColor)
            }
        }
    }

    // MARK: - States

    private var loadingView: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            ProgressView()
                .scaleEffect(1.4)
            Text("Loading contacts…")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var deniedView: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            Image(systemName: "person.crop.circle.badge.exclamationmark")
                .font(.system(size: 52))
                .foregroundStyle(.secondary)
            Text("Contacts Access Denied")
                .font(.headline)
            Text("Enable Contacts access in Settings to import contacts.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Open Settings") {
                UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!)
            }
            .secondaryButton()
            .frame(maxWidth: 220)
        }
        .padding()
    }

    private func errorView(_ msg: String) -> some View {
        VStack(spacing: AppTheme.Spacing.md) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48))
                .foregroundStyle(.orange)
            Text("Could not load contacts")
                .font(.headline)
            Text(msg)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }

    private var emptyView: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            Image(systemName: "person.2.slash")
                .font(.system(size: 52))
                .foregroundStyle(.secondary)
            Text("No Contacts Found")
                .font(.headline)
        }
    }

    // MARK: - Load

    private func loadContacts() async {
        isLoading = true
        defer { isLoading = false }

        let granted = await service.requestAccess()
        guard granted else { return }

        do {
            contacts = try service.fetchAllContacts()
        } catch {
            self.error = error.localizedDescription
        }
    }
}

// MARK: - ImportPreviewSheet

struct ImportPreviewSheet: View {
    @State var card: BusinessCard
    let onImport: (BusinessCard) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var showEditor = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppTheme.Spacing.xl) {
                    CardRenderView(card: card)
                        .padding(.horizontal, 28)
                        .shadow(color: .black.opacity(0.12), radius: 20, x: 0, y: 8)
                        .padding(.top, AppTheme.Spacing.xl)

                    // Template quick-pick for the imported card
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                        Text("Choose Template")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .textCase(.uppercase)
                            .tracking(0.5)
                            .padding(.leading, 4)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: AppTheme.Spacing.sm) {
                                ForEach(CardTemplate.allCases) { template in
                                    templateChip(template)
                                }
                            }
                        }
                    }

                    VStack(spacing: AppTheme.Spacing.sm) {
                        Button {
                            onImport(card)
                        } label: {
                            Label("Import to HeresMyCard", systemImage: "plus.circle.fill")
                                .primaryButton()
                        }

                        Button {
                            showEditor = true
                        } label: {
                            Label("Edit Before Importing", systemImage: "pencil")
                                .secondaryButton()
                        }
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.md)
                .padding(.bottom, AppTheme.Spacing.xxl)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Preview Card")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Back") { dismiss() }
                }
            }
            .sheet(isPresented: $showEditor) {
                CardEditorView(viewModel: CardEditorViewModel(card: card))
            }
        }
    }

    private func templateChip(_ template: CardTemplate) -> some View {
        let isSelected = card.template == template
        return Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                card.template = template
                card.accentColorHex = template.defaultAccentHex
            }
        } label: {
            Text(template.displayName)
                .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(isSelected ? Color.accentColor : Color(.tertiarySystemFill))
                .foregroundStyle(isSelected ? .white : Color(.secondaryLabel))
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - SaveToContactsButton (reusable)

struct SaveToContactsButton: View {
    let card: BusinessCard
    @State private var service = ContactsService()
    @State private var showConfirm = false
    @State private var isSaving = false
    @State private var result: SaveResult?

    enum SaveResult { case success(String), failure(String) }

    var body: some View {
        Button {
            save()
        } label: {
            HStack {
                if isSaving {
                    ProgressView()
                        .scaleEffect(0.8)
                } else {
                    Image(systemName: resultIcon)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(resultColor)
                }
                Text(resultLabel)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(resultColor)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(resultColor.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(isSaving)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: result != nil)
    }

    private var resultIcon: String {
        switch result {
        case .success:  return "person.crop.circle.badge.checkmark"
        case .failure:  return "exclamationmark.triangle"
        case nil:       return "person.crop.circle.badge.plus"
        }
    }

    private var resultLabel: String {
        switch result {
        case .success(let n): return "Saved \(n)"
        case .failure:        return "Save Failed — Tap to Retry"
        case nil:             return "Save to Contacts"
        }
    }

    private var resultColor: Color {
        switch result {
        case .success: return .green
        case .failure: return .red
        case nil:      return Color.accentColor
        }
    }

    private func save() {
        isSaving = true
        result = nil
        Task {
            let success = await service.saveToContacts(card)
            await MainActor.run {
                isSaving = false
                result = success
                    ? .success(card.displayName)
                    : .failure(service.lastError ?? "Unknown error")
            }
        }
    }
}

#Preview {
    ContactsImportView()
        .environment(CardStore())
}
