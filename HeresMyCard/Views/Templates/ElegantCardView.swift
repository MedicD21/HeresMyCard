import SwiftUI

// MARK: - Elegant Template
// Soft cream/white gradient, delicate serif-feeling typography, subtle ornament.

struct ElegantCardView: View {
    let card: BusinessCard
    var isPreview: Bool = false

    private var accent: Color { card.accentColor }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let pad: CGFloat = w * 0.07

            ZStack {
                // Soft ivory background
                LinearGradient(
                    colors: [Color(hex: "#FDFCFB")!, Color(hex: "#F5F0EB")!],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                // Subtle decorative arc
                Circle()
                    .stroke(accent.opacity(0.1), lineWidth: h * 0.025)
                    .frame(width: h * 1.6, height: h * 1.6)
                    .offset(x: w * 0.55, y: -h * 0.2)

                // Thin border
                RoundedRectangle(cornerRadius: CardGeometry.cornerRadius, style: .continuous)
                    .stroke(accent.opacity(0.2), lineWidth: 0.75)

                // Content
                VStack(spacing: 0) {
                    // Top: Logo + ornament
                    HStack {
                        if card.hasLogo {
                            CardLogoView(card: card, maxSize: w * 0.12)
                        }
                        Spacer()
                        // Ornamental dots
                        HStack(spacing: w * 0.012) {
                            ForEach(0..<3) { i in
                                Circle()
                                    .fill(accent.opacity(0.3 + Double(i) * 0.15))
                                    .frame(width: w * 0.012, height: w * 0.012)
                            }
                        }
                    }
                    .padding(.horizontal, pad)
                    .padding(.top, pad * 0.9)

                    Spacer()

                    // Center: Name (large, centered)
                    VStack(spacing: h * 0.02) {
                        Text(card.name.isEmpty ? "Your Name" : card.name)
                            .font(.system(size: w * 0.068, weight: .light, design: .serif))
                            .foregroundStyle(Color(.label))
                            .multilineTextAlignment(.center)
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)

                        // Ornament line
                        HStack(spacing: w * 0.025) {
                            line(accent: accent)
                            Image(systemName: "diamond.fill")
                                .font(.system(size: w * 0.022))
                                .foregroundStyle(accent)
                            line(accent: accent)
                        }
                        .frame(width: w * 0.55)

                        if !card.title.isEmpty {
                            Text(card.title)
                                .font(.system(size: w * 0.036, weight: .regular, design: .serif))
                                .foregroundStyle(accent)
                                .lineLimit(1)
                        }
                        if !card.company.isEmpty {
                            Text(card.company)
                                .font(.system(size: w * 0.031, weight: .light))
                                .foregroundStyle(Color(.secondaryLabel))
                                .lineLimit(1)
                        }
                    }

                    Spacer()

                    // Bottom contact
                    HStack(spacing: w * 0.055) {
                        if !card.email.isEmpty   { elegantContact("envelope", text: card.email,   w: w) }
                        if !card.phone.isEmpty   { elegantContact("phone",    text: card.phone,   w: w) }
                        if !card.website.isEmpty { elegantContact("globe",    text: card.website, w: w) }
                    }
                    .padding(.horizontal, pad)
                    .padding(.bottom, pad * 0.9)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: CardGeometry.cornerRadius, style: .continuous))
            .shadow(color: Color(.sRGBLinear, white: 0, opacity: 0.08), radius: 16, x: 0, y: 4)
        }
    }

    private func line(accent: Color) -> some View {
        Rectangle()
            .fill(accent.opacity(0.35))
            .frame(height: 0.5)
    }

    private func elegantContact(_ icon: String, text: String, w: CGFloat) -> some View {
        VStack(spacing: h * 0.018) {
            Image(systemName: icon)
                .font(.system(size: w * 0.03))
                .foregroundStyle(accent)
            Text(text)
                .font(.system(size: w * 0.026, weight: .light, design: .serif))
                .foregroundStyle(Color(.secondaryLabel))
                .lineLimit(1)
        }
    }
}

#Preview {
    var c = BusinessCard.sample
    let _ = { c.template = .elegant; c.accentColorHex = "#9B72CF" }()
    return ElegantCardView(card: c)
        .aspectRatio(1.75, contentMode: .fit)
        .padding()
}
