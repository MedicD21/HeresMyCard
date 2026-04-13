import SwiftUI

// MARK: - ContentView
// Root tab controller for the app.

struct ContentView: View {
    @Environment(CardStore.self) private var store
    @State private var selectedTab: Tab = .cards
    @State private var deepLinkCard: BusinessCard?
    @State private var showDeepLinkQR = false

    enum Tab: Hashable {
        case cards, inbox, shortcuts, settings
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem { Label("Cards", systemImage: "rectangle.stack.fill") }
                .tag(Tab.cards)

            ReceivedCardsView()
                .tabItem { Label("Inbox", systemImage: "tray.fill") }
                .tag(Tab.inbox)
                .badge(store.unreadReceivedCount > 0 ? store.unreadReceivedCount : 0)

            ShortcutsGuideView()
                .tabItem { Label("Shortcuts", systemImage: "bolt.fill") }
                .tag(Tab.shortcuts)

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(Tab.settings)
        }
        .tint(Color.accentColor)
        // Widget deep-link handling
        .onOpenURL { url in
            handleDeepLink(url)
        }
        .sheet(isPresented: $showDeepLinkQR) {
            if let card = deepLinkCard ?? store.cards.first {
                QRCodeView(card: card)
            }
        }
        .sheet(item: $deepLinkCard) { card in
            CardDetailView(card: card)
        }
    }

    // MARK: - Deep Link Handler
    // heresmycard://qr        → show primary card QR
    // heresmycard://card/<id> → show specific card detail

    private func handleDeepLink(_ url: URL) {
        guard url.scheme == "heresmycard" else { return }
        selectedTab = .cards

        switch url.host {
        case "qr":
            deepLinkCard = store.cards.first
            showDeepLinkQR = true

        case "card":
            if let idString = url.pathComponents.last,
               let uuid = UUID(uuidString: idString),
               let card = store.cards.first(where: { $0.id == uuid }) {
                deepLinkCard = card
            } else {
                deepLinkCard = store.cards.first
            }

        default:
            break
        }
    }
}

// MARK: - ShortcutsGuideView

struct ShortcutsGuideView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppTheme.Spacing.xl) {
                    // Hero
                    heroSection
                        .padding(.top, AppTheme.Spacing.lg)

                    // Action Button setup
                    actionButtonSection

                    // Available shortcuts
                    shortcutsSection
                }
                .padding(.horizontal, AppTheme.Spacing.md)
                .padding(.bottom, AppTheme.Spacing.xxl)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Shortcuts")
        }
    }

    private var heroSection: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            ZStack {
                Circle()
                    .fill(Color.accentColor.opacity(0.12))
                    .frame(width: 100, height: 100)
                Image(systemName: "bolt.fill")
                    .font(.system(size: 44, weight: .bold))
                    .foregroundStyle(Color.accentColor)
            }

            VStack(spacing: 6) {
                Text("One-Tap Sharing")
                    .font(.system(size: 24, weight: .bold))
                Text("Assign HeresMyCard shortcuts to your\nAction Button or Siri for instant sharing.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var actionButtonSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            SectionHeader(title: "Set Up Action Button")
                .padding(.leading, 4)

            VStack(spacing: 0) {
                actionStep(
                    number: 1,
                    title: "Open Settings",
                    detail: "Go to Settings → Action Button on your iPhone 15 Pro or later."
                )
                Divider().padding(.leading, 52)
                actionStep(
                    number: 2,
                    title: "Select Shortcut",
                    detail: "Swipe to the Shortcut option and tap \"Choose a Shortcut\"."
                )
                Divider().padding(.leading, 52)
                actionStep(
                    number: 3,
                    title: "Pick HeresMyCard",
                    detail: "Find \"Show My Card QR\" or \"NFC Share\" from HeresMyCard in the list."
                )
                Divider().padding(.leading, 52)
                actionStep(
                    number: 4,
                    title: "One-Tap Ready",
                    detail: "Press your Action Button to instantly show your card or write to an NFC tag."
                )
            }
            .cardSurface()
        }
    }

    private func actionStep(number: Int, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: AppTheme.Spacing.md) {
            ZStack {
                Circle()
                    .fill(Color.accentColor.opacity(0.12))
                    .frame(width: 32, height: 32)
                Text("\(number)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color.accentColor)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 12)
            Spacer()
        }
        .padding(.horizontal, AppTheme.Spacing.md)
    }

    private var shortcutsSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            SectionHeader(title: "Available Shortcuts")
                .padding(.leading, 4)

            VStack(spacing: 0) {
                shortcutRow(
                    icon: "qrcode",
                    color: Color(hex: "#6C47FF")!,
                    title: "Show My Card QR",
                    detail: "Opens your card's QR code for instant scanning"
                )
                Divider().padding(.leading, 56)
                shortcutRow(
                    icon: "wave.3.forward.circle.fill",
                    color: Color(hex: "#00C7BE")!,
                    title: "NFC Share",
                    detail: "Opens NFC writer to share your card with a tap"
                )
                Divider().padding(.leading, 56)
                shortcutRow(
                    icon: "doc.on.doc",
                    color: Color(hex: "#007AFF")!,
                    title: "Copy Contact",
                    detail: "Copies your vCard data to clipboard"
                )
                Divider().padding(.leading, 56)
                shortcutRow(
                    icon: "info.circle",
                    color: Color(hex: "#FF9500")!,
                    title: "Get Card Info",
                    detail: "Returns a specific field (name, email, phone…)"
                )
            }
            .cardSurface()
        }
    }

    private func shortcutRow(icon: String, color: Color, title: String, detail: String) -> some View {
        HStack(spacing: AppTheme.Spacing.md) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(color.opacity(0.12))
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(color)
            }
            .padding(.leading, AppTheme.Spacing.md)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 12)
            .padding(.trailing, AppTheme.Spacing.md)

            Spacer()
        }
    }
}

// MARK: - SettingsView

struct SettingsView: View {
    @Environment(CardStore.self) private var store
    @AppStorage("defaultTemplate") private var defaultTemplate: String = CardTemplate.classic.rawValue
    @AppStorage("hapticFeedback")  private var hapticFeedback: Bool = true
    @AppStorage("autoSaveQR")      private var autoSaveQR: Bool = false

    private let sync = CloudSyncService.shared

    var body: some View {
        NavigationStack {
            List {
                // MARK: Defaults
                Section("Defaults") {
                    Picker("Default Template", selection: $defaultTemplate) {
                        ForEach(CardTemplate.allCases) { t in
                            Text(t.displayName).tag(t.rawValue)
                        }
                    }
                }

                // MARK: iCloud Sync
                Section {
                    @Bindable var s = store
                    Toggle(isOn: $s.iCloudSyncEnabled) {
                        Label("iCloud Sync", systemImage: "icloud")
                    }
                    .onChange(of: store.iCloudSyncEnabled) { _, enabled in
                        if enabled { store.pushToCloud() }
                    }
                    .disabled(!sync.isAvailable)

                    if !sync.isAvailable {
                        Label("Sign in to iCloud in Settings to enable sync.", systemImage: "info.circle")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    if store.iCloudSyncEnabled {
                        Button {
                            store.syncFromCloud()
                            sync.forceSync()
                        } label: {
                            HStack {
                                Label("Sync Now", systemImage: "arrow.triangle.2.circlepath.icloud")
                                Spacer()
                                if sync.isSyncing {
                                    ProgressView()
                                } else if let date = sync.lastSyncDate {
                                    Text(date.formatted(.relative(presentation: .named)))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                } header: {
                    Text("Sync")
                } footer: {
                    Text("Card metadata syncs across devices via iCloud. Logos are stored locally only.")
                }

                // MARK: Behavior
                Section("Behavior") {
                    Toggle("Haptic Feedback", isOn: $hapticFeedback)
                    Toggle("Auto-Save QR to Photos", isOn: $autoSaveQR)
                }

                // MARK: About
                Section("About") {
                    LabeledContent("Version", value: "1.0.0")
                    LabeledContent("Build", value: "1")
                    Link("Privacy Policy", destination: URL(string: "https://heresmycard.app/privacy")!)
                    Link("Support", destination: URL(string: "mailto:support@heresmycard.app")!)
                }

                // MARK: Data
                Section("Data") {
                    ShareLink(
                        item: exportAllCards(),
                        preview: SharePreview("All Cards", icon: Image(systemName: "rectangle.stack"))
                    ) {
                        Label("Export All Cards", systemImage: "square.and.arrow.up")
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }

    private func exportAllCards() -> String {
        store.cards.map(\.vCardString).joined(separator: "\n\n")
    }
}

#Preview {
    ContentView()
        .environment(CardStore())
}
