import SwiftUI

// MARK: - SocialLinksSection

struct SocialLinksSection: View {
    @Binding var card: BusinessCard

    var body: some View {
        VStack(spacing: 0) {
            formSection("Social Profiles") {
                socialRow(icon: "person.circle.fill", color: Color(hex: "#0077B5")!,
                          label: "LinkedIn", hint: "username or URL",
                          value: $card.linkedIn)
                Divider().padding(.leading, 48)
                socialRow(icon: "xmark.circle.fill", color: .primary,
                          label: "X / Twitter", hint: "@handle",
                          value: $card.twitter)
                Divider().padding(.leading, 48)
                socialRow(icon: "camera.circle.fill", color: Color(hex: "#E1306C")!,
                          label: "Instagram", hint: "@username",
                          value: $card.instagram)
                Divider().padding(.leading, 48)
                socialRow(icon: "chevron.left.forwardslash.chevron.right", color: Color(hex: "#333333")!,
                          label: "GitHub", hint: "username",
                          value: $card.github)
            }

            // Tips
            VStack(alignment: .leading, spacing: 6) {
                Label("Social links appear on your card's back and in NFC/QR shares.", systemImage: "info.circle")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 4)
            .padding(.bottom, AppTheme.Spacing.lg)
        }
        .padding(.horizontal, AppTheme.Spacing.md)
    }

    private func formSection<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .tracking(0.5)
                .padding(.leading, 4)

            VStack(spacing: 0) {
                content()
            }
            .cardSurface()
        }
        .padding(.bottom, AppTheme.Spacing.lg)
    }

    private func socialRow(
        icon: String,
        color: Color,
        label: String,
        hint: String,
        value: Binding<String>
    ) -> some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(color)
                .frame(width: 28)
                .padding(.leading, AppTheme.Spacing.md)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField(hint, text: value)
                    .font(.system(size: 15))
                    .autocapitalization(.none)
                    .autocorrectionDisabled()
            }
            .padding(.vertical, 10)
            .padding(.trailing, AppTheme.Spacing.md)
        }
    }
}

#Preview {
    ScrollView {
        SocialLinksSection(card: .constant(BusinessCard.sample))
            .padding(.top, 16)
    }
    .background(Color(.systemGroupedBackground))
}
