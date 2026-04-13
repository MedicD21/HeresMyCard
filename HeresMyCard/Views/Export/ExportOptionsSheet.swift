import SwiftUI

// MARK: - ExportOptionsSheet

struct ExportOptionsSheet: View {
    let card: BusinessCard
    @Environment(\.dismiss) private var dismiss

    @State private var renderedImage: UIImage?
    @State private var pdfData: Data?
    @State private var labelPDFData: Data?
    @State private var isRendering = false
    @State private var showShare  = false
    @State private var shareItems: [Any] = []

    private let exporter = CardExportService.shared

    var body: some View {
        NavigationStack {
            List {
                // MARK: - Preview
                Section {
                    if let img = renderedImage {
                        Image(uiImage: img)
                            .resizable()
                            .scaledToFit()
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .shadow(color: .black.opacity(0.08), radius: 8)
                            .listRowInsets(EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16))
                    } else {
                        ProgressView("Rendering…").frame(maxWidth: .infinity).padding()
                    }
                }

                // MARK: - Image
                Section("Image") {
                    exportRow(
                        icon: "photo", color: .blue,
                        title: "Save to Photos",
                        subtitle: "3× high-res PNG · ~1050×600"
                    ) { saveToPhotos() }

                    shareRow(
                        icon: "square.and.arrow.up", color: .blue,
                        title: "Share Image",
                        subtitle: "Share via AirDrop, Messages, etc."
                    ) { guard let img = renderedImage else { return }
                        share([img]) }
                }

                // MARK: - PDF
                Section("PDF") {
                    shareRow(
                        icon: "doc.richtext", color: .red,
                        title: "Single Card PDF",
                        subtitle: "3.5\" × 2\" business card size"
                    ) { guard let d = pdfData else { return }
                        share([pdfURL(d, name: "\(card.displayName)-card.pdf")]) }

                    shareRow(
                        icon: "rectangle.grid.2x2", color: .red,
                        title: "Label Sheet PDF",
                        subtitle: "10 cards · Avery 5371 layout"
                    ) { guard let d = labelPDFData else { return }
                        share([pdfURL(d, name: "\(card.displayName)-labels.pdf")]) }
                }

                // MARK: - vCard
                Section("Contact Data") {
                    shareRow(
                        icon: "person.crop.rectangle", color: .teal,
                        title: "Export vCard (.vcf)",
                        subtitle: "Standard contact format"
                    ) {
                        let data = exporter.vCardData(card)
                        let url  = tempURL(data, name: "\(card.displayName).vcf")
                        share([url])
                    }

                    shareRow(
                        icon: "doc.on.doc", color: .teal,
                        title: "Copy vCard Text",
                        subtitle: "Paste into any text field"
                    ) { UIPasteboard.general.string = card.vCardString }
                }
            }
            .navigationTitle("Export Card")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $showShare) {
                ShareSheet(items: shareItems)
            }
            .task { await render() }
        }
    }

    // MARK: - Row Builders

    private func exportRow(icon: String, color: Color, title: String, subtitle: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: AppTheme.Spacing.md) {
                iconBadge(icon, color: color)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.system(size: 15, weight: .medium)).foregroundStyle(.primary)
                    Text(subtitle).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
            }
        }
        .buttonStyle(.plain)
    }

    private func shareRow(icon: String, color: Color, title: String, subtitle: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: AppTheme.Spacing.md) {
                iconBadge(icon, color: color)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.system(size: 15, weight: .medium)).foregroundStyle(.primary)
                    Text(subtitle).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 13)).foregroundStyle(.secondary)
            }
        }
        .buttonStyle(.plain)
    }

    private func iconBadge(_ icon: String, color: Color) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(color.opacity(0.12)).frame(width: 36, height: 36)
            Image(systemName: icon).font(.system(size: 16)).foregroundStyle(color)
        }
    }

    // MARK: - Actions

    @MainActor
    private func render() async {
        isRendering = true
        renderedImage  = exporter.renderCardImage(card)
        pdfData        = exporter.renderCardPDF(card)
        labelPDFData   = exporter.renderLabelSheetPDF(card: card)
        isRendering    = false
    }

    private func saveToPhotos() {
        guard let img = renderedImage else { return }
        UIImageWriteToSavedPhotosAlbum(img, nil, nil, nil)
    }

    private func share(_ items: [Any]) {
        shareItems = items
        showShare  = true
    }

    private func pdfURL(_ data: Data, name: String) -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        try? data.write(to: url)
        return url
    }

    private func tempURL(_ data: Data, name: String) -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        try? data.write(to: url)
        return url
    }
}

#Preview {
    ExportOptionsSheet(card: .sample)
}
