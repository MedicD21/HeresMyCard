import SwiftUI

// MARK: - ReceivedCardsView

struct ReceivedCardsView: View {
    @Environment(CardStore.self) private var store
    @State private var showImportPreview: ReceivedCard?
    @State private var showContactsImport = false
    @State private var showScanner = false
    @State private var selectedFilter: ReceivedCard.ReceiveSource? = nil

    private var filtered: [ReceivedCard] {
        guard let f = selectedFilter else { return store.receivedCards }
        return store.receivedCards.filter { $0.source == f }
    }

    var body: some View {
        NavigationStack {
            Group {
                if store.receivedCards.isEmpty {
                    emptyState
                } else {
                    cardList
                }
            }
            .navigationTitle("Inbox")
            .toolbar { toolbarContent }
            .task { store.markAllReceivedRead() }
            .sheet(item: $showImportPreview) { received in
                ImportPreviewSheet(card: received.card) { finalized in
                    store.add(finalized)
                    store.deleteReceived(received)
                }
            }
            .sheet(isPresented: $showContactsImport) {
                ContactsImportView()
            }
            .sheet(isPresented: $showScanner) {
                CardScannerView()
            }
        }
    }

    // MARK: - List

    private var cardList: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Source filter chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        filterChip(nil, label: "All")
                        ForEach(ReceivedCard.ReceiveSource.allCases, id: \.self) { source in
                            filterChip(source, label: source.displayName)
                        }
                    }
                    .padding(.horizontal, AppTheme.Spacing.md)
                    .padding(.vertical, AppTheme.Spacing.sm)
                }

                // Cards
                LazyVStack(spacing: 12) {
                    ForEach(filtered) { received in
                        receivedRow(received)
                    }
                }
                .padding(AppTheme.Spacing.md)
            }
        }
        .background(Color(.systemGroupedBackground))
    }

    // MARK: - Row

    private func receivedRow(_ received: ReceivedCard) -> some View {
        HStack(spacing: AppTheme.Spacing.md) {
            // Mini card preview
            CardRenderView(card: received.card, isPreview: true)
                .frame(width: 110)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 2)
                .overlay(alignment: .topTrailing) {
                    if received.isNew {
                        Circle().fill(.blue).frame(width: 10, height: 10)
                            .offset(x: 3, y: -3)
                    }
                }

            VStack(alignment: .leading, spacing: 5) {
                Text(received.card.displayName)
                    .font(.system(size: 15, weight: .semibold))
                    .lineLimit(1)
                if !received.card.title.isEmpty {
                    Text(received.card.title)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                if !received.card.company.isEmpty {
                    Text(received.card.company)
                        .font(.caption)
                        .foregroundStyle(received.card.accentColor)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)

                // Source badge + time
                HStack(spacing: 6) {
                    Label(received.source.displayName, systemImage: received.source.icon)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color(hex: received.source.color) ?? .secondary)

                    Text("·")
                        .foregroundStyle(.tertiary)

                    Text(received.receivedAt.formatted(.relative(presentation: .named)))
                        .font(.system(size: 11))
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(.vertical, 8)

            Spacer()

            // Actions
            VStack(spacing: 8) {
                Button {
                    showImportPreview = received
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(Color.accentColor)
                }

                Menu {
                    Button { showImportPreview = received } label: {
                        Label("Add to My Cards", systemImage: "plus.circle")
                    }
                    Button { store.deleteReceived(received) } label: {
                        Label("Delete", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.system(size: 18))
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.trailing, 4)
        }
        .padding(AppTheme.Spacing.sm)
        .cardSurface()
    }

    // MARK: - Filter Chip

    private func filterChip(_ source: ReceivedCard.ReceiveSource?, label: String) -> some View {
        let isSelected = selectedFilter == source
        return Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { selectedFilter = source }
        } label: {
            Text(label)
                .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                .padding(.horizontal, 12).padding(.vertical, 7)
                .background(isSelected ? Color.accentColor : Color(.tertiarySystemFill))
                .foregroundStyle(isSelected ? .white : Color(.secondaryLabel))
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: AppTheme.Spacing.xl) {
            Spacer()
            ZStack {
                Circle().fill(Color.accentColor.opacity(0.1)).frame(width: 110, height: 110)
                Image(systemName: "tray").font(.system(size: 48, weight: .light))
                    .foregroundStyle(Color.accentColor)
            }
            VStack(spacing: AppTheme.Spacing.xs) {
                Text("Inbox is Empty").font(.system(size: 22, weight: .bold))
                Text("Cards you receive via NFC, QR scan,\nNearby Share, or scanner appear here.")
                    .font(.subheadline).foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            VStack(spacing: AppTheme.Spacing.sm) {
                Button { showScanner = true } label: {
                    Label("Scan a Card", systemImage: "camera.viewfinder").primaryButton()
                }
                Button { showContactsImport = true } label: {
                    Label("Import from Contacts", systemImage: "person.crop.circle.badge.plus")
                        .secondaryButton()
                }
            }
            .padding(.horizontal, 40)
            Spacer()
        }
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            Menu {
                Button { showScanner = true } label: {
                    Label("Scan a Card", systemImage: "camera.viewfinder")
                }
                Button { showContactsImport = true } label: {
                    Label("From Contacts", systemImage: "person.crop.circle")
                }
                if !store.receivedCards.isEmpty {
                    Divider()
                    Button(role: .destructive) {
                        store.receivedCards.forEach { store.deleteReceived($0) }
                    } label: {
                        Label("Clear All", systemImage: "trash")
                    }
                }
            } label: {
                Image(systemName: "ellipsis.circle")
            }
        }
    }
}

#Preview {
    ReceivedCardsView().environment(CardStore())
}
