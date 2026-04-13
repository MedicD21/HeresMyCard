import SwiftUI

// MARK: - CustomFieldsSection

struct CustomFieldsSection: View {
    @Bindable var viewModel: CardEditorViewModel
    @State private var showPresets = false
    @State private var newFieldLabel = ""
    @State private var newFieldType: CustomField.FieldType = .text

    var body: some View {
        VStack(spacing: 0) {
            // Existing fields
            if !viewModel.card.customFields.isEmpty {
                VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                    SectionHeader(title: "Custom Fields") {
                        showPresets = true
                    }
                    .padding(.leading, 4)

                    VStack(spacing: 0) {
                        ForEach($viewModel.card.customFields) { $field in
                            customFieldRow(field: $field)
                            if field.id != viewModel.card.customFields.last?.id {
                                Divider().padding(.leading, 48)
                            }
                        }
                        .onDelete { offsets in
                            viewModel.card.customFields.remove(atOffsets: offsets)
                        }
                        .onMove { source, dest in
                            viewModel.card.customFields.move(fromOffsets: source, toOffset: dest)
                        }
                    }
                    .cardSurface()
                }
                .padding(.bottom, AppTheme.Spacing.lg)
            }

            // Add new field
            addFieldPanel

            // Presets
            presetsPanel
        }
        .padding(.horizontal, AppTheme.Spacing.md)
        .sheet(isPresented: $showPresets) {
            FieldPresetsSheet { preset in
                viewModel.addCustomField(preset)
            }
        }
    }

    // MARK: - Field Row

    private func customFieldRow(field: Binding<CustomField>) -> some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: field.wrappedValue.icon)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Color.accentColor)
                .frame(width: 28)
                .padding(.leading, AppTheme.Spacing.md)

            VStack(alignment: .leading, spacing: 2) {
                TextField("Label", text: field.label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField("Value", text: field.value)
                    .font(.system(size: 15))
                    .keyboardType(field.wrappedValue.fieldType.keyboardType)
            }
            .padding(.vertical, 10)

            Spacer()

            // Type selector
            Menu {
                ForEach(CustomField.FieldType.allCases) { type in
                    Button {
                        field.wrappedValue.fieldType = type
                        field.wrappedValue.icon = type.sfSymbol
                    } label: {
                        Label(type.displayName, systemImage: type.sfSymbol)
                    }
                }
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
                    .padding(.trailing, AppTheme.Spacing.md)
            }
        }
    }

    // MARK: - Add Field Panel

    private var addFieldPanel: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            SectionHeader(title: "New Field")
                .padding(.leading, 4)

            VStack(spacing: AppTheme.Spacing.sm) {
                HStack(spacing: AppTheme.Spacing.sm) {
                    Image(systemName: newFieldType.sfSymbol)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(Color.accentColor)
                        .frame(width: 28)

                    TextField("Field label (e.g. Fax, Skype)", text: $newFieldLabel)
                        .font(.system(size: 15))

                    Spacer()

                    // Type picker
                    Picker("Type", selection: $newFieldType) {
                        ForEach(CustomField.FieldType.allCases) { t in
                            Text(t.displayName).tag(t)
                        }
                    }
                    .labelsHidden()
                    .pickerStyle(.menu)
                    .font(.system(size: 13))
                }
                .padding(AppTheme.Spacing.md)
                .background(Color(.tertiarySystemFill))
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))

                HStack(spacing: AppTheme.Spacing.sm) {
                    Button {
                        showPresets = true
                    } label: {
                        Label("From Presets", systemImage: "list.bullet.below.rectangle")
                            .secondaryButton()
                    }

                    Button {
                        addCustomField()
                    } label: {
                        Label("Add Field", systemImage: "plus")
                            .primaryButton()
                    }
                    .disabled(newFieldLabel.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .padding(.bottom, AppTheme.Spacing.sm)
        }
        .padding(.bottom, AppTheme.Spacing.lg)
    }

    // MARK: - Preset Quick-add

    private var presetsPanel: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            Text("Quick Add")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .tracking(0.5)
                .padding(.leading, 4)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppTheme.Spacing.xs) {
                    ForEach(CustomField.presets) { preset in
                        quickAddChip(preset)
                    }
                }
            }
        }
        .padding(.bottom, AppTheme.Spacing.lg)
    }

    private func quickAddChip(_ preset: CustomField) -> some View {
        Button {
            viewModel.addCustomField(preset)
        } label: {
            HStack(spacing: 6) {
                Image(systemName: preset.icon)
                    .font(.system(size: 12, weight: .medium))
                Text(preset.label)
                    .font(.system(size: 13, weight: .medium))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.accentColor.opacity(0.1))
            .foregroundStyle(Color.accentColor)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(Color.accentColor.opacity(0.2), lineWidth: 0.5))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Add

    private func addCustomField() {
        let label = newFieldLabel.trimmingCharacters(in: .whitespaces)
        guard !label.isEmpty else { return }
        let field = CustomField(label: label, icon: newFieldType.sfSymbol, fieldType: newFieldType)
        viewModel.addCustomField(field)
        newFieldLabel = ""
        newFieldType = .text
    }
}

// MARK: - FieldPresetsSheet

struct FieldPresetsSheet: View {
    let onSelect: (CustomField) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(CustomField.presets) { preset in
                Button {
                    onSelect(preset)
                    dismiss()
                } label: {
                    HStack {
                        Image(systemName: preset.icon)
                            .foregroundStyle(Color.accentColor)
                            .frame(width: 28)
                        VStack(alignment: .leading) {
                            Text(preset.label)
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(.primary)
                            Text(preset.fieldType.displayName)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "plus.circle")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Field Presets")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    let vm = CardEditorViewModel(card: BusinessCard.sample)
    return ScrollView {
        CustomFieldsSection(viewModel: vm)
            .padding(.top, 16)
    }
    .background(Color(.systemGroupedBackground))
}
