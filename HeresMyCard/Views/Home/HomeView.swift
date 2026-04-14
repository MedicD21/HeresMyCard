import SwiftUI

// MARK: - HomeView

struct HomeView: View {
    @Environment(CardStore.self) private var store
    @State private var showEditor = false
    @State private var showingCardDetail: BusinessCard?
    @State private var editingCard: BusinessCard?
    @State private var showDeleteAlert = false
    @State private var cardToDelete: BusinessCard?
    @State private var searchText = ""
    @State private var isGridView = true
    @State private var showContactsImport = false

    private var filtered: [BusinessCard] {
        guard !searchText.isEmpty else { return store.cards }
        return store.cards.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.company.localizedCaseInsensitiveContains(searchText) ||
            $0.title.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if store.cards.isEmpty {
                    emptyState
                } else {
                    cardList
                }
            }
            .navigationTitle("HeresMyCard")
            .searchable(text: $searchText, prompt: "Search cards…")
            .toolbar { toolbarContent }
            .fullScreenCover(isPresented: $showEditor) {
                CardEditorView(viewModel: CardEditorViewModel())
            }
            .fullScreenCover(item: $editingCard) { card in
                CardEditorView(viewModel: CardEditorViewModel(card: card))
            }
            .sheet(item: $showingCardDetail) { card in
                CardDetailView(card: card)
            }
            .sheet(isPresented: $showContactsImport) {
                ContactsImportView()
            }
            .alert("Delete Card", isPresented: $showDeleteAlert, presenting: cardToDelete) { card in
                Button("Delete", role: .destructive) { store.delete(card) }
                Button("Cancel", role: .cancel) {}
            } message: { card in
                Text("\"\(card.displayName)\" will be permanently deleted.")
            }
        }
    }

    // MARK: - Card List

    private var cardList: some View {
        ScrollView {
            if isGridView {
                gridLayout
            } else {
                listLayout
            }
        }
        .background(Color(.systemGroupedBackground))
    }

    private var gridLayout: some View {
        LazyVGrid(
            columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible(), spacing: 16)],
            spacing: 16
        ) {
            ForEach(filtered) { card in
                CardGalleryItemView(card: card)
                    .onTapGesture { showingCardDetail = card }
                    .contextMenu { contextMenu(for: card) }
            }
        }
        .padding(16)
    }

    private var listLayout: some View {
        LazyVStack(spacing: 12) {
            ForEach(filtered) { card in
                CardListItemView(card: card)
                    .onTapGesture { showingCardDetail = card }
                    .contextMenu { contextMenu(for: card) }
            }
        }
        .padding(16)
    }

    // MARK: - Context Menu

    @ViewBuilder
    private func contextMenu(for card: BusinessCard) -> some View {
        Button {
            editingCard = card
        } label: {
            Label("Edit", systemImage: "pencil")
        }

        Button {
            store.duplicate(card)
        } label: {
            Label("Duplicate", systemImage: "doc.on.doc")
        }

        Button {
            showingCardDetail = card
        } label: {
            Label("Share", systemImage: "square.and.arrow.up")
        }

        Divider()

        Button(role: .destructive) {
            cardToDelete = card
            showDeleteAlert = true
        } label: {
            Label("Delete", systemImage: "trash")
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            Spacer()

            ZStack {
                Circle()
                    .fill(Color.accentColor.opacity(0.1))
                    .frame(width: 120, height: 120)
                Image(systemName: "rectangle.stack.badge.plus")
                    .font(.system(size: 48, weight: .light))
                    .foregroundStyle(Color.accentColor)
            }

            VStack(spacing: AppTheme.Spacing.xs) {
                Text("No Cards Yet")
                    .font(.system(size: 22, weight: .bold))
                Text("Create your first digital business card\nand share it via NFC or QR code.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            Button {
                showEditor = true
            } label: {
                Label("Create Your First Card", systemImage: "plus")
                    .primaryButton()
            }
            .padding(.horizontal, 40)

            Spacer()
        }
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarLeading) {
            Button {
                withAnimation { isGridView.toggle() }
            } label: {
                Image(systemName: isGridView ? "list.bullet" : "square.grid.2x2")
                    .symbolEffect(.bounce, value: isGridView)
            }
        }

        ToolbarItem(placement: .navigationBarTrailing) {
            Menu {
                Button {
                    showEditor = true
                } label: {
                    Label("New Card", systemImage: "rectangle.badge.plus")
                }
                Button {
                    showContactsImport = true
                } label: {
                    Label("Import from Contacts", systemImage: "person.crop.circle.badge.plus")
                }
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(Color.accentColor)
            }
        }
    }
}

// MARK: - CardGalleryItemView

struct CardGalleryItemView: View {
    let card: BusinessCard

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            CardRenderView(card: card, isPreview: true)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)

            VStack(alignment: .leading, spacing: 2) {
                Text(card.displayName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                if !card.title.isEmpty {
                    Text(card.title)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, 2)
        }
    }
}

// MARK: - CardListItemView

struct CardListItemView: View {
    let card: BusinessCard

    var body: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            CardRenderView(card: card, isPreview: true)
                .frame(width: 120)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 2)

            VStack(alignment: .leading, spacing: 4) {
                Text(card.displayName)
                    .font(.system(size: 16, weight: .semibold))
                    .lineLimit(1)
                if !card.title.isEmpty {
                    Text(card.title)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                if !card.company.isEmpty {
                    Text(card.company)
                        .font(.caption)
                        .foregroundStyle(card.accentColor)
                        .lineLimit(1)
                }
                Spacer()
                Label(card.template.displayName, systemImage: card.template.sfSymbol)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            .padding(.vertical, 8)

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(12)
        .cardSurface()
    }
}

#Preview {
    HomeView()
        .environment(CardStore())
}
