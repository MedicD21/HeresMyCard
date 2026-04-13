import ActivityKit
import SwiftUI

// MARK: - CardShareActivity
//
// Live Activity shown in Dynamic Island and on the Lock Screen during NFC writes.

struct CardShareActivityAttributes: ActivityAttributes {

    // Static data set when the activity starts
    struct ContentState: Codable, Hashable {
        var statusMessage: String
        var isComplete: Bool
        var isError: Bool
    }

    var cardName: String
    var cardAccentHex: String
}

// MARK: - Live Activity Service

@Observable
final class LiveActivityService {

    static let shared = LiveActivityService()
    private init() {}

    private var activity: Activity<CardShareActivityAttributes>?

    var isSupported: Bool {
        ActivityAuthorizationInfo().areActivitiesEnabled
    }

    // MARK: - Start

    func startNFCActivity(for card: BusinessCard) {
        guard isSupported else { return }

        let attrs = CardShareActivityAttributes(
            cardName:      card.displayName,
            cardAccentHex: card.accentColorHex
        )
        let state = CardShareActivityAttributes.ContentState(
            statusMessage: "Hold near NFC tag…",
            isComplete: false,
            isError:    false
        )

        do {
            activity = try Activity.request(
                attributes: attrs,
                content: .init(state: state, staleDate: Date().addingTimeInterval(60)),
                pushType: nil
            )
        } catch {
            print("[LiveActivity] Start error: \(error)")
        }
    }

    // MARK: - Update

    func updateStatus(_ message: String, complete: Bool = false, error: Bool = false) {
        let state = CardShareActivityAttributes.ContentState(
            statusMessage: message,
            isComplete: complete,
            isError:    error
        )
        Task {
            await activity?.update(.init(state: state, staleDate: Date().addingTimeInterval(30)))
        }
    }

    // MARK: - End

    func end(message: String = "Done") {
        let state = CardShareActivityAttributes.ContentState(
            statusMessage: message,
            isComplete: true,
            isError:    false
        )
        Task {
            await activity?.end(.init(state: state, staleDate: nil), dismissalPolicy: .after(.now + 3))
            activity = nil
        }
    }
}
