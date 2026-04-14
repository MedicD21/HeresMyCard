import SwiftUI
import CoreNFC
import CoreLocation

// MARK: - OnboardingView
// Multi-page welcome flow shown once on first launch.
// Requests NFC, Camera, Contacts, and Photo Library permissions
// at the appropriate steps, then lets the user create their first card.

struct OnboardingView: View {
    @Environment(CardStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var page: Int = 0

    // Permission states
    @State private var cameraGranted   = false
    @State private var contactsGranted = false
    @State private var photosGranted   = false

    // First card creation
    @State private var showCardCreator = false

    private let totalPages = 6

    var body: some View {
        ZStack(alignment: .bottom) {
            // Page content
            TabView(selection: $page) {
                OnboardingPage(index: 0, content: welcomePage)
                OnboardingPage(index: 1, content: nfcPage)
                OnboardingPage(index: 2, content: cameraPage)
                OnboardingPage(index: 3, content: contactsPage)
                OnboardingPage(index: 4, content: nearbyPage)
                OnboardingPage(index: 5, content: actionButtonPage)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.spring(response: 0.4, dampingFraction: 0.85), value: page)

            // Bottom controls
            VStack(spacing: 20) {
                // Dots
                HStack(spacing: 8) {
                    ForEach(0..<totalPages, id: \.self) { i in
                        Capsule()
                            .fill(i == page ? Color.accentColor : Color(.systemGray4))
                            .frame(width: i == page ? 24 : 8, height: 8)
                            .animation(.spring(response: 0.35, dampingFraction: 0.7), value: page)
                    }
                }

                // Primary CTA
                Button(action: advance) {
                    Text(primaryButtonTitle)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(Color.accentColor)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .shadow(color: Color.accentColor.opacity(0.35), radius: 12, x: 0, y: 6)
                }

                // Skip
                if page < totalPages - 1 {
                    Button("Skip for Now") { finish() }
                        .font(.system(size: 15))
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 48)
        }
        .ignoresSafeArea(edges: .top)
        .fullScreenCover(isPresented: $showCardCreator, onDismiss: finish) {
            CardEditorView(viewModel: CardEditorViewModel())
        }
    }

    // MARK: - Pages

    private var welcomePage: some View {
        OnboardingPageContent(
            icon: "rectangle.stack.fill",
            iconColor: Color.accentColor,
            title: "Welcome to\nHeresMyCard",
            message: "The modern digital business card. Share your contact details instantly via NFC, QR code, Nearby Share, and more.",
            visual: {
                AnyView(
                    ZStack {
                        ForEach(0..<3) { i in
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color.accentColor.opacity(0.8 - Double(i) * 0.2),
                                            Color.accentColor.opacity(0.5 - Double(i) * 0.15)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 240, height: 140)
                                .rotationEffect(.degrees(Double(i - 1) * 8))
                                .offset(y: CGFloat(i - 1) * 12)
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Jane Smith")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(.white)
                            Text("Product Designer")
                                .font(.system(size: 13))
                                .foregroundStyle(.white.opacity(0.8))
                            Text("Acme Corp")
                                .font(.system(size: 12))
                                .foregroundStyle(.white.opacity(0.65))
                        }
                        .frame(width: 200, alignment: .leading)
                    }
                )
            }
        )
    }

    private var nfcPage: some View {
        OnboardingPageContent(
            icon: "wave.3.forward.circle.fill",
            iconColor: Color(hex: "#00C7BE") ?? .teal,
            title: "Tap to Share\nwith NFC",
            message: "Hold your iPhone near another device or an NFC tag to instantly transfer your business card. No app needed on the other end.",
            visual: {
                AnyView(
                    ZStack {
                        ForEach([0.8, 0.5, 0.25], id: \.self) { opacity in
                            Circle()
                                .stroke(Color(hex: "#00C7BE")!.opacity(opacity), lineWidth: 2)
                                .frame(width: 140 * (1.5 - opacity), height: 140 * (1.5 - opacity))
                        }
                        Image(systemName: "iphone.radiowaves.left.and.right")
                            .font(.system(size: 64, weight: .light))
                            .foregroundStyle(Color(hex: "#00C7BE")!)
                            .symbolEffect(.pulse)
                    }
                )
            }
        )
    }

    private var cameraPage: some View {
        OnboardingPageContent(
            icon: "camera.viewfinder",
            iconColor: Color(hex: "#FF9500") ?? .orange,
            title: "Scan Cards &\nQR Codes",
            message: "Point your camera at a physical business card to import it instantly, or scan QR codes from other HeresMyCard users.",
            visual: {
                AnyView(
                    ZStack {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Color(hex: "#FF9500")!.opacity(0.3), lineWidth: 2)
                            .frame(width: 200, height: 130)

                        // Corner brackets
                        ForEach([(0, 0, 1, 1), (1, 0, -1, 1), (0, 1, 1, -1), (1, 1, -1, -1)],
                                id: \.0) { (h, v, sx, sy) in
                            cornerBracket(sx: CGFloat(sx), sy: CGFloat(sy))
                                .offset(x: h == 0 ? -88 : 88, y: v == 0 ? -53 : 53)
                        }

                        Image(systemName: "rectangle.and.text.magnifyingglass")
                            .font(.system(size: 36, weight: .light))
                            .foregroundStyle(Color(hex: "#FF9500")!)
                    }
                )
            },
            permissionAction: {
                Task { await requestCamera() }
            },
            permissionLabel: cameraGranted ? "Camera Access Granted" : "Allow Camera Access",
            permissionGranted: cameraGranted
        )
    }

    private func cornerBracket(sx: CGFloat, sy: CGFloat) -> some View {
        Path { p in
            p.move(to: CGPoint(x: 0, y: 16 * sy))
            p.addLine(to: CGPoint(x: 0, y: 0))
            p.addLine(to: CGPoint(x: 16 * sx, y: 0))
        }
        .stroke(Color(hex: "#FF9500")!, style: StrokeStyle(lineWidth: 3, lineCap: .round))
        .frame(width: 20, height: 20)
    }

    private var contactsPage: some View {
        OnboardingPageContent(
            icon: "person.crop.circle.badge.plus",
            iconColor: Color(hex: "#34C759") ?? .green,
            title: "Save & Import\nContacts",
            message: "Save received cards directly to your Contacts app, or import existing contacts to create a business card in seconds.",
            visual: {
                AnyView(
                    VStack(spacing: 12) {
                        ForEach(["Jane Smith", "Alex Johnson", "Morgan Lee"], id: \.self) { name in
                            HStack(spacing: 10) {
                                Circle()
                                    .fill(Color(hex: "#34C759")!.opacity(0.2))
                                    .frame(width: 36, height: 36)
                                    .overlay(
                                        Text(String(name.prefix(1)))
                                            .font(.system(size: 15, weight: .semibold))
                                            .foregroundStyle(Color(hex: "#34C759")!)
                                    )
                                Text(name)
                                    .font(.system(size: 14, weight: .medium))
                                Spacer()
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Color(hex: "#34C759")!)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color(.systemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                    }
                    .frame(width: 260)
                )
            },
            permissionAction: {
                Task { await requestContacts() }
            },
            permissionLabel: contactsGranted ? "Contacts Access Granted" : "Allow Contacts Access",
            permissionGranted: contactsGranted
        )
    }

    private var nearbyPage: some View {
        OnboardingPageContent(
            icon: "antenna.radiowaves.left.and.right",
            iconColor: Color(hex: "#6C47FF") ?? .purple,
            title: "Share Nearby\nwithout NFC",
            message: "Use Nearby Share to exchange cards with people around you over Wi-Fi or Bluetooth — even without an NFC tag.",
            visual: {
                AnyView(
                    ZStack {
                        // Two phones facing each other
                        HStack(spacing: 40) {
                            Image(systemName: "iphone")
                                .font(.system(size: 52, weight: .light))
                                .foregroundStyle(Color(hex: "#6C47FF")!)
                            Image(systemName: "iphone")
                                .font(.system(size: 52, weight: .light))
                                .foregroundStyle(Color(hex: "#6C47FF")!.opacity(0.5))
                        }
                        // Signal arcs between them
                        ForEach([0.2, 0.45, 0.7], id: \.self) { opacity in
                            Capsule()
                                .fill(Color(hex: "#6C47FF")!.opacity(opacity))
                                .frame(width: 4, height: 20)
                                .rotationEffect(.degrees(90))
                        }
                    }
                )
            }
        )
    }

    private var actionButtonPage: some View {
        OnboardingPageContent(
            icon: "bolt.fill",
            iconColor: Color(hex: "#FFD60A") ?? .yellow,
            title: "One Tap with\nAction Button",
            message: "Assign HeresMyCard to your Action Button or Siri for instant one-tap card sharing. Set it up in Settings → Action Button.",
            visual: {
                AnyView(
                    VStack(spacing: 16) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(Color(hex: "#FFD60A")!.opacity(0.15))
                                .frame(width: 72, height: 72)
                            Image(systemName: "bolt.fill")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundStyle(Color(hex: "#FFD60A")!)
                        }

                        VStack(spacing: 6) {
                            Text("Settings → Action Button")
                                .font(.system(size: 13, weight: .semibold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color(.secondarySystemBackground))
                                .clipShape(Capsule())

                            Image(systemName: "arrow.down")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Text("Shortcut → Show My Card QR")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(Color.accentColor)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.accentColor.opacity(0.1))
                                .clipShape(Capsule())
                        }
                    }
                )
            }
        )
    }

    // MARK: - Navigation

    private var primaryButtonTitle: String {
        switch page {
        case totalPages - 1: return "Create My First Card"
        case 2:              return cameraGranted   ? "Continue" : "Continue"
        case 3:              return contactsGranted ? "Continue" : "Continue"
        default:             return "Continue"
        }
    }

    private func advance() {
        if page < totalPages - 1 {
            withAnimation { page += 1 }
        } else {
            showCardCreator = true
        }
    }

    private func finish() {
        hasCompletedOnboarding = true
        dismiss()
    }

    // MARK: - Permission Requests

    @MainActor
    private func requestCamera() async {
        let status = await AVCaptureDevice.requestAccess(for: .video)
        cameraGranted = status
    }

    @MainActor
    private func requestContacts() async {
        let store = CNContactStore()
        do {
            let granted = try await store.requestAccess(for: .contacts)
            contactsGranted = granted
        } catch {
            contactsGranted = false
        }
    }
}

// MARK: - Imports (split to avoid top-level issues)

import AVFoundation
import Contacts

// MARK: - OnboardingPage Container

struct OnboardingPage<Content: View>: View {
    let index: Int
    let content: Content

    var body: some View {
        content
            .tag(index)
    }
}

// MARK: - OnboardingPageContent

struct OnboardingPageContent<Visual: View>: View {
    let icon: String
    let iconColor: Color
    let title: String
    let message: String
    @ViewBuilder let visual: () -> Visual

    var permissionAction: (() -> Void)?
    var permissionLabel: String = ""
    var permissionGranted: Bool = false

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Visual area
                ZStack {
                    // Background gradient blob
                    Circle()
                        .fill(iconColor.opacity(0.08))
                        .frame(width: 300, height: 300)
                        .blur(radius: 40)

                    visual()
                }
                .frame(height: 280)
                .frame(maxWidth: .infinity)

                // Text content
                VStack(spacing: 14) {
                    Text(title)
                        .font(.system(size: 30, weight: .bold))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(message)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 8)
                }
                .padding(.horizontal, 32)

                // Optional permission button
                if let action = permissionAction {
                    Button(action: action) {
                        HStack(spacing: 8) {
                            Image(systemName: permissionGranted ? "checkmark.circle.fill" : "lock.open.fill")
                            Text(permissionLabel)
                        }
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(permissionGranted ? .green : iconColor)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background((permissionGranted ? Color.green : iconColor).opacity(0.1))
                        .clipShape(Capsule())
                    }
                    .disabled(permissionGranted)
                    .animation(.spring(response: 0.3), value: permissionGranted)
                }

                // Spacer to push above bottom controls
                Spacer(minLength: 160)
            }
            .padding(.top, 60)
        }
    }
}
