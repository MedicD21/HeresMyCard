import Foundation
import Observation
import SwiftUI

// MARK: - CardStore

@Observable
final class CardStore {
    var cards: [BusinessCard] = []
    var isLoading: Bool = false

    private let fileURL: URL = {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("cards.json")
    }()

    init() {
        load()
    }

    // MARK: - CRUD

    func add(_ card: BusinessCard) {
        var c = card
        c.updatedAt = Date()
        cards.append(c)
        save()
    }

    func update(_ card: BusinessCard) {
        guard let idx = cards.firstIndex(where: { $0.id == card.id }) else { return }
        var c = card
        c.updatedAt = Date()
        cards[idx] = c
        save()
    }

    func delete(_ card: BusinessCard) {
        cards.removeAll { $0.id == card.id }
        save()
    }

    func delete(at offsets: IndexSet) {
        cards.remove(atOffsets: offsets)
        save()
    }

    func duplicate(_ card: BusinessCard) {
        var copy = card
        copy.id = UUID()
        copy.name = card.name.isEmpty ? "Copy" : "\(card.name) (Copy)"
        copy.createdAt = Date()
        copy.updatedAt = Date()
        cards.append(copy)
        save()
    }

    func move(from source: IndexSet, to destination: Int) {
        cards.move(fromOffsets: source, toOffset: destination)
        save()
    }

    // MARK: - Persistence

    private func save() {
        do {
            let data = try JSONEncoder().encode(cards)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            print("[CardStore] Save error: \(error)")
        }
    }

    private func load() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            // Seed with a sample on first launch
            cards = [BusinessCard.sample]
            save()
            return
        }
        do {
            let data = try Data(contentsOf: fileURL)
            cards = try JSONDecoder().decode([BusinessCard].self, from: data)
        } catch {
            print("[CardStore] Load error: \(error)")
            cards = [BusinessCard.sample]
        }
    }
}
