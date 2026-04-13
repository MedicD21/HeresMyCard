import SwiftUI

// MARK: - Creative Template
// Vibrant gradient with a bold diagonal accent band.

struct CreativeCardView: View {
    let card: BusinessCard
    var isPreview: Bool = false

    private var accent: Color { card.accentColor }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let pad: CGFloat = w * 0.065

            ZStack(alignment: .leading) {
                // Base white
                Color.white

                // Colorful left sidebar
                HStack(spacing: 0) {
                    ZStack {
                        LinearGradient(
                            colors: [accent, accent.opacity(0.7)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(width: w * 0.32)

                        // Diagonal cut
                        GeometryReader { g in
                            Path { path in
                                path.move(to: CGPoint(x: g.size.width, y: 0))
                                path.addLine(to: CGPoint(x: g.size.width, y: g.size.height))
                                path.addLine(to: CGPoint(x: g.size.width * 0.7, y: g.size.height))
                                path.addLine(to: CGPoint(x: g.size.width, y: 0))
                            }
                            .fill(Color.white)
                        }
                        .frame(width: w * 0.32)

                        // Left content
                        VStack(spacing: h * 0.05) {
                            // Logo
                            if card.hasLogo {
                                CardLogoView(card: card, maxSize: w * 0.15)
                            } else {
                                initials(w: w)
                            }
                            Spacer()
                            // Social icons
                            VStack(spacing: h * 0.04) {
                                if !card.linkedIn.isEmpty  { socialIcon("linkedin.square.fill",   w: w) }
                                if !card.twitter.isEmpty   { socialIcon("xmark.circle.fill",      w: w) }
                                if !card.instagram.isEmpty { socialIcon("camera.circle.fill",     w: w) }
                            }
                        }
                        .padding(.vertical, pad * 0.9)
                        .frame(width: w * 0.23)
                    }

                    Spacer()
                }

                // Right content
                HStack {
                    Spacer(minLength: w * 0.36)

                    VStack(alignment: .leading, spacing: 0) {
                        Spacer()

                        Text(card.name.isEmpty ? "Your Name" : card.name)
                            .font(.system(size: w * 0.065, weight: .bold))
                            .foregroundStyle(Color(.label))
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)

                        if !card.title.isEmpty {
                            Text(card.title)
                                .font(.system(size: w * 0.036, weight: .medium))
                                .foregroundStyle(accent)
                                .padding(.top, h * 0.015)
                        }
                        if !card.company.isEmpty {
                            Text(card.company)
                                .font(.system(size: w * 0.033))
                                .foregroundStyle(Color(.secondaryLabel))
                                .padding(.top, h * 0.008)
                        }

                        Spacer()

                        Divider()
                            .background(accent.opacity(0.3))
                            .padding(.bottom, h * 0.035)

                        VStack(alignment: .leading, spacing: h * 0.035) {
                            if !card.email.isEmpty   { creativeRow("envelope",  card.email,   accent: accent, w: w) }
                            if !card.phone.isEmpty   { creativeRow("phone",     card.phone,   accent: accent, w: w) }
                            if !card.website.isEmpty { creativeRow("globe",     card.website, accent: accent, w: w) }
                        }

                        Spacer(minLength: pad * 0.8)
                    }
                    .padding(.trailing, pad)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: CardGeometry.cornerRadius, style: .continuous))
            .shadow(color: accent.opacity(0.25), radius: 16, x: 0, y: 6)
        }
    }

    private func initials(w: CGFloat) -> some View {
        let letters = card.name.split(separator: " ").compactMap { $0.first }.prefix(2).map(String.init).joined()
        return Text(letters.isEmpty ? "?" : letters)
            .font(.system(size: w * 0.07, weight: .bold))
            .foregroundStyle(.white)
    }

    private func socialIcon(_ name: String, w: CGFloat) -> some View {
        Image(systemName: name)
            .font(.system(size: w * 0.055))
            .foregroundStyle(.white.opacity(0.85))
    }

    private func creativeRow(_ icon: String, _ text: String, accent: Color, w: CGFloat) -> some View {
        HStack(spacing: w * 0.02) {
            Image(systemName: icon)
                .font(.system(size: w * 0.027))
                .foregroundStyle(accent)
                .frame(width: w * 0.04)
            Text(text)
                .font(.system(size: w * 0.028))
                .foregroundStyle(Color(.secondaryLabel))
                .lineLimit(1)
        }
    }
}

#Preview {
    var c = BusinessCard.sample
    let _ = { c.template = .creative; c.accentColorHex = "#FF6B6B" }()
    return CreativeCardView(card: c)
        .aspectRatio(1.75, contentMode: .fit)
        .padding()
}
