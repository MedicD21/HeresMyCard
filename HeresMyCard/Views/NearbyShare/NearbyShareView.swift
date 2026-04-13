import SwiftUI
import MultipeerConnectivity

// MARK: - NearbyShareView

struct NearbyShareView: View {
    let card: BusinessCard
    @Environment(CardStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var nearby = NearbyShareService.shared
    @State private var mode: Mode = .send
    @State private var showReceivedPreview = false
    @State private var pendingCard: BusinessCard?

    enum Mode: String, CaseIterable { case send = "Share Mine", receive = "Receive" }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppTheme.Spacing.xl) {
                    // Card preview
                    CardRenderView(card: card)
                        .padding(.horizontal, 28)
                        .shadow(color: card.accentColor.opacity(0.2), radius: 20, x: 0, y: 8)
                        .padding(.top, AppTheme.Spacing.lg)

                    // Mode picker
                    Picker("Mode", selection: $mode) {
                        ForEach(Mode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: mode) { _, _ in nearby.stopAll() }

                    if mode == .send { sendPanel } else { receivePanel }

                    statusBanner
                }
                .padding(.horizontal, AppTheme.Spacing.md)
                .padding(.bottom, AppTheme.Spacing.xxl)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Nearby Share")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { nearby.stopAll(); dismiss() }
                }
            }
            .onChange(of: nearby.status) { _, new in
                if case .receivedCard(let c) = new {
                    pendingCard = c
                    showReceivedPreview = true
                }
            }
            .sheet(isPresented: $showReceivedPreview) {
                if let c = pendingCard {
                    ImportPreviewSheet(card: c) { finalized in
                        store.addReceived(finalized, source: .nearby)
                        nearby.stopAll()
                        dismiss()
                    }
                }
            }
        }
    }

    // MARK: - Send Panel

    private var sendPanel: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            // Antenna animation
            antennaAnimation(color: card.accentColor)

            if nearby.connectedPeers.isEmpty {
                VStack(spacing: AppTheme.Spacing.xs) {
                    Text(nearby.isAdvertising ? "Waiting for someone nearby…" : "Broadcast your card")
                        .font(.headline)
                    Text("People nearby using HeresMyCard can find you and tap to receive your card.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }

                Button {
                    if nearby.isAdvertising { nearby.stopAll() }
                    else { nearby.startAdvertising(card: card) }
                } label: {
                    Label(nearby.isAdvertising ? "Stop Broadcasting" : "Start Broadcasting",
                          systemImage: nearby.isAdvertising ? "stop.circle" : "antenna.radiowaves.left.and.right")
                        .primaryButton(color: nearby.isAdvertising ? .red : card.accentColor)
                }

            } else {
                // Connected peers — send card
                VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                    Text("\(nearby.connectedPeers.count) device\(nearby.connectedPeers.count == 1 ? "" : "s") connected")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)

                    ForEach(nearby.connectedPeers, id: \.displayName) { peer in
                        peerRow(peer, connected: true) { nearby.send(card: card, to: [peer]) }
                    }
                }

                Button { nearby.send(card: card) } label: {
                    Label("Send to All", systemImage: "paperplane.fill")
                        .primaryButton(color: card.accentColor)
                }
            }
        }
    }

    // MARK: - Receive Panel

    private var receivePanel: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            antennaAnimation(color: .orange)

            VStack(spacing: AppTheme.Spacing.xs) {
                Text(nearby.isBrowsing ? "Looking for people nearby…" : "Find cards around you")
                    .font(.headline)
                Text("Discover anyone nearby sharing their HeresMyCard.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            Button {
                if nearby.isBrowsing { nearby.stopAll() }
                else { nearby.startBrowsing() }
            } label: {
                Label(nearby.isBrowsing ? "Stop Searching" : "Search Nearby",
                      systemImage: nearby.isBrowsing ? "stop.circle" : "magnifyingglass")
                    .primaryButton(color: nearby.isBrowsing ? .red : .orange)
            }

            if !nearby.discoveredPeers.isEmpty {
                VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                    Text("Found \(nearby.discoveredPeers.count) person\(nearby.discoveredPeers.count == 1 ? "" : "s")")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)

                    ForEach(nearby.discoveredPeers, id: \.displayName) { peer in
                        peerRow(peer, connected: false) { nearby.connect(to: peer) }
                    }
                }
            }
        }
    }

    // MARK: - Peer Row

    private func peerRow(_ peer: MCPeerID, connected: Bool, action: @escaping () -> Void) -> some View {
        HStack {
            ZStack {
                Circle()
                    .fill(connected ? Color.green.opacity(0.12) : Color.orange.opacity(0.12))
                    .frame(width: 40, height: 40)
                Image(systemName: connected ? "person.fill.checkmark" : "person.fill")
                    .foregroundStyle(connected ? .green : .orange)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(peer.displayName)
                    .font(.system(size: 15, weight: .semibold))
                Text(connected ? "Connected" : "Tap to connect")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if !connected {
                Button("Connect", action: action)
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)
                    .controlSize(.small)
            }
        }
        .padding(AppTheme.Spacing.md)
        .cardSurface()
    }

    // MARK: - Status Banner

    @ViewBuilder
    private var statusBanner: some View {
        switch nearby.status {
        case .success(let msg):
            statusRow(msg, icon: "checkmark.circle.fill", color: .green)
        case .failure(let msg):
            statusRow(msg, icon: "exclamationmark.triangle.fill", color: .orange)
        case .sending:
            statusRow("Sending card…", icon: "paperplane", color: .accentColor)
        default: EmptyView()
        }
    }

    private func statusRow(_ msg: String, icon: String, color: Color) -> some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: icon).foregroundStyle(color)
            Text(msg).font(.subheadline)
        }
        .padding(AppTheme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    // MARK: - Animation

    private func antennaAnimation(color: Color) -> some View {
        ZStack {
            ForEach(0..<3) { i in
                Circle()
                    .stroke(color.opacity(0.12 + Double(i) * 0.04), lineWidth: 1.5)
                    .frame(width: CGFloat(80 + i * 40), height: CGFloat(80 + i * 40))
                    .scaleEffect(nearby.isAdvertising || nearby.isBrowsing ? 1.2 : 1)
                    .animation(
                        nearby.isAdvertising || nearby.isBrowsing
                            ? .easeInOut(duration: 1.4).repeatForever().delay(Double(i) * 0.35)
                            : .default,
                        value: nearby.isAdvertising || nearby.isBrowsing
                    )
            }
            ZStack {
                Circle().fill(color.opacity(0.12)).frame(width: 80, height: 80)
                Image(systemName: "antenna.radiowaves.left.and.right")
                    .font(.system(size: 30)).foregroundStyle(color)
                    .symbolEffect(.pulse, isActive: nearby.isAdvertising || nearby.isBrowsing)
            }
        }
        .frame(height: 140)
    }
}

#Preview {
    NearbyShareView(card: .sample).environment(CardStore())
}
