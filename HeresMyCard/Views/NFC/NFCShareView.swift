import SwiftUI
import CoreNFC

// MARK: - NFCShareView

struct NFCShareView: View {
    let card: BusinessCard
    @State private var nfc = NFCService()
    @State private var mode: NFCMode = .write
    @Environment(\.dismiss) private var dismiss

    enum NFCMode { case write, read }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppTheme.Spacing.xl) {
                    // Card preview
                    CardRenderView(card: card)
                        .padding(.horizontal, 28)
                        .shadow(color: .black.opacity(0.12), radius: 20, x: 0, y: 8)
                        .padding(.top, AppTheme.Spacing.lg)

                    // Mode selector
                    modePicker

                    // NFC animation + action
                    nfcActionArea

                    // Status
                    statusArea

                    // Info footer
                    infoFooter
                }
                .padding(.horizontal, AppTheme.Spacing.md)
                .padding(.bottom, AppTheme.Spacing.xxl)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("NFC Share")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    // MARK: - Mode Picker

    private var modePicker: some View {
        HStack(spacing: 0) {
            modeTab("Write to Tag", icon: "wave.3.right", tab: .write)
            modeTab("Read from Tag", icon: "wave.3.left", tab: .read)
        }
        .background(Color(.tertiarySystemFill))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
    }

    private func modeTab(_ label: String, icon: String, tab: NFCMode) -> some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                mode = tab
                nfc.result = .idle
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .medium))
                Text(label)
                    .font(.system(size: 14, weight: .medium))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(mode == tab ? Color(.systemBackground) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
            .foregroundStyle(mode == tab ? .primary : .secondary)
        }
        .buttonStyle(.plain)
        .padding(4)
    }

    // MARK: - NFC Action

    private var nfcActionArea: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            // Animated NFC icon
            ZStack {
                ForEach(0..<3) { i in
                    Circle()
                        .stroke(Color.accentColor.opacity(0.15 - Double(i) * 0.04), lineWidth: 1.5)
                        .frame(width: CGFloat(80 + i * 36), height: CGFloat(80 + i * 36))
                        .scaleEffect(nfc.isScanning ? 1.3 + Double(i) * 0.1 : 1.0)
                        .opacity(nfc.isScanning ? 0.4 : 0.8)
                        .animation(
                            nfc.isScanning
                                ? .easeInOut(duration: 1.2).repeatForever().delay(Double(i) * 0.3)
                                : .default,
                            value: nfc.isScanning
                        )
                }

                ZStack {
                    Circle()
                        .fill(Color.accentColor.opacity(0.12))
                        .frame(width: 80, height: 80)
                    Image(systemName: nfc.isScanning ? "radiowaves.left.and.right" : "wave.3.forward.circle.fill")
                        .font(.system(size: 34, weight: .medium))
                        .foregroundStyle(Color.accentColor)
                        .symbolEffect(.pulse, isActive: nfc.isScanning)
                }
            }
            .frame(height: 140)

            // Action button
            Button {
                if nfc.isScanning {
                    nfc.cancel()
                } else if mode == .write {
                    nfc.writeCard(card)
                } else {
                    nfc.readCard { received in
                        // handled via result
                        _ = received
                    }
                }
            } label: {
                Label(
                    nfc.isScanning ? "Cancel" : (mode == .write ? "Write My Card" : "Scan a Card"),
                    systemImage: nfc.isScanning ? "xmark.circle" : (mode == .write ? "wave.3.right" : "wave.3.left")
                )
                .primaryButton(color: nfc.isScanning ? .red : .accentColor)
            }
        }
    }

    // MARK: - Status

    @ViewBuilder
    private var statusArea: some View {
        switch nfc.result {
        case .idle:
            EmptyView()

        case .success(let msg):
            HStack(spacing: AppTheme.Spacing.sm) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .font(.system(size: 20))
                Text(msg)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
            }
            .padding(AppTheme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.green.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
            .transition(.move(edge: .bottom).combined(with: .opacity))

        case .failure(let msg):
            HStack(spacing: AppTheme.Spacing.sm) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                    .font(.system(size: 20))
                Text(msg)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
            }
            .padding(AppTheme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.orange.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }

    // MARK: - Info Footer

    private var infoFooter: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            Label("How NFC works", systemImage: "info.circle")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)

            Text(mode == .write
                ? "Tap Write, then hold your iPhone near an NFC tag (NTAG213 or similar). Your full contact card will be written. Anyone tapping the tag with their phone will receive your vCard."
                : "Tap Scan, then hold your iPhone near a HeresMyCard NFC tag to import the contact."
            )
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(AppTheme.Spacing.md)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
    }
}

#Preview {
    NFCShareView(card: .sample)
}
