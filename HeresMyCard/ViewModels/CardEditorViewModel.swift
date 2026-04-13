import Foundation
import Observation
import SwiftUI
import PhotosUI

// MARK: - CardEditorViewModel

@Observable
final class CardEditorViewModel {
    var card: BusinessCard
    var selectedPhotoItem: PhotosPickerItem?
    var isLoadingPhoto: Bool = false
    var showDeleteFieldAlert: Bool = false
    var pendingDeleteField: CustomField?
    var showFieldPresets: Bool = false
    var validationErrors: [String] = []

    let isNew: Bool

    init(card: BusinessCard? = nil) {
        if let card {
            self.card = card
            self.isNew = false
        } else {
            self.card = BusinessCard()
            self.isNew = true
        }
    }

    // MARK: - Logo Handling

    func loadSelectedPhoto() async {
        guard let item = selectedPhotoItem else { return }
        isLoadingPhoto = true
        defer { isLoadingPhoto = false }

        do {
            guard let data = try await item.loadTransferable(type: Data.self) else { return }
            // Downscale to max 512x512 for storage efficiency
            if let ui = UIImage(data: data), let compressed = downsample(ui, maxDimension: 512) {
                card.logoData = compressed.pngData()
            } else {
                card.logoData = data
            }
        } catch {
            print("[CardEditor] Photo load error: \(error)")
        }
    }

    private func downsample(_ image: UIImage, maxDimension: CGFloat) -> UIImage? {
        let size = image.size
        let ratio = min(maxDimension / size.width, maxDimension / size.height, 1)
        let newSize = CGSize(width: size.width * ratio, height: size.height * ratio)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in image.draw(in: CGRect(origin: .zero, size: newSize)) }
    }

    func removeLogo() {
        card.logoData = nil
        card.logoScale = 1.0
        card.logoOffsetX = 0
        card.logoOffsetY = 0
    }

    // MARK: - Custom Fields

    func addCustomField(_ field: CustomField) {
        card.customFields.append(field)
    }

    func removeCustomField(_ field: CustomField) {
        card.customFields.removeAll { $0.id == field.id }
    }

    func moveCustomField(from source: IndexSet, to destination: Int) {
        card.customFields.move(fromOffsets: source, toOffset: destination)
    }

    // MARK: - Validation

    @discardableResult
    func validate() -> Bool {
        validationErrors = []
        if card.name.trimmingCharacters(in: .whitespaces).isEmpty {
            validationErrors.append("Name is required")
        }
        if !card.email.isEmpty && !card.email.contains("@") {
            validationErrors.append("Email address looks invalid")
        }
        return validationErrors.isEmpty
    }

    var isValid: Bool { validate() }

    // MARK: - Accent Colors (Swatches)

    static let accentSwatches: [(name: String, hex: String)] = [
        ("Blue",    "#007AFF"),
        ("Indigo",  "#6C47FF"),
        ("Purple",  "#AF52DE"),
        ("Pink",    "#FF2D55"),
        ("Red",     "#FF3B30"),
        ("Orange",  "#FF9500"),
        ("Gold",    "#C9A84C"),
        ("Teal",    "#5AC8FA"),
        ("Mint",    "#00C7BE"),
        ("Green",   "#34C759"),
        ("Lime",    "#00FF9F"),
        ("Graphite","#636366"),
        ("Black",   "#1C1C1E"),
        ("White",   "#F2F2F7")
    ]
}
