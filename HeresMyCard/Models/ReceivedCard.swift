import Foundation

// MARK: - ReceivedCard

struct ReceivedCard: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var card: BusinessCard
    var receivedAt: Date = Date()
    var source: ReceiveSource = .nfc
    var isNew: Bool = true          // badge indicator

    enum ReceiveSource: String, Codable, CaseIterable {
        case nfc, qr, nearby, scanner

        var displayName: String {
            switch self {
            case .nfc:     return "NFC"
            case .qr:      return "QR Code"
            case .nearby:  return "Nearby Share"
            case .scanner: return "Card Scanner"
            }
        }

        var icon: String {
            switch self {
            case .nfc:     return "wave.3.forward.circle.fill"
            case .qr:      return "qrcode"
            case .nearby:  return "antenna.radiowaves.left.and.right"
            case .scanner: return "camera.viewfinder"
            }
        }

        var color: String {
            switch self {
            case .nfc:     return "#00C7BE"
            case .qr:      return "#6C47FF"
            case .nearby:  return "#FF9500"
            case .scanner: return "#34C759"
            }
        }
    }
}
