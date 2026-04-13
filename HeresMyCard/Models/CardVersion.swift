import Foundation

// MARK: - CardVersion

struct CardVersion: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var cardId: UUID
    var snapshot: BusinessCard
    var savedAt: Date = Date()
    var label: String = ""          // e.g. "Before job change"

    var autoLabel: String {
        let fmt = DateFormatter()
        fmt.dateStyle = .medium
        fmt.timeStyle = .short
        return fmt.string(from: savedAt)
    }
}
