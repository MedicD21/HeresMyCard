import SwiftUI

// MARK: - Classic Template
// Clean white card, black typography, thin accent line. Timeless.

struct ClassicCardView: View {
    let card: BusinessCard
    var isPreview: Bool = false

    private var accent: Color { card.accentColor }
    private var scale: CGFloat { isPreview ? 0.47 : 1 }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let pad: CGFloat = w * 0.07

            ZStack {
                // Background
                Color.white

                // Accent top line
                Rectangle()
                    .fill(accent)
                    .frame(height: h * 0.045)
                    .frame(maxHeight: .infinity, alignment: .top)

                // Content
                HStack(alignment: .top, spacing: 0) {
                    VStack(alignment: .leading, spacing: h * 0.025) {
                        // Name
                        Text(card.name.isEmpty ? "Your Name" : card.name)
                            .font(.system(size: w * 0.068, weight: .bold, design: .default))
                            .foregroundStyle(.black)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)

                        // Title & Company
                        VStack(alignment: .leading, spacing: h * 0.01) {
                            if !card.title.isEmpty {
                                Text(card.title)
                                    .font(.system(size: w * 0.038, weight: .medium))
                                    .foregroundStyle(accent)
                                    .lineLimit(1)
                            }
                            if !card.company.isEmpty {
                                Text(card.company)
                                    .font(.system(size: w * 0.035, weight: .regular))
                                    .foregroundStyle(Color(.systemGray))
                                    .lineLimit(1)
                            }
                        }

                        Spacer(minLength: 0)

                        // Contact row
                        VStack(alignment: .leading, spacing: h * 0.045) {
                            if !card.email.isEmpty {
                                classicContactRow(icon: "envelope", text: card.email, w: w)
                            }
                            if !card.phone.isEmpty {
                                classicContactRow(icon: "phone", text: card.phone, w: w)
                            }
                            if !card.website.isEmpty {
                                classicContactRow(icon: "globe", text: card.website, w: w)
                            }
                        }
                    }
                    .padding(.leading, pad)
                    .padding(.vertical, pad * 1.3)

                    Spacer()

                    // Logo
                    if card.hasLogo {
                        CardLogoView(card: card, maxSize: w * 0.14)
                            .padding(.trailing, pad)
                            .padding(.top, pad * 1.6)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: CardGeometry.cornerRadius, style: .continuous))
            .shadow(color: .black.opacity(0.1), radius: 12, x: 0, y: 4)
        }
    }

    private func classicContactRow(icon: String, text: String, w: CGFloat) -> some View {
        HStack(spacing: w * 0.02) {
            Image(systemName: icon)
                .font(.system(size: w * 0.028))
                .foregroundStyle(Color(.systemGray2))
            Text(text)
                .font(.system(size: w * 0.03, weight: .regular))
                .foregroundStyle(Color(.systemGray))
                .lineLimit(1)
        }
    }
}

#Preview {
    ClassicCardView(card: .sample)
        .aspectRatio(1.75, contentMode: .fit)
        .padding()
}
