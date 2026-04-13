import SwiftUI

// MARK: - WatchContentView
// Root view for the watchOS companion app.
// Shows the primary card's QR code and a scrollable card list.

struct WatchContentView: View {
    @Environment(WatchCardStore.self) private var store

    var body: some View {
        if store.cards.isEmpty {
            emptyState
        } else {
            cardList
        }
    }

    // MARK: - Card List

    private var cardList: some View {
        List {
            // Primary card QR — always first
            if let primary = store.primaryCard {
                NavigationLink {
                    WatchQRView(card: primary)
                } label: {
                    primaryRow(primary)
                }
            }

            // Other cards
            ForEach(store.cards.dropFirst()) { card in
                NavigationLink {
                    WatchQRView(card: card)
                } label: {
                    cardRow(card)
                }
            }
        }
        .navigationTitle("My Cards")
    }

    private func primaryRow(_ card: WatchCard) -> some View {
        HStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(watchColor(card.accentColorHex).opacity(0.2))
                    .frame(width: 34, height: 34)
                Image(systemName: "qrcode")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(watchColor(card.accentColorHex))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(card.name.isEmpty ? "My Card" : card.name)
                    .font(.system(size: 14, weight: .semibold))
                    .lineLimit(1)
                Text("Primary")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func cardRow(_ card: WatchCard) -> some View {
        HStack(spacing: 8) {
            Circle()
                .fill(watchColor(card.accentColorHex))
                .frame(width: 8, height: 8)
            VStack(alignment: .leading, spacing: 2) {
                Text(card.name.isEmpty ? "Unnamed" : card.name)
                    .font(.system(size: 13, weight: .medium))
                    .lineLimit(1)
                if !card.company.isEmpty {
                    Text(card.company)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "rectangle.stack")
                .font(.system(size: 32, weight: .light))
                .foregroundStyle(.secondary)
            Text("No Cards")
                .font(.headline)
            Text("Open HeresMyCard on your iPhone to create a card.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }

    // MARK: - Helpers

    private func watchColor(_ hex: String) -> Color {
        Color(hex: hex) ?? .blue
    }
}

// MARK: - Color(hex:) for Watch
// Lightweight hex extension — watchOS doesn't have UIColor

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
