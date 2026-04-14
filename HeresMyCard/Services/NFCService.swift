import Foundation
import CoreNFC
import Observation

// MARK: - NFCService

@Observable
final class NFCService: NSObject {
    var isScanning: Bool = false
    var statusMessage: String = ""
    var result: NFCResult = .idle

    private var session: NFCNDEFReaderSession?
    private var pendingMessage: NFCNDEFMessage?
    private var onRead: ((BusinessCard?) -> Void)?

    enum NFCResult: Equatable {
        case idle
        case success(String)
        case failure(String)
    }

    // MARK: - Write Card

    func writeCard(_ card: BusinessCard) {
        guard NFCNDEFReaderSession.readingAvailable else {
            result = .failure("NFC is not available on this device.")
            return
        }

        // Build NDEF message with vCard payload
                guard let vCardData = card.vCardString.data(using: .utf8) else {
            result = .failure("Failed to encode card data.")
            return
        }

                let payload = NFCNDEFPayload(
                        format: .media,
                        type: "text/vcard".data(using: .utf8)!,
                        identifier: Data(),
                        payload: vCardData
                )

        pendingMessage = NFCNDEFMessage(records: [payload])
        result = .idle

        session = NFCNDEFReaderSession(delegate: self, queue: .main, invalidateAfterFirstRead: false)
        session?.alertMessage = "Hold your iPhone near an NFC tag to write your card."
        session?.begin()
        isScanning = true
    }

    // MARK: - Read Card

    func readCard(completion: @escaping (BusinessCard?) -> Void) {
        guard NFCNDEFReaderSession.readingAvailable else {
            completion(nil)
            return
        }
        pendingMessage = nil
        onRead = completion
        result = .idle

        session = NFCNDEFReaderSession(delegate: self, queue: .main, invalidateAfterFirstRead: true)
        session?.alertMessage = "Hold your iPhone near a HeresMyCard NFC tag."
        session?.begin()
        isScanning = true
    }

    func cancel() {
        session?.invalidate()
        isScanning = false
    }

    // MARK: - Parse vCard from NDEF

    private func parseVCard(_ string: String) -> BusinessCard? {
        guard string.contains("BEGIN:VCARD") else { return nil }
        var card = BusinessCard()

        let lines = string.components(separatedBy: .newlines)
        for line in lines {
            let parts = line.split(separator: ":", maxSplits: 1)
            guard parts.count == 2 else { continue }
            let key   = String(parts[0]).uppercased()
            let value = String(parts[1]).trimmingCharacters(in: .whitespaces)

            switch true {
            case key == "FN":                        card.name = value
            case key == "TITLE":                     card.title = value
            case key.hasPrefix("ORG"):               card.company = value
            case key.hasPrefix("TEL"):               card.phone = value
            case key.hasPrefix("EMAIL"):             card.email = value
            case key == "URL":                       card.website = value
            case key.hasPrefix("ADR"):               card.address = value
            case key.contains("LINKEDIN"):           card.linkedIn = value
            case key.contains("TWITTER"):            card.twitter = value
            case key.contains("INSTAGRAM"):          card.instagram = value
            case key.contains("GITHUB"):             card.github = value
            case key.hasPrefix("X-CUSTOM"):
                let label = key
                    .components(separatedBy: ";").last?
                    .replacing("X-CUSTOM-", with: "")
                    .replacing("-", with: " ")
                    .capitalized ?? "Custom"
                card.customFields.append(CustomField(label: label, value: value))
            default: break
            }
        }
        return card.isEmpty ? nil : card
    }
}

// MARK: - NFCNDEFReaderSessionDelegate

extension NFCService: NFCNDEFReaderSessionDelegate {

    func readerSessionDidBecomeActive(_ session: NFCNDEFReaderSession) {
        DispatchQueue.main.async { self.isScanning = true }
    }

    func readerSession(_ session: NFCNDEFReaderSession, didInvalidateWithError error: Error) {
        DispatchQueue.main.async {
            self.isScanning = false
            let nfcError = error as? NFCReaderError
            if nfcError?.code == .readerSessionInvalidationErrorUserCanceled ||
               nfcError?.code == .readerSessionInvalidationErrorFirstNDEFTagRead {
                return
            }
            self.result = .failure(error.localizedDescription)
        }
    }

    func readerSession(_ session: NFCNDEFReaderSession, didDetectNDEFs messages: [NFCNDEFMessage]) {
        // Used for read mode when not connecting to tags directly
        guard let record = messages.first?.records.first else { return }
        if let text = String(data: record.payload, encoding: .utf8) {
            let card = parseVCard(text)
            DispatchQueue.main.async {
                self.onRead?(card)
                self.onRead = nil
                self.isScanning = false
            }
        }
    }

    func readerSession(_ session: NFCNDEFReaderSession, didDetect tags: [NFCNDEFTag]) {
        guard let tag = tags.first else { return }

        session.connect(to: tag) { [weak self] error in
            guard let self else { return }
            if let error {
                session.invalidate(errorMessage: "Connection failed: \(error.localizedDescription)")
                return
            }

            tag.queryNDEFStatus { status, capacity, error in
                guard error == nil else {
                    session.invalidate(errorMessage: "Unable to query NFC tag.")
                    return
                }

                // WRITE MODE
                if let message = self.pendingMessage {
                    switch status {
                    case .notSupported:
                        session.invalidate(errorMessage: "This NFC tag is not NDEF compatible.")
                    case .readOnly:
                        session.invalidate(errorMessage: "This NFC tag is read-only.")
                    case .readWrite:
                        tag.writeNDEF(message) { error in
                            DispatchQueue.main.async {
                                self.isScanning = false
                                if let error {
                                    session.invalidate(errorMessage: "Write failed.")
                                    self.result = .failure(error.localizedDescription)
                                } else {
                                    session.alertMessage = "Card written successfully!"
                                    session.invalidate()
                                    self.result = .success("Card written to NFC tag.")
                                }
                            }
                        }
                    @unknown default:
                        session.invalidate(errorMessage: "Unknown tag status.")
                    }
                }
                // READ MODE
                else {
                    tag.readNDEF { message, error in
                        guard let record = message?.records.first else {
                            session.invalidate(errorMessage: "No card data found on tag.")
                            return
                        }
                        let payload = record.payload
                        // Skip BOM/language prefix for text records
                        let skip = record.typeNameFormat == .nfcWellKnown ? 1 + Int(payload.first ?? 0) : 0
                        let text = String(data: payload.dropFirst(skip), encoding: .utf8) ?? ""
                        let card = self.parseVCard(text)
                        DispatchQueue.main.async {
                            session.alertMessage = card != nil ? "Card received!" : "Data read."
                            session.invalidate()
                            self.onRead?(card)
                            self.onRead = nil
                            self.isScanning = false
                            self.result = card != nil ? .success("Card received.") : .failure("No card data found.")
                        }
                    }
                }
            }
        }
    }
}
