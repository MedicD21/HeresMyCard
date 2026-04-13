import Foundation

// MARK: - CustomField

struct CustomField: Identifiable, Codable, Equatable, Hashable {
    var id: UUID = UUID()
    var label: String = ""
    var value: String = ""
    var icon: String = "text.alignleft"
    var fieldType: FieldType = .text

    enum FieldType: String, Codable, CaseIterable, Identifiable {
        case text, phone, email, url, date, note

        var id: String { rawValue }

        var displayName: String {
            switch self {
            case .text:  return "Text"
            case .phone: return "Phone"
            case .email: return "Email"
            case .url:   return "URL"
            case .date:  return "Date"
            case .note:  return "Note"
            }
        }

        var sfSymbol: String {
            switch self {
            case .text:  return "text.alignleft"
            case .phone: return "phone"
            case .email: return "envelope"
            case .url:   return "link"
            case .date:  return "calendar"
            case .note:  return "note.text"
            }
        }

        var keyboardType: UIKeyboardType {
            switch self {
            case .phone: return .phonePad
            case .email: return .emailAddress
            case .url:   return .URL
            default:     return .default
            }
        }
    }

    // MARK: - Presets

    static let presets: [CustomField] = [
        CustomField(label: "Fax", icon: "printer", fieldType: .phone),
        CustomField(label: "Skype", icon: "video", fieldType: .text),
        CustomField(label: "WhatsApp", icon: "message", fieldType: .phone),
        CustomField(label: "YouTube", icon: "play.rectangle", fieldType: .url),
        CustomField(label: "TikTok", icon: "music.note", fieldType: .url),
        CustomField(label: "Calendly", icon: "calendar.badge.plus", fieldType: .url),
        CustomField(label: "Portfolio", icon: "briefcase", fieldType: .url),
        CustomField(label: "Pronouns", icon: "person", fieldType: .text),
        CustomField(label: "Department", icon: "building.2", fieldType: .text),
        CustomField(label: "Note", icon: "note.text", fieldType: .note)
    ]
}

import UIKit
