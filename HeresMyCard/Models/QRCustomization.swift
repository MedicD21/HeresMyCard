import SwiftUI

// MARK: - QRCustomization

struct QRCustomization: Codable, Equatable {
    var foregroundColorHex: String = "#000000"
    var backgroundColorHex: String = "#FFFFFF"
    var cornerStyle: CornerStyle = .square
    var includesLogo: Bool = true
    var errorCorrection: ErrorCorrection = .medium
    var size: CGFloat = 240

    var foregroundColor: Color {
        Color(hex: foregroundColorHex) ?? .black
    }

    var backgroundColorValue: Color {
        Color(hex: backgroundColorHex) ?? .white
    }

    enum CornerStyle: String, Codable, CaseIterable, Identifiable {
        case square
        case rounded
        case dots

        var id: String { rawValue }

        var displayName: String {
            switch self {
            case .square:  return "Square"
            case .rounded: return "Rounded"
            case .dots:    return "Dots"
            }
        }

        var sfSymbol: String {
            switch self {
            case .square:  return "square"
            case .rounded: return "square.fill"
            case .dots:    return "circle.grid.3x3.fill"
            }
        }
    }

    enum ErrorCorrection: String, Codable, CaseIterable, Identifiable {
        case low      // ~7%
        case medium   // ~15%
        case quartile // ~25%
        case high     // ~30%

        var id: String { rawValue }
        var displayName: String {
            switch self {
            case .low:      return "Low (7%)"
            case .medium:   return "Medium (15%)"
            case .quartile: return "High (25%)"
            case .high:     return "Max (30%)"
            }
        }

        var ciValue: String {
            switch self {
            case .low:      return "L"
            case .medium:   return "M"
            case .quartile: return "Q"
            case .high:     return "H"
            }
        }
    }

    static let `default` = QRCustomization()
}
