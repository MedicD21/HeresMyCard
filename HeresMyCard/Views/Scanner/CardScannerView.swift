import SwiftUI
import VisionKit
import AVFoundation

// MARK: - CardScannerView
//
// Two-mode scanner:
//   1. Live camera → OCR physical paper business card
//   2. QR scan → parse encoded vCard

struct CardScannerView: View {
    @Environment(CardStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var mode: ScanMode = .card
    @State private var scannedCard: BusinessCard?
    @State private var showPreview  = false
    @State private var isProcessing = false
    @State private var errorMessage: String?
    @State private var cameraPermission = AVCaptureDevice.authorizationStatus(for: .video)

    enum ScanMode: String, CaseIterable {
        case card = "Business Card"
        case qr   = "QR Code"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                if cameraPermission == .authorized {
                    cameraView
                } else {
                    permissionView
                }
            }
            .navigationTitle("Card Scanner")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(.white)
                }
            }
            .sheet(isPresented: $showPreview) {
                if let card = scannedCard {
                    ImportPreviewSheet(card: card) { finalized in
                        store.addReceived(finalized, source: mode == .qr ? .qr : .scanner)
                        dismiss()
                    }
                }
            }
            .task { await requestCamera() }
        }
    }

    // MARK: - Camera View

    private var cameraView: some View {
        ZStack {
            // Camera feed
            if mode == .qr {
                QRDataScannerView(onScan: { string in
                    handleQRScan(string)
                })
                .ignoresSafeArea()
            } else {
                PhotoCaptureView(onCapture: { image in
                    Task { await processCardImage(image) }
                })
                .ignoresSafeArea()
            }

            // Overlay
            VStack {
                // Mode toggle
                Picker("", selection: $mode) {
                    ForEach(ScanMode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 24)
                .padding(.top, 16)
                .background(Color.clear)

                Spacer()

                // Finder frame
                finderFrame

                Spacer()

                // Hint
                VStack(spacing: 8) {
                    if isProcessing {
                        HStack(spacing: 10) {
                            ProgressView().tint(.white)
                            Text("Reading card…").foregroundStyle(.white)
                        }
                    } else {
                        Text(mode == .card
                             ? "Position the business card inside the frame"
                             : "Point at a HeresMyCard QR code")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.white.opacity(0.85))
                            .multilineTextAlignment(.center)
                    }

                    if let err = errorMessage {
                        Text(err)
                            .font(.caption)
                            .foregroundStyle(.red)
                            .padding(.horizontal, 16)
                    }
                }
                .padding(.bottom, 40)
                .padding(.horizontal, 24)
            }
        }
    }

    // MARK: - Finder Frame

    private var finderFrame: some View {
        let size: CGFloat = mode == .card ? 280 : 240
        let ratio: CGFloat = mode == .card ? 1 / 1.75 : 1

        return ZStack {
            // Dimmed overlay with cutout
            Rectangle()
                .fill(.black.opacity(0.5))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .frame(width: size, height: size * ratio)
                        .blendMode(.destinationOut)
                )
                .compositingGroup()
                .ignoresSafeArea()

            // Corner brackets
            RoundedRectangle(cornerRadius: 12)
                .stroke(.white, lineWidth: 2)
                .frame(width: size, height: size * ratio)
        }
    }

    // MARK: - Permission View

    private var permissionView: some View {
        VStack(spacing: AppTheme.Spacing.xl) {
            Image(systemName: "camera.slash.fill")
                .font(.system(size: 64))
                .foregroundStyle(.secondary)
            Text("Camera Access Required")
                .font(.title2.bold())
                .foregroundStyle(.white)
            Text("Allow camera access to scan business cards and QR codes.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Open Settings") {
                UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!)
            }
            .secondaryButton()
            .frame(maxWidth: 220)
        }
        .padding(AppTheme.Spacing.xl)
    }

    // MARK: - Handlers

    private func handleQRScan(_ string: String) {
        guard !isProcessing else { return }
        isProcessing = true

        // Try vCard parse
        if string.contains("BEGIN:VCARD") {
            let nfc = NFCService()
            // Re-use vCard parser logic via a simple inline parse
            scannedCard = parseVCard(string)
        }
        // Try URL — could be an App Clip URL or profile link
        else if string.hasPrefix("http") {
            var card = BusinessCard()
            card.website = string
            scannedCard = card
        }

        if scannedCard != nil { showPreview = true }
        else { errorMessage = "No card data found in QR code" }
        isProcessing = false
    }

    private func processCardImage(_ image: UIImage) async {
        await MainActor.run { isProcessing = true; errorMessage = nil }
        let card = await CardScannerService.shared.parseCard(from: image)
        await MainActor.run {
            isProcessing = false
            if card.isEmpty {
                errorMessage = "Could not read card — try better lighting or a clearer angle"
            } else {
                scannedCard = card
                showPreview = true
            }
        }
    }

    private func requestCamera() async {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        if status == .notDetermined {
            await AVCaptureDevice.requestAccess(for: .video)
        }
        await MainActor.run {
            cameraPermission = AVCaptureDevice.authorizationStatus(for: .video)
        }
    }

    // Simple vCard parser (mirrors NFCService logic)
    private func parseVCard(_ string: String) -> BusinessCard? {
        var card = BusinessCard()
        let lines = string.components(separatedBy: .newlines)
        for line in lines {
            let parts = line.split(separator: ":", maxSplits: 1)
            guard parts.count == 2 else { continue }
            let key = String(parts[0]).uppercased()
            let val = String(parts[1]).trimmingCharacters(in: .whitespaces)
            switch true {
            case key == "FN":          card.name    = val
            case key == "TITLE":       card.title   = val
            case key.hasPrefix("ORG"): card.company = val
            case key.hasPrefix("TEL"): card.phone   = val
            case key.hasPrefix("EMAIL"): card.email = val
            case key == "URL":         card.website = val
            default: break
            }
        }
        return card.isEmpty ? nil : card
    }
}

// MARK: - QRDataScannerView (DataScannerViewController wrapper)

struct QRDataScannerView: UIViewControllerRepresentable {
    let onScan: (String) -> Void

    func makeUIViewController(context: Context) -> DataScannerViewController {
        let vc = DataScannerViewController(
            recognizedDataTypes: [.barcode(symbologies: [.qr])],
            qualityLevel: .balanced,
            recognizesMultipleItems: false,
            isHighFrameRateTrackingEnabled: false,
            isGuidanceEnabled: true,
            isHighlightingEnabled: true
        )
        vc.delegate = context.coordinator
        try? vc.startScanning()
        return vc
    }

    func updateUIViewController(_ uiVC: DataScannerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onScan: onScan) }

    class Coordinator: NSObject, DataScannerViewControllerDelegate {
        let onScan: (String) -> Void
        private var didScan = false
        init(onScan: @escaping (String) -> Void) { self.onScan = onScan }

        func dataScanner(_ dataScanner: DataScannerViewController,
                         didTapOn item: RecognizedItem) {
            if case .barcode(let b) = item, !didScan {
                didScan = true
                onScan(b.payloadStringValue ?? "")
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) { self.didScan = false }
            }
        }
    }
}

// MARK: - PhotoCaptureView (camera capture for OCR)

struct PhotoCaptureView: UIViewControllerRepresentable {
    let onCapture: (UIImage) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.cameraCaptureMode = .photo
        picker.showsCameraControls = true
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiVC: UIImagePickerController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(onCapture: onCapture) }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onCapture: (UIImage) -> Void
        init(onCapture: @escaping (UIImage) -> Void) { self.onCapture = onCapture }

        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage { onCapture(image) }
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {}
    }
}

#Preview {
    CardScannerView().environment(CardStore())
}
