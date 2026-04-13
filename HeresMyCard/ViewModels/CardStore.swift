import Foundation
import Observation
import SwiftUI

// MARK: - CardStore

@Observable
final class CardStore {
    var cards: [BusinessCard] = []
    var isLoading: Bool = false
    var iCloudSyncEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: "iCloudSyncEnabled") }
        set { UserDefaults.standard.set(newValue, forKey: "iCloudSyncEnabled") }
    }

    private let sync = CloudSyncService.shared

    // MARK: - File URL (App Group → Documents fallback)
    //
    // Uses a shared App Group container so the Widget extension can read cards.json.
    // Falls back to Documents if App Group isn't configured (e.g. Simulator without entitlements).

    static let appGroupID = "group.com.heresmycard.shared"

    static let fileURL: URL = {
        if let container = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: appGroupID
        ) {
            return container.appendingPathComponent("cards.json")
        }
        // Fallback
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("cards.json")
    }()

    init() {
        load()
        setupCloudObserver()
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

    // MARK: - iCloud

    /// Manually trigger an iCloud sync pull
    func syncFromCloud() {
        guard iCloudSyncEnabled else { return }
        if let remote = sync.pull(localCards: cards) {
            mergeFromCloud(remote)
        }
    }

    /// Force push current cards to iCloud
    func pushToCloud() {
        guard iCloudSyncEnabled else { return }
        sync.push(cards: cards)
    }

    private func setupCloudObserver() {
        NotificationCenter.default.addObserver(
            forName: .cloudSyncDidReceiveChanges,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.syncFromCloud()
        }
    }

    /// Merge remote cards with local: remote wins for metadata, local wins for logos.
    private func mergeFromCloud(_ remote: [BusinessCard]) {
        var merged = remote

        // Re-attach logos from local versions
        let localLogoMap = Dictionary(uniqueKeysWithValues:
            cards.compactMap { c in c.logoData.map { (c.id, $0) } }
        )
        for i in merged.indices {
            merged[i].logoData = localLogoMap[merged[i].id]
        }

        // Only update if actually different (avoid unnecessary redraws)
        let remoteIDs  = Set(merged.map(\.id))
        let localIDs   = Set(cards.map(\.id))
        let timestamps = Dictionary(uniqueKeysWithValues: cards.map { ($0.id, $0.updatedAt) })

        var final = cards

        // Add new remote cards
        for card in merged where !localIDs.contains(card.id) {
            final.append(card)
        }

        // Update existing cards if remote is newer
        for i in final.indices {
            guard let remote = merged.first(where: { $0.id == final[i].id }),
                  let localTs = timestamps[final[i].id],
                  remote.updatedAt > localTs else { continue }
            var updated = remote
            updated.logoData = final[i].logoData // keep local logo
            final[i] = updated
        }

        // Remove cards deleted remotely (not in remote set)
        // Only if remote has more than 0 cards (avoid wiping on first sync)
        if !merged.isEmpty {
            final = final.filter { remoteIDs.contains($0.id) }
        }

        cards = final.sorted { $0.createdAt < $1.createdAt }
        saveLocally()
    }

    // MARK: - Persistence

    private func save() {
        saveLocally()
        if iCloudSyncEnabled {
            sync.push(cards: cards)
        }
    }

    private func saveLocally() {
        do {
            let data = try JSONEncoder().encode(cards)
            try data.write(to: Self.fileURL, options: .atomic)
        } catch {
            print("[CardStore] Save error: \(error)")
        }
    }

    private func load() {
        // Try iCloud first if enabled
        if iCloudSyncEnabled,
           let remote = sync.pull(localCards: []) {
            cards = remote
            saveLocally()
            return
        }

        guard FileManager.default.fileExists(atPath: Self.fileURL.path) else {
            cards = [BusinessCard.sample]
            save()
            return
        }
        do {
            let data = try Data(contentsOf: Self.fileURL)
            cards = try JSONDecoder().decode([BusinessCard].self, from: data)
        } catch {
            print("[CardStore] Load error: \(error)")
            cards = [BusinessCard.sample]
        }
    }
}
