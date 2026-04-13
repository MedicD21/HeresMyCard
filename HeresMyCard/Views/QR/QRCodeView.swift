import SwiftUI

// MARK: - QRCodeView

struct QRCodeView: View {
    let card: BusinessCard
    @State private var customization = QRCustomization()
    @State private var qrImage: UIImage?
    @State private var showCustomizer = false
    @State private var showShareSheet = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppTheme.Spacing.xl) {
                    // QR display
                    qrDisplay
                        .padding(.top, AppTheme.Spacing.lg)

                    // Action row
                    actionRow

                    // Customize button
                    Button {
                        showCustomizer = true
                    } label: {
                        Label("Customize QR Code", systemImage: "paintbrush")
                            .secondaryButton()
                    }

                    // Card info
                    cardInfoSummary
                }
                .padding(.horizontal, AppTheme.Spacing.md)
                .padding(.bottom, AppTheme.Spacing.xxl)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("QR Code")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { regenerate() }
            .onChange(of: customization) { _, _ in regenerate() }
            .sheet(isPresented: $showCustomizer) {
                QRCustomizationPanel(customization: $customization)
            }
            .sheet(isPresented: $showShareSheet) {
                if let img = qrImage {
                    ShareSheet(items: [img, card.vCardString])
                }
            }
        }
    }

    // MARK: - QR Display

    private var qrDisplay: some View {
        ZStack {
            RoundedRectangle(cornerRadius: AppTheme.Radius.xl, style: .continuous)
                .fill(Color(hex: customization.backgroundColorHex) ?? .white)
                .shadow(color: .black.opacity(0.1), radius: 20, x: 0, y: 6)

            VStack(spacing: AppTheme.Spacing.md) {
                if let img = qrImage {
                    Image(uiImage: img)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 220, height: 220)
                        .padding(AppTheme.Spacing.sm)
                } else {
                    ProgressView()
                        .frame(width: 220, height: 220)
                }

                Text(card.name.isEmpty ? "Your Card" : card.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color(hex: customization.foregroundColorHex) ?? .primary)
                    .padding(.bottom, AppTheme.Spacing.md)
            }
            .padding(AppTheme.Spacing.lg)
        }
        .frame(maxWidth: 300)
        .frame(maxWidth: .infinity)
    }

    // MARK: - Actions

    private var actionRow: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Button {
                showShareSheet = true
            } label: {
                Label("Share", systemImage: "square.and.arrow.up")
                    .primaryButton()
            }

            Button {
                saveToPhotos()
            } label: {
                Label("Save", systemImage: "photo.badge.arrow.down")
                    .secondaryButton()
            }
        }
    }

    // MARK: - Card Summary

    private var cardInfoSummary: some View {
        VStack(spacing: 0) {
            if !card.email.isEmpty {
                InfoRow(icon: "envelope", label: "Email", value: card.email)
                Divider().padding(.leading, 48)
            }
            if !card.phone.isEmpty {
                InfoRow(icon: "phone", label: "Phone", value: card.phone)
                Divider().padding(.leading, 48)
            }
            if !card.website.isEmpty {
                InfoRow(icon: "globe", label: "Website", value: card.website)
            }
        }
        .padding(AppTheme.Spacing.md)
        .cardSurface()
    }

    // MARK: - Actions

    private func regenerate() {
        let logo = card.logoData.flatMap { UIImage(data: $0) }
        qrImage = QRCodeService.shared.generateQR(
            from: card.vCardString,
            customization: customization,
            logo: customization.includesLogo ? logo : nil
        )
    }

    private func saveToPhotos() {
        guard let img = qrImage else { return }
        UIImageWriteToSavedPhotosAlbum(img, nil, nil, nil)
    }
}

// MARK: - ShareSheet (UIViewControllerRepresentable)

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uvc: UIActivityViewController, context: Context) {}
}

#Preview {
    QRCodeView(card: .sample)
}
