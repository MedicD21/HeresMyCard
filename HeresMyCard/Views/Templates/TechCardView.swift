import SwiftUI

// MARK: - Tech Template
// Pure black with neon-green/cyan accent. Monospaced. Minimal noise texture.

struct TechCardView: View {
    let card: BusinessCard
    var isPreview: Bool = false

    private var accent: Color { card.accentColor }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let pad: CGFloat = w * 0.065

            ZStack {
                // Background
                Color.black

                // Grid pattern (faint)
                Canvas { ctx, size in
                    let step: CGFloat = size.width * 0.065
                    var x: CGFloat = 0
                    while x <= size.width {
                        var path = Path()
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(to: CGPoint(x: x, y: size.height))
                        ctx.stroke(path, with: .color(.white.opacity(0.04)), lineWidth: 0.5)
                        x += step
                    }
                    var y: CGFloat = 0
                    while y <= size.height {
                        var path = Path()
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: size.width, y: y))
                        ctx.stroke(path, with: .color(.white.opacity(0.04)), lineWidth: 0.5)
                        y += step
                    }
                }

                // Accent glow bottom left
                Circle()
                    .fill(accent.opacity(0.12))
                    .frame(width: h * 1.4)
                    .blur(radius: h * 0.4)
                    .offset(x: -w * 0.3, y: h * 0.5)

                // Content
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .top) {
                        // Tag line
                        Text("// \(card.company.isEmpty ? "your.company" : card.company.lowercased())")
                            .font(.system(size: w * 0.03, design: .monospaced))
                            .foregroundStyle(accent.opacity(0.6))

                        Spacer()

                        // Logo
                        if card.hasLogo {
                            CardLogoView(card: card, maxSize: w * 0.1)
                        }
                    }

                    Spacer()

                    // Name
                    Text(card.name.isEmpty ? "your.name" : card.name)
                        .font(.system(size: w * 0.072, weight: .bold, design: .monospaced))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.4)

                    // Title
                    if !card.title.isEmpty {
                        HStack(spacing: w * 0.018) {
                            Text(">")
                                .font(.system(size: w * 0.034, design: .monospaced))
                                .foregroundStyle(accent)
                            Text(card.title)
                                .font(.system(size: w * 0.034, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.6))
                                .lineLimit(1)
                        }
                        .padding(.top, h * 0.02)
                    }

                    Spacer()

                    // Bottom contact row
                    HStack(spacing: w * 0.05) {
                        if !card.email.isEmpty   { techTag(card.email,   accent: accent, w: w) }
                        if !card.phone.isEmpty   { techTag(card.phone,   accent: accent, w: w) }
                        if !card.website.isEmpty { techTag(card.website, accent: accent, w: w) }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(pad)
            }
            .clipShape(RoundedRectangle(cornerRadius: CardGeometry.cornerRadius, style: .continuous))
            .shadow(color: accent.opacity(0.3), radius: 20, x: 0, y: 4)
        }
    }

    private func techTag(_ text: String, accent: Color, w: CGFloat) -> some View {
        Text(text)
            .font(.system(size: w * 0.026, design: .monospaced))
            .foregroundStyle(accent)
            .padding(.horizontal, w * 0.025)
            .padding(.vertical, w * 0.01)
            .background(accent.opacity(0.1))
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(accent.opacity(0.3), lineWidth: 0.5)
            )
            .clipShape(RoundedRectangle(cornerRadius: 4))
            .lineLimit(1)
    }
}

#Preview {
    var c = BusinessCard.sample
    let _ = { c.template = .tech; c.accentColorHex = "#00FF9F" }()
    return TechCardView(card: c)
        .aspectRatio(1.75, contentMode: .fit)
        .padding()
        .background(Color.black)
}
