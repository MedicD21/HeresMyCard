import Foundation
import SwiftUI

// MARK: - BusinessCard

struct BusinessCard: Identifiable, Codable, Equatable, Hashable {
    var id: UUID = UUID()
    var name: String = ""
    var title: String = ""
    var company: String = ""
    var email: String = ""
    var phone: String = ""
    var website: String = ""
    var address: String = ""
    var linkedIn: String = ""
    var twitter: String = ""
    var instagram: String = ""
    var github: String = ""
    var customFields: [CustomField] = []
    var template: CardTemplate = .classic
    var accentColorHex: String = "#007AFF"
    var logoData: Data?
    var logoScale: Double = 1.0
    var logoOffsetX: Double = 0
    var logoOffsetY: Double = 0
    var createdAt: Date = Date()
    var updatedAt: Date = Date()

    // MARK: - Derived

    var accentColor: Color {
        Color(hex: accentColorHex) ?? .blue
    }

    var hasLogo: Bool { logoData != nil }

    var displayName: String {
        name.isEmpty ? "Untitled Card" : name
    }

    var isEmpty: Bool {
        name.isEmpty && title.isEmpty && company.isEmpty &&
        email.isEmpty && phone.isEmpty && website.isEmpty
    }

    // MARK: - vCard 3.0

    var vCardString: String {
        var lines: [String] = [
            "BEGIN:VCARD",
            "VERSION:3.0"
        ]

        if !name.isEmpty {
            let parts = name.split(separator: " ", maxSplits: 1)
            let first = parts.first.map(String.init) ?? ""
            let last = parts.count > 1 ? String(parts[1]) : ""
            lines.append("N:\(last);\(first);;;")
            lines.append("FN:\(name)")
        }

        if !title.isEmpty   { lines.append("TITLE:\(title)") }
        if !company.isEmpty { lines.append("ORG:\(company)") }
        if !phone.isEmpty   { lines.append("TEL;TYPE=WORK,VOICE:\(phone)") }
        if !email.isEmpty   { lines.append("EMAIL;TYPE=INTERNET,WORK:\(email)") }
        if !website.isEmpty { lines.append("URL:\(website)") }
        if !address.isEmpty { lines.append("ADR;TYPE=WORK:;;\(address);;;;") }

        if !linkedIn.isEmpty  { lines.append("X-SOCIALPROFILE;TYPE=linkedin:\(linkedIn)") }
        if !twitter.isEmpty   { lines.append("X-SOCIALPROFILE;TYPE=twitter:\(twitter)") }
        if !instagram.isEmpty { lines.append("X-SOCIALPROFILE;TYPE=instagram:\(instagram)") }
        if !github.isEmpty    { lines.append("X-SOCIALPROFILE;TYPE=github:\(github)") }

        for field in customFields where !field.value.isEmpty {
            lines.append("X-CUSTOM;\(field.label.uppercased().replacing(" ", with: "-")):\(field.value)")
        }

        lines.append("END:VCARD")
        return lines.joined(separator: "\n")
    }

    // MARK: - Sample

    static let sample = BusinessCard(
        name: "Alex Morgan",
        title: "Senior Product Designer",
        company: "Apex Studios",
        email: "alex@apexstudios.com",
        phone: "+1 (555) 012-3456",
        website: "apexstudios.com",
        address: "123 Design Ave, San Francisco, CA",
        linkedIn: "alexmorgan",
        twitter: "@alexmorgan",
        template: .executive,
        accentColorHex: "#6C47FF"
    )

    static let samples: [BusinessCard] = [
        BusinessCard(name: "Alex Morgan", title: "Senior Designer", company: "Apex Studios",
                     email: "alex@apex.com", phone: "+1 555 0100", template: .executive,
                     accentColorHex: "#6C47FF"),
        BusinessCard(name: "Jordan Lee", title: "Lead Engineer", company: "NovaTech",
                     email: "jordan@novatech.io", phone: "+1 555 0200", template: .tech,
                     accentColorHex: "#00FF9F"),
        BusinessCard(name: "Casey Park", title: "Creative Director", company: "Luminary",
                     email: "casey@luminary.co", phone: "+1 555 0300", template: .creative,
                     accentColorHex: "#FF6B6B")
    ]
}

// MARK: - Color Hex Extension

extension Color {
    init?(hex: String) {
        var hex = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if hex.hasPrefix("#") { hex.removeFirst() }
        guard hex.count == 6, let value = UInt64(hex, radix: 16) else { return nil }
        let r = Double((value >> 16) & 0xFF) / 255
        let g = Double((value >> 8) & 0xFF) / 255
        let b = Double(value & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }

    var hexString: String {
        let resolved = self.resolve(in: EnvironmentValues())
        let r = Int(resolved.red * 255)
        let g = Int(resolved.green * 255)
        let b = Int(resolved.blue * 255)
        return String(format: "#%02X%02X%02X", r, g, b)
    }
}

extension String {
    func replacing(_ target: String, with replacement: String) -> String {
        self.replacingOccurrences(of: target, with: replacement)
    }
}
