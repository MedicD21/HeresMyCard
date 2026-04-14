import SwiftUI

// MARK: - CardDetailView
// Full-screen card viewer with all sharing options

struct CardDetailView: View {
    let card: BusinessCard
    @Environment(CardStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var showEditor      = false
    @State private var showNFC         = false
    @State private var showQR          = false
    @State private var showWallet      = false
    @State private var showShareSheet  = false
    @State private var showDeleteAlert = false
    @State private var showContacts    = false
    @State private var showNearby      = false
    @State private var showExport      = false
    @State private var showHistory     = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppTheme.Spacing.xl) {
                    // Big card render
                    CardRenderView(card: card)
                        .padding(.horizontal, 20)
                        .shadow(color: card.accentColor.opacity(0.2), radius: 24, x: 0, y: 10)
                        .padding(.top, AppTheme.Spacing.lg)
                        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: card.template)

                    // Share action grid
                    shareActions

                    // Save to Contacts
                    SaveToContactsButton(card: card)
                        .padding(.top, -AppTheme.Spacing.sm)

                    // Contact details
                    if hasContactInfo {
                        contactSection
                    }

                    // Custom fields
                    if !card.customFields.isEmpty {
                        customFieldsSection
                    }

                    // Card meta
                    metaSection
                }
                .padding(.horizontal, AppTheme.Spacing.md)
                .padding(.bottom, AppTheme.Spacing.xxl)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(card.displayName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
            .fullScreenCover(isPresented: $showEditor) {
                CardEditorView(viewModel: CardEditorViewModel(card: card))
            }
            .sheet(isPresented: $showNFC) {
                NFCShareView(card: card)
            }
            .sheet(isPresented: $showQR) {
                QRCodeView(card: card)
            }
            .sheet(isPresented: $showWallet) {
                WalletView(card: card)
            }
            .sheet(isPresented: $showShareSheet) {
                ShareSheet(items: [card.vCardString])
            }
            .sheet(isPresented: $showContacts) {
                ContactsImportView()
            }
            .sheet(isPresented: $showNearby) {
                NearbyShareView(card: card)
            }
            .sheet(isPresented: $showExport) {
                ExportOptionsSheet(card: card)
            }
            .sheet(isPresented: $showHistory) {
                CardHistoryView(card: card)
            }
            .alert("Delete Card", isPresented: $showDeleteAlert) {
                Button("Delete", role: .destructive) {
                    store.delete(card)
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("\"\(card.displayName)\" will be permanently deleted.")
            }
        }
    }

    // MARK: - Share Actions

    private var shareActions: some View {
        LazyVGrid(
            columns: [GridItem(.flexible()), GridItem(.flexible()),
                      GridItem(.flexible()), GridItem(.flexible())],
            spacing: AppTheme.Spacing.sm
        ) {
            shareAction("NFC",    icon: "wave.3.forward.circle.fill",      color: Color(hex: "#00C7BE")!) { showNFC     = true }
            shareAction("QR Code",icon: "qrcode",                          color: Color(hex: "#6C47FF")!) { showQR      = true }
            shareAction("Nearby", icon: "antenna.radiowaves.left.and.right",color: Color(hex: "#FF9500")!) { showNearby  = true }
            shareAction("Wallet", icon: "wallet.pass.fill",                color: Color(hex: "#C9A84C")!) { showWallet  = true }
            shareAction("Export", icon: "arrow.up.doc.fill",               color: Color(hex: "#FF3B30")!) { showExport  = true }
            shareAction("Share",  icon: "square.and.arrow.up.fill",        color: Color(hex: "#007AFF")!) { showShareSheet = true }
        }
    }

    private func shareAction(_ label: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: AppTheme.Spacing.xs) {
                ZStack {
                    RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                        .fill(color.opacity(0.12))
                        .frame(height: 52)
                    Image(systemName: icon)
                        .font(.system(size: 22, weight: .medium))
                        .foregroundStyle(color)
                }
                Text(label)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Contact Section

    private var hasContactInfo: Bool {
        !card.email.isEmpty || !card.phone.isEmpty ||
        !card.website.isEmpty || !card.address.isEmpty
    }

    private var contactSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            SectionHeader(title: "Contact")
                .padding(.leading, 4)

            VStack(spacing: 0) {
                if !card.email.isEmpty {
                    tappableRow(icon: "envelope.fill", label: "Email", value: card.email) {
                        openURL("mailto:\(card.email)")
                    }
                    Divider().padding(.leading, 48)
                }
                if !card.phone.isEmpty {
                    tappableRow(icon: "phone.fill", label: "Phone", value: card.phone) {
                        openURL("tel:\(card.phone.filter { $0.isNumber || $0 == "+" })")
                    }
                    Divider().padding(.leading, 48)
                }
                if !card.website.isEmpty {
                    tappableRow(icon: "globe", label: "Website", value: card.website) {
                        let urlStr = card.website.hasPrefix("http") ? card.website : "https://\(card.website)"
                        openURL(urlStr)
                    }
                    if !card.address.isEmpty { Divider().padding(.leading, 48) }
                }
                if !card.address.isEmpty {
                    tappableRow(icon: "mappin.and.ellipse", label: "Address", value: card.address) {
                        let encoded = card.address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                        openURL("maps://?q=\(encoded)")
                    }
                }
            }
            .cardSurface()
        }
    }

    private func tappableRow(icon: String, label: String, value: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: AppTheme.Spacing.sm) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(card.accentColor)
                    .frame(width: 28)
                    .padding(.leading, AppTheme.Spacing.md)

                VStack(alignment: .leading, spacing: 2) {
                    Text(label)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(value)
                        .font(.system(size: 15))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                }
                .padding(.vertical, 10)
                .padding(.trailing, AppTheme.Spacing.md)

                Spacer()

                Image(systemName: "arrow.up.right")
                    .font(.system(size: 11))
                    .foregroundStyle(.tertiary)
                    .padding(.trailing, AppTheme.Spacing.md)
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Custom Fields

    private var customFieldsSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            SectionHeader(title: "Custom Fields")
                .padding(.leading, 4)

            VStack(spacing: 0) {
                ForEach(card.customFields.filter { !$0.value.isEmpty }) { field in
                    InfoRow(
                        icon: field.icon,
                        label: field.label,
                        value: field.value,
                        iconColor: card.accentColor
                    )
                    .padding(AppTheme.Spacing.md)
                    if field.id != card.customFields.last?.id {
                        Divider().padding(.leading, 48)
                    }
                }
            }
            .cardSurface()
        }
    }

    // MARK: - Meta

    private var metaSection: some View {
        VStack(spacing: 0) {
            HStack {
                Label("Template", systemImage: card.template.sfSymbol)
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
                Spacer()
                Text(card.template.displayName)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            .padding(AppTheme.Spacing.md)

            Divider().padding(.leading, AppTheme.Spacing.md)

            HStack {
                Label("Updated", systemImage: "clock")
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
                Spacer()
                Text(card.updatedAt.formatted(.relative(presentation: .named)))
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
            }
            .padding(AppTheme.Spacing.md)
        }
        .cardSurface()
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            Menu {
                Button { showEditor = true } label: {
                    Label("Edit Card", systemImage: "pencil")
                }
                Button { store.duplicate(card) } label: {
                    Label("Duplicate", systemImage: "doc.on.doc")
                }
                Button { showHistory = true } label: {
                    Label("Version History", systemImage: "clock.arrow.circlepath")
                }
                Divider()
                Button(role: .destructive) {
                    showDeleteAlert = true
                } label: {
                    Label("Delete Card", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.system(size: 20))
            }
        }
    }

    // MARK: - Helpers

    private func openURL(_ string: String) {
        guard let url = URL(string: string) else { return }
        UIApplication.shared.open(url)
    }
}

#Preview {
    CardDetailView(card: .sample)
        .environment(CardStore())
}
