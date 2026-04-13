import SwiftUI

// MARK: - Executive Template
// Dark charcoal background with gold accents. Prestigious.

struct ExecutiveCardView: View {
    let card: BusinessCard
    var isPreview: Bool = false

    private var accent: Color { card.accentColor }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let pad: CGFloat = w * 0.07

            ZStack {
                // Dark background gradient
                LinearGradient(
                    colors: [Color(hex: "#1A1A2E")!, Color(hex: "#16213E")!],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                // Decorative corner accent
                VStack {
                    HStack {
                        Spacer()
                        ZStack {
                            Circle()
                                .fill(accent.opacity(0.15))
                                .frame(width: h * 0.9, height: h * 0.9)
                                .offset(x: h * 0.35, y: -h * 0.25)
                        }
                    }
                    Spacer()
                }

                // Content
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Logo or monogram
                        if card.hasLogo {
                            CardLogoView(card: card, maxSize: w * 0.12)
                                .padding(.bottom, h * 0.04)
                        } else {
                            monogram(w: w, h: h)
                                .padding(.bottom, h * 0.04)
                        }

                        // Name
                        Text(card.name.isEmpty ? "Your Name" : card.name)
                            .font(.system(size: w * 0.063, weight: .bold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)

                        // Title
                        if !card.title.isEmpty {
                            Text(card.title.uppercased())
                                .font(.system(size: w * 0.03, weight: .medium, design: .monospaced))
                                .foregroundStyle(accent)
                                .tracking(1.5)
                                .padding(.top, h * 0.012)
                        }

                        // Divider
                        Rectangle()
                            .fill(accent.opacity(0.5))
                            .frame(height: 0.5)
                            .padding(.top, h * 0.04)
                            .padding(.bottom, h * 0.03)

                        // Contact info
                        HStack(spacing: w * 0.06) {
                            if !card.email.isEmpty {
                                execContact(icon: "envelope.fill", text: card.email, w: w)
                            }
                            if !card.phone.isEmpty {
                                execContact(icon: "phone.fill", text: card.phone, w: w)
                            }
                        }
                    }
                    .padding(.leading, pad)
                    .padding(.bottom, pad)

                    Spacer()

                    // Company name vertical
                    if !card.company.isEmpty {
                        Text(card.company)
                            .font(.system(size: w * 0.028, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.3))
                            .rotationEffect(.degrees(-90))
                            .fixedSize()
                            .padding(.trailing, pad * 0.6)
                            .padding(.bottom, pad * 0.6)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: CardGeometry.cornerRadius, style: .continuous))
            .shadow(color: .black.opacity(0.35), radius: 20, x: 0, y: 8)
        }
    }

    private func monogram(w: CGFloat, h: CGFloat) -> some View {
        let initials = card.name.split(separator: " ").compactMap { $0.first }.prefix(2).map(String.init).joined()
        return Text(initials.isEmpty ? "?" : initials)
            .font(.system(size: w * 0.06, weight: .bold))
            .foregroundStyle(accent)
            .frame(width: w * 0.1, height: w * 0.1)
            .background(accent.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func execContact(icon: String, text: String, w: CGFloat) -> some View {
        HStack(spacing: w * 0.018) {
            Image(systemName: icon)
                .font(.system(size: w * 0.026))
                .foregroundStyle(accent)
            Text(text)
                .font(.system(size: w * 0.028))
                .foregroundStyle(.white.opacity(0.7))
                .lineLimit(1)
        }
    }
}

#Preview {
    var c = BusinessCard.sample
    let _ = { c.template = .executive }()
    return ExecutiveCardView(card: c)
        .aspectRatio(1.75, contentMode: .fit)
        .padding()
        .background(Color.black)
}
