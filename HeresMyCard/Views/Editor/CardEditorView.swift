import SwiftUI
import PhotosUI

// MARK: - CardEditorView

struct CardEditorView: View {
    @Bindable var viewModel: CardEditorViewModel
    @Environment(CardStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var showTemplatePicker = false
    @State private var showLogoEditor = false
    @State private var showPreview = false
    @State private var showFieldPresets = false
    @State private var activeSection: EditorSection = .basic

    enum EditorSection: String, CaseIterable {
        case basic    = "Basic"
        case social   = "Social"
        case fields   = "Custom"
        case design   = "Design"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Live preview card
                livePreview

                // Section picker
                sectionPicker

                // Content sections
                ScrollView {
                    VStack(spacing: 0) {
                        switch activeSection {
                        case .basic:   BasicInfoSection(card: $viewModel.card)
                        case .social:  SocialLinksSection(card: $viewModel.card)
                        case .fields:  CustomFieldsSection(viewModel: viewModel)
                        case .design:  DesignSection(
                                viewModel: viewModel,
                                showTemplatePicker: $showTemplatePicker,
                                showLogoEditor: $showLogoEditor
                            )
                        }
                    }
                    .padding(.top, AppTheme.Spacing.md)
                    .padding(.bottom, 100)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(viewModel.isNew ? "New Card" : "Edit Card")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
            .sheet(isPresented: $showTemplatePicker) {
                TemplatePickerView(
                    selectedTemplate: $viewModel.card.template,
                    accentColorHex: $viewModel.card.accentColorHex
                )
            }
            .sheet(isPresented: $showLogoEditor) {
                LogoEditorView(viewModel: viewModel)
            }
            .fullScreenCover(isPresented: $showPreview) {
                CardPreviewSheet(card: viewModel.card)
            }
            .onChange(of: viewModel.selectedPhotoItem) { _, _ in
                Task { await viewModel.loadSelectedPhoto() }
            }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }

    // MARK: - Live Preview

    private var livePreview: some View {
        ZStack {
            Color(.secondarySystemBackground)

            VStack(spacing: 10) {
                CardRenderView(card: viewModel.card)
                    .padding(.horizontal, 24)
                    .shadow(color: .black.opacity(0.12), radius: 20, x: 0, y: 8)
                    .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.card.template)
                    .animation(.easeInOut(duration: 0.2), value: viewModel.card.accentColorHex)

                Button {
                    showPreview = true
                } label: {
                    Label("Full Preview", systemImage: "eye")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.vertical, AppTheme.Spacing.md)
        }
        .frame(height: 220)
    }

    // MARK: - Section Picker

    private var sectionPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppTheme.Spacing.xs) {
                ForEach(EditorSection.allCases, id: \.self) { section in
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                            activeSection = section
                        }
                    } label: {
                        Text(section.rawValue)
                            .font(.system(size: 14, weight: activeSection == section ? .semibold : .regular))
                            .foregroundStyle(activeSection == section ? .white : Color(.secondaryLabel))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(
                                activeSection == section
                                    ? Color.accentColor
                                    : Color(.tertiarySystemFill)
                            )
                            .clipShape(Capsule())
                    }
                }
            }
            .padding(.horizontal, AppTheme.Spacing.md)
            .padding(.vertical, AppTheme.Spacing.sm)
        }
        .background(Color(.secondarySystemBackground))
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Cancel") { dismiss() }
        }
        ToolbarItem(placement: .confirmationAction) {
            Button(viewModel.isNew ? "Add" : "Save") {
                saveCard()
            }
            .fontWeight(.semibold)
            .disabled(!viewModel.card.name.isEmpty == false && viewModel.card.isEmpty)
        }
    }

    private func saveCard() {
        viewModel.card.updatedAt = Date()
        if viewModel.isNew {
            store.add(viewModel.card)
        } else {
            store.update(viewModel.card)
        }
        dismiss()
    }
}

// MARK: - CardPreviewSheet

struct CardPreviewSheet: View {
    let card: BusinessCard
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()
                VStack {
                    Spacer()
                    CardRenderView(card: card)
                        .padding(.horizontal, 28)
                        .shadow(color: .black.opacity(0.15), radius: 24, x: 0, y: 10)
                    Spacer()
                    cardInfo
                    Spacer()
                }
            }
            .navigationTitle("Preview")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var cardInfo: some View {
        VStack(spacing: AppTheme.Spacing.xs) {
            Text(card.template.displayName)
                .font(.headline)
            Text(card.template.description)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    CardEditorView(viewModel: CardEditorViewModel())
        .environment(CardStore())
}
