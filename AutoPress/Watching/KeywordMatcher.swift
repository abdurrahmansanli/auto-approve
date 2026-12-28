import Foundation

/// Ignores case and accents. Buttons whose whole label is the keyword win over partial matches.
struct KeywordMatcher {

    private let keyword: String
    private let matchesWholeLabel: Bool

    init(keyword: String, matchesWholeLabel: Bool) {
        self.keyword = Self.normalized(keyword)
        self.matchesWholeLabel = matchesWholeLabel
    }

    func matches<Element>(in buttons: [FoundButton<Element>]) -> [FoundButton<Element>] {
        guard !keyword.isEmpty else {
            return []
        }

        let wholeLabelMatches = buttons.filter { button in
            button.labels.contains { Self.normalized($0) == keyword }
        }

        if matchesWholeLabel || !wholeLabelMatches.isEmpty {
            return wholeLabelMatches
        }

        return buttons.filter { button in
            button.labels.contains { Self.normalized($0).contains(keyword) }
        }
    }

    private static func normalized(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .replacingOccurrences(of: "ı", with: "i")
    }
}
