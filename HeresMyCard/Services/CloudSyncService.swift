import Foundation
import Observation

// MARK: - CloudSyncService
//
// Syncs the card store via NSUbiquitousKeyValueStore (iCloud Key-Value Store).
// - Card metadata is serialized as JSON and stored under one key.
// - Logo images are stored separately in the local App Group container, keyed by card UUID.
//   Logos are NOT synced to iCloud to avoid hitting the 1 MB per-key limit.
//
// Requires in entitlements: com.apple.developer.ubiquity-kvstore-identifier
// Requires iCloud Key-Value capability in Xcode project.

@Observable
final class CloudSyncService {
    var isSyncing = false
    var lastSyncDate: Date?
    var syncError: String?
    var isAvailable: Bool

    // Cards without logo data (stripped for KV store size)
    private let kvsKey = "heresmycard.cards.v1"
    private let kvStore = NSUbiquitousKeyValueStore.default

    static let shared = CloudSyncService()

    private init() {
        isAvailable = FileManager.default.ubiquityIdentityToken != nil
        setupObserver()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Observer

    private func setupObserver() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(kvStoreDidChange(_:)),
            name: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
            object: kvStore
        )
        kvStore.synchronize()
    }

    @objc private func kvStoreDidChange(_ notification: Notification) {
        guard
            let info = notification.userInfo,
            let changedKeys = info[NSUbiquitousKeyValueStoreChangedKeysKey] as? [String],
            changedKeys.contains(kvsKey)
        else { return }

        DispatchQueue.main.async {
            self.lastSyncDate = Date()
            NotificationCenter.default.post(name: .cloudSyncDidReceiveChanges, object: nil)
        }
    }

    // MARK: - Write

    /// Push cards to iCloud KV Store (strips logos to stay within size limits).
    func push(cards: [BusinessCard]) {
        guard isAvailable else { return }
        isSyncing = true
        defer { isSyncing = false }

        // Strip logo data before syncing — logos live locally only
        let stripped = cards.map { card -> BusinessCard in
            var c = card
            c.logoData = nil
            return c
        }

        do {
            let data = try JSONEncoder().encode(stripped)
            kvStore.set(data, forKey: kvsKey)
            kvStore.synchronize()
            lastSyncDate = Date()
            syncError = nil
        } catch {
            syncError = error.localizedDescription
        }
    }

    // MARK: - Read

    /// Pull cards from iCloud KV Store and merge with local logo data.
    func pull(localCards: [BusinessCard]) -> [BusinessCard]? {
        guard isAvailable,
              let data = kvStore.data(forKey: kvsKey) else { return nil }

        do {
            var remoteCards = try JSONDecoder().decode([BusinessCard].self, from: data)

            // Re-attach any logos we have locally for matching card IDs
            let logoMap = Dictionary(uniqueKeysWithValues:
                localCards.compactMap { c in c.logoData.map { (c.id, $0) } }
            )
            for i in remoteCards.indices {
                if let logo = logoMap[remoteCards[i].id] {
                    remoteCards[i].logoData = logo
                }
            }
            return remoteCards
        } catch {
            syncError = error.localizedDescription
            return nil
        }
    }

    // MARK: - Force Sync

    func forceSync() {
        kvStore.synchronize()
        lastSyncDate = Date()
    }
}

// MARK: - Notification Name

extension Notification.Name {
    static let cloudSyncDidReceiveChanges = Notification.Name("CloudSyncDidReceiveChanges")
}
