import Foundation
import Vision
import UIKit

// MARK: - CardScannerService
//
// Uses Vision framework to OCR a physical business card image,
// then heuristically parses name, title, company, email, phone, website.

final class CardScannerService {

    static let shared = CardScannerService()
    private init() {}

    // MARK: - Parse image → BusinessCard

    func parseCard(from image: UIImage) async -> BusinessCard {
        guard let cgImage = image.cgImage else { return BusinessCard() }

        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.recognitionLanguages = ["en-US"]
        request.usesLanguageCorrection = true

        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        try? handler.perform([request])

        let lines = (request.results ?? [])
            .compactMap { $0.topCandidates(1).first?.string }
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        return buildCard(from: lines)
    }

    // MARK: - Heuristic Parser

    private func buildCard(from lines: [String]) -> BusinessCard {
        var card = BusinessCard()
        var usedIndices = Set<Int>()

        // --- Email ---
        let emailRegex = /[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}/
        for (i, line) in lines.enumerated() {
            if let match = line.firstMatch(of: emailRegex) {
                card.email = String(match.output)
                usedIndices.insert(i)
                break
            }
        }

        // --- Phone ---
        let phoneRegex = /(\+?[\d\s\-().]{7,20})/
        for (i, line) in lines.enumerated() where !usedIndices.contains(i) {
            let cleaned = line.filter { $0.isNumber }
            if cleaned.count >= 7 && cleaned.count <= 15,
               let match = line.firstMatch(of: phoneRegex) {
                card.phone = String(match.output.0).trimmingCharacters(in: .whitespaces)
                usedIndices.insert(i)
                break
            }
        }

        // --- Website ---
        let urlRegex = /((?:www\.)|(?:https?:\/\/))[^\s]+/
        for (i, line) in lines.enumerated() where !usedIndices.contains(i) {
            if let match = line.firstMatch(of: urlRegex) {
                var url = String(match.output.0)
                if !url.hasPrefix("http") { url = "https://" + url }
                card.website = url
                usedIndices.insert(i)
                break
            }
        }

        // --- LinkedIn ---
        for (i, line) in lines.enumerated() where !usedIndices.contains(i) {
            let lower = line.lowercased()
            if lower.contains("linkedin.com/in/") || lower.hasPrefix("in/") {
                card.linkedIn = line.components(separatedBy: "/").last ?? line
                usedIndices.insert(i)
                break
            }
        }

        // --- Remaining lines: Name / Title / Company heuristics ---
        let remaining = lines.enumerated().filter { !usedIndices.contains($0.offset) }.map(\.element)

        for line in remaining {
            // Title keywords
            let titleKeywords = ["director", "manager", "engineer", "designer", "developer",
                                 "analyst", "consultant", "officer", "president", "vp",
                                 "lead", "head of", "founder", "ceo", "cto", "coo", "cmo",
                                 "executive", "specialist", "associate", "coordinator"]
            let lower = line.lowercased()

            if card.title.isEmpty && titleKeywords.contains(where: { lower.contains($0) }) {
                card.title = line
                continue
            }

            // Company: ALL CAPS short line or contains Inc/LLC/Ltd/Co
            let companyKeywords = ["inc", "llc", "ltd", "corp", "co.", "group", "studio",
                                   "agency", "solutions", "services", "technologies", "tech"]
            if card.company.isEmpty &&
               (line == line.uppercased() && line.count > 2 ||
                companyKeywords.contains(where: { lower.contains($0) })) {
                card.company = line
                continue
            }

            // Name: proper-cased words, 2–4 tokens, not a title/company
            let tokens = line.split(separator: " ").map(String.init)
            let isProperName = tokens.count >= 2 && tokens.count <= 4 &&
                tokens.allSatisfy { $0.first?.isUppercase == true && $0.filter(\.isLetter).count >= 2 }
            if card.name.isEmpty && isProperName {
                card.name = line
            }
        }

        return card
    }
}
