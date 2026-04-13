import SwiftUI

// MARK: - CardRenderView
// Routes a BusinessCard to the correct template renderer.

struct CardRenderView: View {
    let card: BusinessCard
    var isPreview: Bool = false   // smaller thumbnail mode

    var body: some View {
        Group {
            switch card.template {
            case .classic:   ClassicCardView(card: card, isPreview: isPreview)
            case .executive: ExecutiveCardView(card: card, isPreview: isPreview)
            case .creative:  CreativeCardView(card: card, isPreview: isPreview)
            case .tech:      TechCardView(card: card, isPreview: isPreview)
            case .elegant:   ElegantCardView(card: card, isPreview: isPreview)
            case .modern:    ModernCardView(card: card, isPreview: isPreview)
            }
        }
        .aspectRatio(1.75, contentMode: .fit)
    }
}

// MARK: - Shared Card Geometry

struct CardGeometry {
    static let aspectRatio: CGFloat = 1.75
    static let cornerRadius: CGFloat = 16
    static let thumbnailWidth: CGFloat = 160
    static let fullWidth: CGFloat = 340
}

// MARK: - Shared Logo View

struct CardLogoView: View {
    let card: BusinessCard
    var maxSize: CGFloat = 52

    var body: some View {
        if let data = card.logoData, let ui = UIImage(data: data) {
            Image(uiImage: ui)
                .resizable()
                .scaledToFit()
                .frame(width: maxSize * card.logoScale,
                       height: maxSize * card.logoScale)
                .offset(x: card.logoOffsetX, y: card.logoOffsetY)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }
}

// MARK: - Preview

#Preview {
    ScrollView {
        VStack(spacing: 20) {
            ForEach(CardTemplate.allCases) { template in
                var card = BusinessCard.sample
                let _ = { card.template = template }()
                CardRenderView(card: card)
                    .padding(.horizontal, 24)
            }
        }
        .padding(.vertical, 24)
    }
    .background(Color(.systemGroupedBackground))
}
