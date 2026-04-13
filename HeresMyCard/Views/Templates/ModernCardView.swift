import SwiftUI

// MARK: - Modern Template
// Bold oversized typography, geometric accent block, clean white layout.

struct ModernCardView: View {
    let card: BusinessCard
    var isPreview: Bool = false

    private var accent: Color { card.accentColor }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let pad: CGFloat = w * 0.065

            ZStack(alignment: .topLeading) {
                // White background
                Color(.systemBackground)

                // Bold bottom accent block
                VStack {
                    Spacer()
                    HStack(spacing: 0) {
                        accent
                            .frame(width: w * 0.38, height: h * 0.38)
                        Color.clear
                    }
                }

                // Contrast geometry
                Circle()
                    .fill(accent.opacity(0.08))
                    .frame(width: h * 1.1)
                    .offset(x: w * 0.45, y: h * 0.1)

                // Content
                VStack(alignment: .leading, spacing: 0) {
                    // Top row: Logo + company
                    HStack(alignment: .center) {
                        if card.hasLogo {
                            CardLogoView(card: card, maxSize: w * 0.1)
                        }
                        if !card.company.isEmpty {
                            Text(card.company.uppercased())
                                .font(.system(size: w * 0.03, weight: .bold))
                                .foregroundStyle(Color(.secondaryLabel))
                                .tracking(2)
                                .lineLimit(1)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, pad)
                    .padding(.top, pad * 0.9)

                    Spacer()

                    // Large name
                    VStack(alignment: .leading, spacing: h * 0.01) {
                        Text(card.name.isEmpty ? "Your" : nameFirst())
                            .font(.system(size: w * 0.085, weight: .black))
                            .foregroundStyle(Color(.label))
                            .lineLimit(1)
                            .minimumScaleFactor(0.4)
                        Text(card.name.isEmpty ? "Name" : nameLast())
                            .font(.system(size: w * 0.085, weight: .black))
                            .foregroundStyle(accent)
                            .lineLimit(1)
                            .minimumScaleFactor(0.4)
                    }
                    .padding(.horizontal, pad)

                    Spacer()

                    // Bottom row
                    HStack(alignment: .bottom) {
                        // Left: title + contact
                        VStack(alignment: .leading, spacing: h * 0.03) {
                            if !card.title.isEmpty {
                                Text(card.title)
                                    .font(.system(size: w * 0.033, weight: .semibold))
                                    .foregroundStyle(Color(.label))
                                    .lineLimit(1)
                            }
                            VStack(alignment: .leading, spacing: h * 0.025) {
                                if !card.email.isEmpty   { modernContact(card.email,   w: w) }
                                if !card.phone.isEmpty   { modernContact(card.phone,   w: w) }
                                if !card.website.isEmpty { modernContact(card.website, w: w) }
                            }
                        }
                        .padding(.leading, pad)
                        .padding(.bottom, pad)

                        Spacer()

                        // Right: social
                        VStack(spacing: h * 0.04) {
                            if !card.linkedIn.isEmpty  { socialDot(accent: accent, w: w) }
                            if !card.twitter.isEmpty   { socialDot(accent: accent, w: w) }
                        }
                        .padding(.trailing, pad * 0.6)
                        .padding(.bottom, pad * 0.6)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: CardGeometry.cornerRadius, style: .continuous))
            .shadow(color: Color(.label).opacity(0.08), radius: 16, x: 0, y: 4)
        }
    }

    private func nameFirst() -> String {
        let parts = card.name.split(separator: " ")
        return parts.first.map(String.init) ?? card.name
    }

    private func nameLast() -> String {
        let parts = card.name.split(separator: " ")
        return parts.count > 1 ? parts.dropFirst().joined(separator: " ") : ""
    }

    private func modernContact(_ text: String, w: CGFloat) -> some View {
        Text(text)
            .font(.system(size: w * 0.027))
            .foregroundStyle(Color(.secondaryLabel))
            .lineLimit(1)
    }

    private func socialDot(accent: Color, w: CGFloat) -> some View {
        Circle()
            .fill(accent.opacity(0.25))
            .frame(width: w * 0.045, height: w * 0.045)
    }
}

#Preview {
    var c = BusinessCard.sample
    let _ = { c.template = .modern; c.accentColorHex = "#007AFF" }()
    return ModernCardView(card: c)
        .aspectRatio(1.75, contentMode: .fit)
        .padding()
}
