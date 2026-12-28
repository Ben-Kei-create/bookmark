import Foundation
import UIKit

struct URLValidator {
    private static let blockedSchemes: Set<String> = ["javascript", "data", "file", "about"]

    static func sanitizedInput(_ string: String) -> String {
        string
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\u{00a0}", with: "")
    }

    static func isValidURL(_ string: String) -> Bool {
        let trimmed = sanitizedInput(string)
        guard !trimmed.isEmpty, !trimmed.contains(where: { $0.isWhitespace }) else { return false }

        let candidate = normalizeURL(trimmed)
        guard let components = URLComponents(string: candidate),
              let scheme = components.scheme?.lowercased(),
              scheme == "http" || scheme == "https",
              !blockedSchemes.contains(scheme),
              let host = components.host?.trimmingCharacters(in: .whitespacesAndNewlines),
              !host.isEmpty
        else { return false }

        if host == "localhost" { return true }
        return host.contains(".")
    }

    static func normalizeURL(_ string: String) -> String {
        let trimmed = sanitizedInput(string)
        let lower = trimmed.lowercased()
        if lower.hasPrefix("http://") || lower.hasPrefix("https://") {
            return trimmed
        }
        return "https://" + trimmed
    }

    static func extractDomain(from urlString: String) -> String {
        let normalized = normalizeURL(urlString)
        guard let host = URL(string: normalized)?.host else { return urlString }
        return host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
    }
}

struct ClipboardService {
    static func copyToClipboard(_ text: String) {
        UIPasteboard.general.string = text
    }

    static func getFromClipboard() -> String? {
        UIPasteboard.general.string
    }
}
