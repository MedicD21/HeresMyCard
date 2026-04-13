import Foundation
import CoreImage
import CoreImage.CIFilterBuiltins
import UIKit
import SwiftUI

// MARK: - QRCodeService

final class QRCodeService {

    static let shared = QRCodeService()
    private init() {}

    // MARK: - Generate QR UIImage

    func generateQR(
        from string: String,
        customization: QRCustomization,
        logo: UIImage? = nil
    ) -> UIImage? {
        guard let data = string.data(using: .utf8) else { return nil }

        // 1. Generate raw CIImage QR code
        let filter = CIFilter.qrCodeGenerator()
        filter.message = data
        filter.correctionLevel = customization.errorCorrection.ciValue

        guard var qrCIImage = filter.outputImage else { return nil }

        // Scale up for crisp rendering
        let scale: CGFloat = customization.size / 30.0
        qrCIImage = qrCIImage.transformed(by: CGAffineTransform(scaleX: scale, y: scale))

        // 2. Apply false-color (foreground / background)
        let colorFilter = CIFilter.falseColor()
        colorFilter.inputImage = qrCIImage
        colorFilter.color0 = CIColor(color: UIColor(customization.backgroundColorValue))
        colorFilter.color1 = CIColor(color: UIColor(customization.foregroundColor))

        guard let coloredCIImage = colorFilter.outputImage else { return nil }

        // 3. Render to UIImage
        let context = CIContext()
        let extent = coloredCIImage.extent
        guard let cgImage = context.createCGImage(coloredCIImage, from: extent) else { return nil }
        var qrImage = UIImage(cgImage: cgImage)

        // 4. Apply corner style
        qrImage = applyCornerStyle(to: qrImage, style: customization.cornerStyle, size: customization.size)

        // 5. Overlay logo
        if customization.includesLogo, let logo {
            qrImage = overlayLogo(logo, on: qrImage, qrSize: customization.size)
        }

        return qrImage
    }

    // MARK: - Corner Style

    private func applyCornerStyle(to image: UIImage, style: QRCustomization.CornerStyle, size: CGFloat) -> UIImage {
        guard style == .rounded else { return image }
        let renderer = UIGraphicsImageRenderer(size: image.size)
        return renderer.image { ctx in
            let rect = CGRect(origin: .zero, size: image.size)
            let path = UIBezierPath(roundedRect: rect, cornerRadius: size * 0.04)
            ctx.cgContext.addPath(path.cgPath)
            ctx.cgContext.clip()
            image.draw(in: rect)
        }
    }

    // MARK: - Logo Overlay

    private func overlayLogo(_ logo: UIImage, on qrImage: UIImage, qrSize: CGFloat) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: qrImage.size)
        return renderer.image { _ in
            qrImage.draw(at: .zero)

            let logoSize = qrImage.size.width * 0.22
            let origin = CGPoint(
                x: (qrImage.size.width - logoSize) / 2,
                y: (qrImage.size.height - logoSize) / 2
            )
            let logoRect = CGRect(origin: origin, size: CGSize(width: logoSize, height: logoSize))

            // White background circle behind logo
            UIColor.white.setFill()
            let bgPath = UIBezierPath(roundedRect: logoRect.insetBy(dx: -4, dy: -4), cornerRadius: logoSize * 0.25)
            bgPath.fill()

            // Draw logo clipped to rounded rect
            let clipPath = UIBezierPath(roundedRect: logoRect, cornerRadius: logoSize * 0.2)
            clipPath.addClip()
            logo.draw(in: logoRect)
        }
    }

    // MARK: - Generate from BusinessCard

    func generateQR(for card: BusinessCard, customization: QRCustomization) -> UIImage? {
        let logo = card.logoData.flatMap { UIImage(data: $0) }
        return generateQR(from: card.vCardString, customization: customization, logo: logo)
    }

    // MARK: - SwiftUI Image

    func generateQRImage(for card: BusinessCard, customization: QRCustomization) -> Image? {
        guard let ui = generateQR(for: card, customization: customization) else { return nil }
        return Image(uiImage: ui)
    }
}
