import SwiftUI

// MARK: - TemplatePickerView

struct TemplatePickerView: View {
    @Binding var selectedTemplate: CardTemplate
    @Binding var accentColorHex: String
    @Environment(\.dismiss) private var dismiss

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 20) {
                    ForEach(CardTemplate.allCases) { template in
                        templateCell(template)
                    }
                }
                .padding(20)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Choose Template")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private func templateCell(_ template: CardTemplate) -> some View {
        let isSelected = selectedTemplate == template

        return Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedTemplate = template
                if accentColorHex == CardTemplate.allCases.first { accentColorHex = template.defaultAccentHex }
                accentColorHex = template.defaultAccentHex
            }
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                // Preview card
                ZStack {
                    previewCard(for: template)
                        .aspectRatio(1.75, contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    if isSelected {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(Color.accentColor, lineWidth: 2.5)

                        VStack {
                            HStack {
                                Spacer()
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundStyle(.white, Color.accentColor)
                                    .background(Circle().fill(.white).padding(2))
                                    .padding(6)
                            }
                            Spacer()
                        }
                    }
                }

                // Label
                VStack(alignment: .leading, spacing: 2) {
                    Text(template.displayName)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color(.label))
                    Text(template.description)
                        .font(.system(size: 12))
                        .foregroundStyle(Color(.secondaryLabel))
                }
                .padding(.horizontal, 2)
            }
        }
        .buttonStyle(.plain)
        .scaleEffect(isSelected ? 1.02 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }

    @ViewBuilder
    private func previewCard(for template: CardTemplate) -> some View {
        var sample = BusinessCard.sample
        let _ = {
            sample.template = template
            sample.accentColorHex = template.defaultAccentHex
        }()

        CardRenderView(card: sample, isPreview: true)
            .allowsHitTesting(false)
    }
}

extension CardTemplate: Comparable {
    static func < (lhs: CardTemplate, rhs: CardTemplate) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

#Preview {
    TemplatePickerView(
        selectedTemplate: .constant(.classic),
        accentColorHex: .constant("#007AFF")
    )
}
