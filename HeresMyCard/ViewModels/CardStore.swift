import Foundation
import Observation
import SwiftUI

// MARK: - CardStore

@Observable
final class CardStore {

    // MARK: - State
    var cards:         [BusinessCard]  = []
    var receivedCards: [ReceivedCard]  = []
    var versions:      [UUID: [CardVersion]] = [:]   // card.id → history
    var isLoading:     Bool = false

    var iCloudSyncEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: "iCloudSyncEnabled") }
        set { UserDefaults.standard.set(newValue, forKey: "iCloudSyncEnabled") }
    }

    var unreadReceivedCount: Int { receivedCards.filter(\.isNew).count }

    // MARK: - Paths

    static let appGroupID = "group.com.heresmycard.shared"

    private static func containerURL() -> URL {
        FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: appGroupID
        ) ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    static var fileURL:         URL { containerURL().appendingPathComponent("cards.json") }
    static var receivedFileURL: URL { containerURL().appendingPathComponent("received.json") }
    static var versionsFileURL: URL { containerURL().appendingPathComponent("versions.json") }

    // MARK: - Init

    private let sync = CloudSyncService.shared

    init() {
        load()
        setupCloudObserver()
    }

    // MARK: - CRUD

    func add(_ card: BusinessCard) {
        var c = card; c.updatedAt = Date()
        cards.append(c)
        save()
    }

    func update(_ card: BusinessCard) {
        guard let idx = cards.firstIndex(where: { $0.id == card.id }) else { return }
        // Snapshot old version before overwriting
        snapshotVersion(cards[idx])
        var c = card; c.updatedAt = Date()
        cards[idx] = c
        save()
    }

    func delete(_ card: BusinessCard) {
        cards.removeAll { $0.id == card.id }
        versions.removeValue(forKey: card.id)
        save()
    }

    func delete(at offsets: IndexSet) {
        let ids = offsets.map { cards[$0].id }
        cards.remove(atOffsets: offsets)
        ids.forEach { versions.removeValue(forKey: $0) }
        save()
    }

    func duplicate(_ card: BusinessCard) {
        var copy = card
        copy.id        = UUID()
        copy.name      = card.name.isEmpty ? "Copy" : "\(card.name) (Copy)"
        copy.createdAt = Date()
        copy.updatedAt = Date()
        cards.append(copy)
        save()
    }

    func move(from source: IndexSet, to destination: Int) {
        cards.move(fromOffsets: source, toOffset: destination)
        save()
    }

    // MARK: - Received Cards

    func addReceived(_ card: BusinessCard, source: ReceivedCard.ReceiveSource) {
        let received = ReceivedCard(card: card, source: source, isNew: true)
        receivedCards.insert(received, at: 0)
        saveReceived()
    }

    func markAllReceivedRead() {
        for i in receivedCards.indices { receivedCards[i].isNew = false }
        saveReceived()
    }

    func importReceived(_ received: ReceivedCard) {
        add(received.card)
    }

    func deleteReceived(_ received: ReceivedCard) {
        receivedCards.removeAll { $0.id == received.id }
        saveReceived()
    }

    func deleteReceived(at offsets: IndexSet) {
        receivedCards.remove(atOffsets: offsets)
        saveReceived()
    }

    // MARK: - Versioning

    private let maxVersionsPerCard = 10

    func snapshotVersion(_ card: BusinessCard, label: String = "") {
        let version = CardVersion(cardId: card.id, snapshot: card, label: label)
        var history = versions[card.id] ?? []
        history.insert(version, at: 0)
        if history.count > maxVersionsPerCard { history = Array(history.prefix(maxVersionsPerCard)) }
        versions[card.id] = history
        saveVersions()
    }

    func restoreVersion(_ version: CardVersion) {
        update(version.snapshot)
    }

    func versionsFor(_ card: BusinessCard) -> [CardVersion] {
        versions[card.id] ?? []
    }

    func deleteVersion(_ version: CardVersion) {
        versions[version.cardId]?.removeAll { $0.id == version.id }
        saveVersions()
    }

    // MARK: - iCloud

    func syncFromCloud() {
        guard iCloudSyncEnabled else { return }
        if let remote = sync.pull(localCards: cards) { mergeFromCloud(remote) }
    }

    func pushToCloud() {
        guard iCloudSyncEnabled else { return }
        sync.push(cards: cards)
    }

    private func setupCloudObserver() {
        NotificationCenter.default.addObserver(
            forName: .cloudSyncDidReceiveChanges, object: nil, queue: .main
        ) { [weak self] _ in self?.syncFromCloud() }
    }

    private func mergeFromCloud(_ remote: [BusinessCard]) {
        let localLogoMap = Dictionary(uniqueKeysWithValues:
            cards.compactMap { c in c.logoData.map { (c.id, $0) } }
        )
        var merged = remote
        for i in merged.indices { merged[i].logoData = localLogoMap[merged[i].id] }

        let remoteIDs  = Set(merged.map(\.id))
        let timestamps = Dictionary(uniqueKeysWithValues: cards.map { ($0.id, $0.updatedAt) })
        var final = cards

        for card in merged where !Set(cards.map(\.id)).contains(card.id) { final.append(card) }
        for i in final.indices {
            guard let rem = merged.first(where: { $0.id == final[i].id }),
                  let ts = timestamps[final[i].id], rem.updatedAt > ts else { continue }
            var updated = rem; updated.logoData = final[i].logoData
            final[i] = updated
        }
        if !merged.isEmpty { final = final.filter { remoteIDs.contains($0.id) } }
        cards = final.sorted { $0.createdAt < $1.createdAt }
        saveLocally()
    }

    // MARK: - Persistence

    private func save() {
        saveLocally()
        saveVersions()
        if iCloudSyncEnabled { sync.push(cards: cards) }
    }

    private func saveLocally() {
        write(cards, to: Self.fileURL)
    }

    private func saveReceived() {
        write(receivedCards, to: Self.receivedFileURL)
    }

    private func saveVersions() {
        // Flatten to array for Codable
        let flat: [CardVersion] = versions.values.flatMap { $0 }
        write(flat, to: Self.versionsFileURL)
    }

    private func write<T: Encodable>(_ value: T, to url: URL) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        try? data.write(to: url, options: .atomic)
    }

    private func read<T: Decodable>(_ type: T.Type, from url: URL) -> T? {
        guard FileManager.default.fileExists(atPath: url.path),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    private func load() {
        // My cards
        if iCloudSyncEnabled, let remote = sync.pull(localCards: []) {
            cards = remote
            saveLocally()
        } else {
            cards = read([BusinessCard].self, from: Self.fileURL) ?? {
                let sample = [BusinessCard.sample]
                write(sample, to: Self.fileURL)
                return sample
            }()
        }

        // Received cards
        receivedCards = read([ReceivedCard].self, from: Self.receivedFileURL) ?? []

        // Versions
        let flat = read([CardVersion].self, from: Self.versionsFileURL) ?? []
        var dict: [UUID: [CardVersion]] = [:]
        for v in flat { dict[v.cardId, default: []].append(v) }
        versions = dict
    }
}
