import SwiftUI

// MARK: - LogoEditorView
// Allows resizing and repositioning of the logo on the card.

struct LogoEditorView: View {
    @Bindable var viewModel: CardEditorViewModel
    @Environment(\.dismiss) private var dismiss

    // Local state for interactive manipulation
    @State private var scale: Double
    @State private var offsetX: Double
    @State private var offsetY: Double

    @GestureState private var magnifyBy: Double = 1.0
    @GestureState private var dragOffset: CGSize = .zero

    init(viewModel: CardEditorViewModel) {
        self.viewModel = viewModel
        _scale   = State(initialValue: viewModel.card.logoScale)
        _offsetX = State(initialValue: viewModel.card.logoOffsetX)
        _offsetY = State(initialValue: viewModel.card.logoOffsetY)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Card preview with live logo manipulation
                ZStack {
                    Color(.secondarySystemBackground).ignoresSafeArea()

                    liveCardPreview
                        .padding(.horizontal, 28)
                        .shadow(color: .black.opacity(0.15), radius: 20, x: 0, y: 8)
                }
                .frame(height: 260)

                // Controls
                ScrollView {
                    VStack(spacing: AppTheme.Spacing.lg) {
                        scaleSlider
                        positionControls
                        resetButton
                    }
                    .padding(AppTheme.Spacing.md)
                    .padding(.top, AppTheme.Spacing.lg)
                }
                .background(Color(.systemGroupedBackground))
            }
            .navigationTitle("Adjust Logo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") {
                        viewModel.card.logoScale   = scale
                        viewModel.card.logoOffsetX = offsetX
                        viewModel.card.logoOffsetY = offsetY
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    // MARK: - Live Preview

    private var liveCardPreview: some View {
        // Show card with temporary overrides
        let preview: BusinessCard = {
            var c = viewModel.card
            c.logoScale   = scale * magnifyBy
            c.logoOffsetX = offsetX + dragOffset.width
            c.logoOffsetY = offsetY + dragOffset.height
            return c
        }()

        return CardRenderView(card: preview)
            .gesture(
                MagnificationGesture()
                    .updating($magnifyBy) { val, state, _ in state = val }
                    .onEnded { scale = max(0.3, min(3.0, scale * $0)) }
                    .simultaneously(with:
                        DragGesture()
                            .updating($dragOffset) { val, state, _ in state = val.translation }
                            .onEnded {
                                offsetX += $0.translation.width
                                offsetY += $0.translation.height
                            }
                    )
            )
    }

    // MARK: - Scale Slider

    private var scaleSlider: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            HStack {
                Text("Logo Size")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                    .tracking(0.5)
                Spacer()
                Text("\(Int(scale * 100))%")
                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                    .foregroundStyle(.secondary)
            }
            .padding(.leading, 4)

            HStack(spacing: AppTheme.Spacing.sm) {
                Image(systemName: "photo")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                Slider(value: $scale, in: 0.3...3.0, step: 0.05)
                    .tint(Color.accentColor)
                Image(systemName: "photo.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(.secondary)
            }
            .padding(AppTheme.Spacing.md)
            .cardSurface()
        }
    }

    // MARK: - Position Controls

    private var positionControls: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            Text("Position")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .tracking(0.5)
                .padding(.leading, 4)

            VStack(spacing: AppTheme.Spacing.sm) {
                positionSlider(label: "Horizontal", value: $offsetX, range: -80...80, icon: "arrow.left.and.right")
                Divider()
                positionSlider(label: "Vertical",   value: $offsetY, range: -40...40, icon: "arrow.up.and.down")
            }
            .padding(AppTheme.Spacing.md)
            .cardSurface()
        }
    }

    private func positionSlider(label: String, value: Binding<Double>, range: ClosedRange<Double>, icon: String) -> some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundStyle(.secondary)
                .frame(width: 24)
            Slider(value: value, in: range, step: 1)
                .tint(Color.accentColor)
            Text(String(format: "%+.0f", value.wrappedValue))
                .font(.system(size: 12, design: .monospaced))
                .foregroundStyle(.secondary)
                .frame(width: 36, alignment: .trailing)
        }
    }

    // MARK: - Reset

    private var resetButton: some View {
        Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                scale   = 1.0
                offsetX = 0
                offsetY = 0
            }
        } label: {
            Label("Reset to Default", systemImage: "arrow.uturn.backward")
                .secondaryButton()
        }
        .padding(.bottom, AppTheme.Spacing.xl)
    }
}

#Preview {
    LogoEditorView(viewModel: CardEditorViewModel(card: BusinessCard.sample))
        .environment(CardStore())
}
