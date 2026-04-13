import SwiftUI
import PassKit

// MARK: - WalletView

struct WalletView: View {
    let card: BusinessCard
    @State private var showShareSheet = false
    @State private var passJSON: Data?

    private let service = WalletService.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppTheme.Spacing.xl) {
                    // Header visual
                    walletCardVisual
                        .padding(.top, AppTheme.Spacing.lg)

                    // Action buttons
                    actionButtons

                    // Steps
                    stepsSection

                    // Info footer
                    infoNote
                }
                .padding(.horizontal, AppTheme.Spacing.md)
                .padding(.bottom, AppTheme.Spacing.xxl)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Wallet Pass")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                passJSON = service.exportPassJSON(for: card)
            }
            .sheet(isPresented: $showShareSheet) {
                if let data = passJSON {
                    ShareSheet(items: [data])
                }
            }
        }
    }

    // MARK: - Wallet Card Visual

    private var walletCardVisual: some View {
        ZStack {
            // Wallet pass mock
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [card.accentColor, card.accentColor.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 180)
                .shadow(color: card.accentColor.opacity(0.4), radius: 20, x: 0, y: 8)

            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    // Logo area
                    HStack {
                        Image(systemName: "wallet.pass.fill")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(.white)
                        if !card.company.isEmpty {
                            Text(card.company)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(.white.opacity(0.9))
                        }
                        Spacer()
                    }

                    Spacer()

                    Text(card.name.isEmpty ? "Your Name" : card.name)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)
                    if !card.title.isEmpty {
                        Text(card.title)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.white.opacity(0.75))
                    }

                    HStack(spacing: 16) {
                        if !card.email.isEmpty {
                            Text(card.email)
                                .font(.system(size: 11))
                                .foregroundStyle(.white.opacity(0.65))
                        }
                        if !card.phone.isEmpty {
                            Text(card.phone)
                                .font(.system(size: 11))
                                .foregroundStyle(.white.opacity(0.65))
                        }
                    }
                }

                // Logo
                if let data = card.logoData, let ui = UIImage(data: data) {
                    Image(uiImage: ui)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 56, height: 56)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(.white.opacity(0.3), lineWidth: 1)
                        )
                }
            }
            .padding(20)
        }
    }

    // MARK: - Actions

    private var actionButtons: some View {
        VStack(spacing: AppTheme.Spacing.sm) {
            Button {
                showShareSheet = true
            } label: {
                Label("Export pass.json", systemImage: "square.and.arrow.up")
                    .primaryButton()
            }

            Button {
                copyVCard()
            } label: {
                Label("Copy vCard to Clipboard", systemImage: "doc.on.doc")
                    .secondaryButton()
            }
        }
    }

    // MARK: - Steps

    private var stepsSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            SectionHeader(title: "Adding to Wallet")
                .padding(.leading, 4)

            VStack(spacing: 0) {
                ForEach(service.walletSetupInstructions) { step in
                    walletStep(step)
                    if step.number < service.walletSetupInstructions.count {
                        Divider().padding(.leading, 52)
                    }
                }
            }
            .cardSurface()
        }
    }

    private func walletStep(_ step: WalletStep) -> some View {
        HStack(alignment: .top, spacing: AppTheme.Spacing.md) {
            ZStack {
                Circle()
                    .fill(Color.accentColor.opacity(0.12))
                    .frame(width: 32, height: 32)
                Text("\(step.number)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color.accentColor)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(step.title)
                    .font(.system(size: 15, weight: .semibold))
                Text(step.detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 12)

            Spacer()
        }
        .padding(.horizontal, AppTheme.Spacing.md)
    }

    // MARK: - Info Note

    private var infoNote: some View {
        HStack(alignment: .top, spacing: AppTheme.Spacing.sm) {
            Image(systemName: "lock.circle.fill")
                .font(.system(size: 18))
                .foregroundStyle(.secondary)
            Text("Apple Wallet passes require a signed certificate from the Apple Developer Program. Export pass.json and use a PassKit signing service to create a .pkpass file, then open it on your iPhone to add to Wallet.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(AppTheme.Spacing.md)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
    }

    // MARK: - Helpers

    private func copyVCard() {
        UIPasteboard.general.string = card.vCardString
    }
}

#Preview {
    WalletView(card: .sample)
}
