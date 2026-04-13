import SwiftUI

// MARK: - AppTheme
// Central design token registry for the entire app.

enum AppTheme {

    // MARK: - Spacing
    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs:  CGFloat = 8
        static let sm:  CGFloat = 12
        static let md:  CGFloat = 16
        static let lg:  CGFloat = 24
        static let xl:  CGFloat = 32
        static let xxl: CGFloat = 48
    }

    // MARK: - Corner Radius
    enum Radius {
        static let sm:   CGFloat = 8
        static let md:   CGFloat = 12
        static let lg:   CGFloat = 16
        static let xl:   CGFloat = 20
        static let card: CGFloat = 16
        static let pill: CGFloat = 999
    }

    // MARK: - Shadows
    static func cardShadow(opacity: Double = 0.08) -> some View {
        RoundedRectangle(cornerRadius: Radius.card)
            .fill(Color.clear)
            .shadow(color: .black.opacity(opacity), radius: 12, x: 0, y: 4)
    }

    // MARK: - Typography Sizes
    enum FontSize {
        static let caption:    CGFloat = 12
        static let footnote:   CGFloat = 13
        static let subhead:    CGFloat = 15
        static let body:       CGFloat = 17
        static let title3:     CGFloat = 20
        static let title2:     CGFloat = 22
        static let title:      CGFloat = 28
        static let largeTitle: CGFloat = 34
    }
}

// MARK: - View Modifiers

struct CardSurface: ViewModifier {
    @Environment(\.colorScheme) private var scheme

    func body(content: Content) -> some View {
        content
            .background(scheme == .dark ? Color(.secondarySystemBackground) : .white)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
            .shadow(color: .black.opacity(scheme == .dark ? 0.3 : 0.06),
                    radius: 12, x: 0, y: 3)
    }
}

struct GlassBackground: ViewModifier {
    var cornerRadius: CGFloat = AppTheme.Radius.lg

    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}

struct PrimaryButton: ViewModifier {
    var color: Color = .accentColor

    func body(content: Content) -> some View {
        content
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(color)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
    }
}

struct SecondaryButton: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(Color.accentColor)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.accentColor.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
    }
}

extension View {
    func cardSurface() -> some View { modifier(CardSurface()) }
    func glassBackground(cornerRadius: CGFloat = AppTheme.Radius.lg) -> some View {
        modifier(GlassBackground(cornerRadius: cornerRadius))
    }
    func primaryButton(color: Color = .accentColor) -> some View { modifier(PrimaryButton(color: color)) }
    func secondaryButton() -> some View { modifier(SecondaryButton()) }
}

// MARK: - Shared Label Row

struct InfoRow: View {
    let icon: String
    let label: String
    let value: String
    var iconColor: Color = .accentColor

    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(iconColor)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
            }
            Spacer()
        }
    }
}

// MARK: - Section Header

struct SectionHeader: View {
    let title: String
    var action: (() -> Void)? = nil
    var actionLabel: String = "Add"

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .tracking(0.5)
            Spacer()
            if let action {
                Button(action: action) {
                    Label(actionLabel, systemImage: "plus.circle.fill")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color.accentColor)
                }
            }
        }
    }
}
