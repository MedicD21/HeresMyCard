import Foundation

// MARK: - ClipCard
// Minimal card model for the App Clip. Decoded from URL query parameters.

struct ClipCard: Identifiable {
    let id        = UUID()
    var name:     String
    var title:    String
    var company:  String
    var email:    String
    var phone:    String
    var website:  String
    var colorHex: String

    // MARK: - URL Parsing
    // Expected: https://heresmycard.app/clip?name=…&title=…&company=…&email=…&phone=…&website=…&color=…

    init(from url: URL) {
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?
            .queryItems ?? []
        func q(_ key: String) -> String {
            items.first(where: { $0.name == key })?.value ?? ""
        }
        name     = q("name")
        title    = q("title")
        company  = q("company")
        email    = q("email")
        phone    = q("phone")
        website  = q("website")
        colorHex = q("color").isEmpty ? "6C47FF" : q("color")
    }

    // Fallback preview card
    static var preview: ClipCard {
        var c = ClipCard(from: URL(string: "https://heresmycard.app/clip")!)
        c.name     = "Jane Smith"
        c.title    = "Product Designer"
        c.company  = "Acme Corp"
        c.email    = "jane@acme.com"
        c.phone    = "+1 555 234 5678"
        c.website  = "acme.com"
        return c
    }

    // vCard for save-to-contacts
    var vCardString: String {
        var lines = ["BEGIN:VCARD", "VERSION:3.0"]
        if !name.isEmpty    { lines.append("FN:\(name)") }
        if !title.isEmpty   { lines.append("TITLE:\(title)") }
        if !company.isEmpty { lines.append("ORG:\(company)") }
        if !email.isEmpty   { lines.append("EMAIL:\(email)") }
        if !phone.isEmpty   { lines.append("TEL:\(phone)") }
        if !website.isEmpty { lines.append("URL:\(website)") }
        lines.append("END:VCARD")
        return lines.joined(separator: "\r\n")
    }
}
