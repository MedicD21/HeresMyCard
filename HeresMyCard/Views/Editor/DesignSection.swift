import SwiftUI
import PhotosUI

// MARK: - DesignSection

struct DesignSection: View {
    @Bindable var viewModel: CardEditorViewModel
    @Binding var showTemplatePicker: Bool
    @Binding var showLogoEditor: Bool

    var body: some View {
        VStack(spacing: 0) {
            templateRow
            accentColorRow
            logoRow
        }
        .padding(.horizontal, AppTheme.Spacing.md)
    }

    // MARK: - Template

    private var templateRow: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            Text("Template")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .tracking(0.5)
                .padding(.leading, 4)

            Button {
                showTemplatePicker = true
            } label: {
                HStack {
                    Label(viewModel.card.template.displayName, systemImage: viewModel.card.template.sfSymbol)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(.primary)
                    Spacer()
                    Text(viewModel.card.template.description)
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.tertiary)
                }
                .padding(AppTheme.Spacing.md)
                .cardSurface()
            }
            .buttonStyle(.plain)
        }
        .padding(.bottom, AppTheme.Spacing.lg)
    }

    // MARK: - Accent Color

    private var accentColorRow: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            Text("Accent Color")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .tracking(0.5)
                .padding(.leading, 4)

            VStack(spacing: AppTheme.Spacing.sm) {
                // Color swatches
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 10) {
                    ForEach(CardEditorViewModel.accentSwatches, id: \.hex) { swatch in
                        colorSwatch(swatch)
                    }
                }
                .padding(AppTheme.Spacing.md)
                .cardSurface()

                // Custom color picker row
                HStack {
                    Text("Custom")
                        .font(.system(size: 15))
                    Spacer()
                    ColorPicker("", selection: Binding(
                        get: { Color(hex: viewModel.card.accentColorHex) ?? .blue },
                        set: { viewModel.card.accentColorHex = $0.hexString }
                    ), supportsOpacity: false)
                    .labelsHidden()
                    .frame(height: 36)
                }
                .padding(AppTheme.Spacing.md)
                .cardSurface()
            }
        }
        .padding(.bottom, AppTheme.Spacing.lg)
    }

    private func colorSwatch(_ swatch: (name: String, hex: String)) -> some View {
        let isSelected = viewModel.card.accentColorHex.lowercased() == swatch.hex.lowercased()
        let color = Color(hex: swatch.hex) ?? .gray

        return Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                viewModel.card.accentColorHex = swatch.hex
            }
        } label: {
            ZStack {
                Circle()
                    .fill(color)
                    .frame(width: 32, height: 32)
                    .overlay(
                        Circle()
                            .stroke(Color(.systemBackground), lineWidth: isSelected ? 2.5 : 0)
                    )
                    .overlay(
                        Circle()
                            .stroke(color.opacity(0.6), lineWidth: isSelected ? 3.5 : 0)
                    )
                    .shadow(color: color.opacity(isSelected ? 0.5 : 0.2), radius: isSelected ? 6 : 2)

                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                }
            }
        }
        .buttonStyle(.plain)
        .scaleEffect(isSelected ? 1.15 : 1.0)
        .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isSelected)
    }

    // MARK: - Logo

    private var logoRow: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            Text("Logo")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .tracking(0.5)
                .padding(.leading, 4)

            HStack(spacing: AppTheme.Spacing.md) {
                // Current logo preview
                ZStack {
                    RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                        .fill(Color(.tertiarySystemFill))
                        .frame(width: 72, height: 72)

                    if let data = viewModel.card.logoData, let ui = UIImage(data: data) {
                        Image(uiImage: ui)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 72, height: 72)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
                    } else {
                        VStack(spacing: 4) {
                            Image(systemName: "photo.badge.plus")
                                .font(.system(size: 22))
                                .foregroundStyle(.secondary)
                            Text("Logo")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                    // Photo picker
                    PhotosPicker(selection: $viewModel.selectedPhotoItem, matching: .images) {
                        Label(viewModel.card.hasLogo ? "Change Logo" : "Choose Logo",
                              systemImage: "photo.on.rectangle")
                            .font(.system(size: 15, weight: .medium))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(Color.accentColor)

                    if viewModel.card.hasLogo {
                        Button {
                            showLogoEditor = true
                        } label: {
                            Label("Resize & Reposition", systemImage: "crop")
                                .font(.system(size: 14))
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)

                        Button(role: .destructive) {
                            viewModel.removeLogo()
                        } label: {
                            Label("Remove Logo", systemImage: "trash")
                                .font(.system(size: 14))
                                .foregroundStyle(.red)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(AppTheme.Spacing.md)
            .cardSurface()

            if viewModel.isLoadingPhoto {
                ProgressView("Loading image…")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
            }
        }
        .padding(.bottom, AppTheme.Spacing.lg)
    }
}

#Preview {
    let vm = CardEditorViewModel(card: BusinessCard.sample)
    return ScrollView {
        DesignSection(
            viewModel: vm,
            showTemplatePicker: .constant(false),
            showLogoEditor: .constant(false)
        )
        .padding(.top, 16)
    }
    .background(Color(.systemGroupedBackground))
}
