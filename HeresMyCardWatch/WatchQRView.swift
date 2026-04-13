import SwiftUI
import CoreImage
import CoreImage.CIFilterBuiltins

// MARK: - WatchQRView
// Displays a full-screen QR code for the selected card.
// Uses CoreImage directly (no UIKit dependency on watchOS).

struct WatchQRView: View {
    let card: WatchCard

    @State private var qrImage: Image?

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                // QR Code
                Group {
                    if let img = qrImage {
                        img
                            .interpolation(.none)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                            .padding(8)
                            .background(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    } else {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Color(.darkGray))
                            .frame(height: 120)
                            .overlay {
                                ProgressView()
                            }
                    }
                }
                .padding(.horizontal, 4)

                // Card info
                VStack(spacing: 4) {
                    if !card.name.isEmpty {
                        Text(card.name)
                            .font(.system(size: 14, weight: .semibold))
                            .lineLimit(1)
                    }
                    if !card.title.isEmpty {
                        Text(card.title)
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    if !card.company.isEmpty {
                        Text(card.company)
                            .font(.system(size: 11))
                            .foregroundStyle(Color(hex: card.accentColorHex) ?? .blue)
                            .lineLimit(1)
                    }
                }

                // Contact quick-info
                if !card.email.isEmpty || !card.phone.isEmpty {
                    VStack(spacing: 6) {
                        if !card.email.isEmpty {
                            Label(card.email, systemImage: "envelope.fill")
                                .font(.system(size: 10))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                        if !card.phone.isEmpty {
                            Label(card.phone, systemImage: "phone.fill")
                                .font(.system(size: 10))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }
                    .padding(.top, 4)
                }
            }
            .padding(.vertical, 8)
        }
        .navigationTitle(card.name.isEmpty ? "QR Code" : card.name)
        .task { await generateQR() }
    }

    // MARK: - QR Generation

    @MainActor
    private func generateQR() async {
        let context = CIContext()
        let filter  = CIFilter.qrCodeGenerator()
        filter.message = Data(card.vCardString.utf8)
        filter.correctionLevel = "M"

        guard let output = filter.outputImage else { return }

        // Scale up to decent resolution
        let scale   = 10.0
        let scaled  = output.transformed(by: CGAffineTransform(scaleX: scale, y: scale))

        guard let cgImage = context.createCGImage(scaled, from: scaled.extent) else { return }
        qrImage = Image(decorative: cgImage, scale: 1, orientation: .up)
    }
}
