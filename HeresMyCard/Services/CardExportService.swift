import SwiftUI
import PDFKit
import UIKit

// MARK: - CardExportService

final class CardExportService {

    static let shared = CardExportService()
    private init() {}

    // MARK: - High-Resolution Image (ImageRenderer)
    //
    // Renders at 3× screen scale → ~1050×600 pt at 300 DPI equivalent.

    @MainActor
    func renderCardImage(_ card: BusinessCard, scale: CGFloat = 3.0) -> UIImage? {
        let cardView = CardRenderView(card: card)
            .frame(width: 350, height: 200)
            .environment(\.colorScheme, .light)

        let renderer = ImageRenderer(content: cardView)
        renderer.scale = scale
        return renderer.uiImage
    }

    // MARK: - PDF: Single card page (3.5" × 2" at 72 DPI = 252 × 144 pt)

    @MainActor
    func renderCardPDF(_ card: BusinessCard) -> Data? {
        let pageSize = CGSize(width: 252, height: 144)
        return PDFKit.PDFDocument().pdfData(pageSize: pageSize) { ctx in
            let cardView = CardRenderView(card: card)
                .frame(width: pageSize.width, height: pageSize.height)
                .environment(\.colorScheme, .light)
            let renderer = ImageRenderer(content: cardView)
            renderer.scale = 1.0
            if let img = renderer.uiImage {
                img.draw(in: CGRect(origin: .zero, size: pageSize))
            }
        }
    }

    // MARK: - PDF: Label sheet (10 cards per page, Avery 5371 layout)

    @MainActor
    func renderLabelSheetPDF(card: BusinessCard, count: Int = 10) -> Data? {
        // US Letter: 612 × 792 pt (8.5" × 11")
        // Avery 5371: 2 cols × 5 rows, card 252×144pt, margins 54pt top, 18pt sides, 0 gap
        let pageWidth:  CGFloat = 612
        let pageHeight: CGFloat = 792
        let cardW:      CGFloat = 252
        let cardH:      CGFloat = 144
        let marginTop:  CGFloat = 54
        let marginLeft: CGFloat = 18
        let gapX:       CGFloat = (pageWidth  - marginLeft * 2 - cardW * 2) / 1
        let gapY:       CGFloat = 0
        let cols = 2, rows = 5

        let pdfRenderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight))
        return pdfRenderer.pdfData { ctx in
            ctx.beginPage()
            for row in 0..<rows {
                for col in 0..<cols {
                    let idx = row * cols + col
                    guard idx < count else { return }
                    let x = marginLeft + CGFloat(col) * (cardW + gapX)
                    let y = marginTop  + CGFloat(row) * (cardH + gapY)

                    // Draw card using UIKit rendering fallback
                    let cardRect = CGRect(x: x, y: y, width: cardW, height: cardH)
                    drawCardInRect(card: card, rect: cardRect, in: ctx.cgContext)
                }
            }
        }
    }

    // MARK: - vCard file

    func vCardData(_ card: BusinessCard) -> Data {
        (card.vCardString.data(using: .utf8)) ?? Data()
    }

    // MARK: - Helpers

    private func drawCardInRect(card: BusinessCard, rect: CGRect, in ctx: CGContext) {
        // Clip to card bounds with rounded corners
        let path = UIBezierPath(roundedRect: rect, cornerRadius: 4)
        ctx.saveGState()
        path.addClip()

        // Background fill using accent color
        UIColor(card.accentColor).withAlphaComponent(0.08).setFill()
        UIRectFill(rect)

        // White base
        UIColor.white.setFill()
        UIRectFill(rect)

        // Text
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 10, weight: .bold),
            .foregroundColor: UIColor.label
        ]
        let nameStr = card.name as NSString
        nameStr.draw(at: CGPoint(x: rect.minX + 8, y: rect.minY + 10), withAttributes: attrs)

        let subAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 7),
            .foregroundColor: UIColor.secondaryLabel
        ]
        ([card.title, card.company, card.email, card.phone] as [String])
            .filter { !$0.isEmpty }
            .prefix(4)
            .enumerated()
            .forEach { i, text in
                (text as NSString).draw(
                    at: CGPoint(x: rect.minX + 8, y: rect.minY + 24 + CGFloat(i) * 10),
                    withAttributes: subAttrs
                )
            }

        ctx.restoreGState()

        // Border
        UIColor(card.accentColor).withAlphaComponent(0.3).setStroke()
        path.lineWidth = 0.5
        path.stroke()
    }
}

// MARK: - PDFDocument convenience

private extension PDFDocument {
    func pdfData(pageSize: CGSize, draw: @escaping (CGContext) -> Void) -> Data? {
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(origin: .zero, size: pageSize))
        return renderer.pdfData { ctx in
            ctx.beginPage()
            draw(ctx.cgContext)
        }
    }
}
