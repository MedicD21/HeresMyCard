import Foundation
import MultipeerConnectivity
import Observation

// MARK: - NearbyShareService
//
// Uses MultipeerConnectivity for peer-to-peer card sharing.
// Works over WiFi or Bluetooth — no internet required.

@Observable
final class NearbyShareService: NSObject {

    // MARK: - State

    var discoveredPeers: [MCPeerID] = []
    var connectedPeers:  [MCPeerID] = []
    var isAdvertising  = false
    var isBrowsing     = false
    var status: ShareStatus = .idle
    var receivedCard: BusinessCard?

    enum ShareStatus: Equatable {
        case idle
        case advertising
        case browsing
        case connecting(String)
        case sending
        case success(String)
        case failure(String)
        case receivedCard(BusinessCard)
    }

    // MARK: - MC Stack

    private let serviceType  = "heresmycard"
    private let peerID: MCPeerID
    private var session:    MCSession!
    private var advertiser: MCNearbyServiceAdvertiser?
    private var browser:    MCNearbyServiceBrowser?

    static let shared = NearbyShareService()

    private override init() {
        let name = UIDevice.current.name
        peerID = MCPeerID(displayName: name)
        super.init()
        resetSession()
    }

    private func resetSession() {
        session = MCSession(peer: peerID, securityIdentity: nil, encryptionPreference: .required)
        session.delegate = self
    }

    // MARK: - Advertise (I want to share my card)

    func startAdvertising(card: BusinessCard) {
        stopAll()
        let info: [String: String] = [
            "name":    card.name,
            "title":   card.title,
            "company": card.company
        ]
        advertiser = MCNearbyServiceAdvertiser(peer: peerID, discoveryInfo: info, serviceType: serviceType)
        advertiser?.delegate = self
        advertiser?.startAdvertisingPeer()
        isAdvertising = true
        status = .advertising
    }

    // MARK: - Browse (I want to receive someone else's card)

    func startBrowsing() {
        stopAll()
        browser = MCNearbyServiceBrowser(peer: peerID, serviceType: serviceType)
        browser?.delegate = self
        browser?.startBrowsingForPeers()
        isBrowsing = true
        status = .browsing
        discoveredPeers = []
    }

    // MARK: - Connect to a discovered peer

    func connect(to peer: MCPeerID) {
        browser?.invitePeer(peer, to: session, withContext: nil, timeout: 30)
        status = .connecting(peer.displayName)
    }

    // MARK: - Send card

    func send(card: BusinessCard, to peers: [MCPeerID]? = nil) {
        let targets = peers ?? session.connectedPeers
        guard !targets.isEmpty else {
            status = .failure("No connected peers")
            return
        }
        guard let data = try? JSONEncoder().encode(card) else { return }
        status = .sending
        do {
            try session.send(data, toPeers: targets, with: .reliable)
            status = .success("Card sent to \(targets.map(\.displayName).joined(separator: ", "))")
        } catch {
            status = .failure(error.localizedDescription)
        }
    }

    // MARK: - Stop

    func stopAll() {
        advertiser?.stopAdvertisingPeer()
        browser?.stopBrowsingForPeers()
        session.disconnect()
        advertiser    = nil
        browser       = nil
        isAdvertising = false
        isBrowsing    = false
        discoveredPeers = []
        connectedPeers  = []
        status = .idle
        resetSession()
    }
}

// MARK: - MCSessionDelegate

extension NearbyShareService: MCSessionDelegate {
    func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        DispatchQueue.main.async {
            switch state {
            case .connected:
                if !self.connectedPeers.contains(peerID) { self.connectedPeers.append(peerID) }
                self.discoveredPeers.removeAll { $0 == peerID }
            case .notConnected:
                self.connectedPeers.removeAll { $0 == peerID }
            default: break
            }
        }
    }

    func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        guard let card = try? JSONDecoder().decode(BusinessCard.self, from: data) else { return }
        DispatchQueue.main.async {
            self.receivedCard = card
            self.status = .receivedCard(card)
        }
    }

    func session(_ session: MCSession, didReceive stream: InputStream,
                 withName streamName: String, fromPeer peerID: MCPeerID) {}
    func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String,
                 fromPeer peerID: MCPeerID, with progress: Progress) {}
    func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String,
                 fromPeer peerID: MCPeerID, at localURL: URL?, withError error: Error?) {}
}

// MARK: - MCNearbyServiceAdvertiserDelegate

extension NearbyShareService: MCNearbyServiceAdvertiserDelegate {
    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID,
                    withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
        // Auto-accept — the card sender controls who sees their card
        invitationHandler(true, session)
    }
    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didNotStartAdvertisingPeer error: Error) {
        DispatchQueue.main.async { self.status = .failure(error.localizedDescription) }
    }
}

// MARK: - MCNearbyServiceBrowserDelegate

extension NearbyShareService: MCNearbyServiceBrowserDelegate {
    func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID,
                 withDiscoveryInfo info: [String: String]?) {
        DispatchQueue.main.async {
            if !self.discoveredPeers.contains(peerID) { self.discoveredPeers.append(peerID) }
        }
    }
    func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {
        DispatchQueue.main.async { self.discoveredPeers.removeAll { $0 == peerID } }
    }
    func browser(_ browser: MCNearbyServiceBrowser, didNotStartBrowsingForPeers error: Error) {
        DispatchQueue.main.async { self.status = .failure(error.localizedDescription) }
    }
}
