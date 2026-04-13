import SwiftUI

// MARK: - BasicInfoSection

struct BasicInfoSection: View {
    @Binding var card: BusinessCard

    var body: some View {
        VStack(spacing: 0) {
            formSection("Identity") {
                fieldRow(icon: "person.fill",     label: "Full Name",    value: $card.name,    placeholder: "Jane Smith")
                Divider().padding(.leading, 48)
                fieldRow(icon: "briefcase.fill",  label: "Job Title",    value: $card.title,   placeholder: "Product Designer")
                Divider().padding(.leading, 48)
                fieldRow(icon: "building.2.fill", label: "Company",      value: $card.company, placeholder: "Acme Corp")
            }

            formSection("Contact") {
                fieldRow(icon: "envelope.fill",   label: "Email",        value: $card.email,   placeholder: "jane@acme.com",   keyboard: .emailAddress)
                Divider().padding(.leading, 48)
                fieldRow(icon: "phone.fill",       label: "Phone",       value: $card.phone,   placeholder: "+1 555 123 4567",  keyboard: .phonePad)
                Divider().padding(.leading, 48)
                fieldRow(icon: "globe",            label: "Website",     value: $card.website, placeholder: "acme.com",         keyboard: .URL)
                Divider().padding(.leading, 48)
                fieldRow(icon: "mappin.and.ellipse",label: "Address",    value: $card.address, placeholder: "123 Main St, City")
            }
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

    private func fieldRow(
        icon: String,
        label: String,
        value: Binding<String>,
        placeholder: String,
        keyboard: UIKeyboardType = .default
    ) -> some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Color.accentColor)
                .frame(width: 28)
                .padding(.leading, AppTheme.Spacing.md)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField(placeholder, text: value)
                    .font(.system(size: 15))
                    .keyboardType(keyboard)
                    .autocapitalization(keyboard == .emailAddress || keyboard == .URL ? .none : .words)
                    .autocorrectionDisabled(keyboard != .default)
            }
            .padding(.vertical, 10)
            .padding(.trailing, AppTheme.Spacing.md)
        }
    }
}

#Preview {
    ScrollView {
        BasicInfoSection(card: .constant(BusinessCard.sample))
            .padding(.top, 16)
    }
    .background(Color(.systemGroupedBackground))
}
