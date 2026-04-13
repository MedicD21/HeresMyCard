import SwiftUI

// MARK: - CardTemplate

enum CardTemplate: String, Codable, CaseIterable, Identifiable {
    case classic
    case executive
    case creative
    case tech
    case elegant
    case modern

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .classic:   return "Classic"
        case .executive: return "Executive"
        case .creative:  return "Creative"
        case .tech:      return "Tech"
        case .elegant:   return "Elegant"
        case .modern:    return "Modern"
        }
    }

    var description: String {
        switch self {
        case .classic:   return "Clean & timeless"
        case .executive: return "Dark & prestigious"
        case .creative:  return "Bold & vibrant"
        case .tech:      return "Minimal & precise"
        case .elegant:   return "Soft & refined"
        case .modern:    return "Bold typography"
        }
    }

    var sfSymbol: String {
        switch self {
        case .classic:   return "rectangle.on.rectangle"
        case .executive: return "star.circle.fill"
        case .creative:  return "paintpalette.fill"
        case .tech:      return "cpu"
        case .elegant:   return "sparkles"
        case .modern:    return "bold"
        }
    }

    // Default accent colors per template
    var defaultAccentHex: String {
        switch self {
        case .classic:   return "#1C1C1E"
        case .executive: return "#C9A84C"
        case .creative:  return "#FF6B6B"
        case .tech:      return "#00FF9F"
        case .elegant:   return "#9B72CF"
        case .modern:    return "#007AFF"
        }
    }

    // Background style descriptor
    var backgroundStyle: TemplateBackground {
        switch self {
        case .classic:   return .solidLight
        case .executive: return .solidDark
        case .creative:  return .gradient
        case .tech:      return .darkMono
        case .elegant:   return .softGradient
        case .modern:    return .solidLight
        }
    }
}

// MARK: - TemplateBackground

enum TemplateBackground: Equatable {
    case solidLight
    case solidDark
    case darkMono
    case gradient
    case softGradient
}
