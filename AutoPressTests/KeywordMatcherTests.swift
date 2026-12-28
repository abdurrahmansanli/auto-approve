import XCTest

final class KeywordMatcherTests: XCTestCase {

    func testMatchesPartOfLabelIgnoringCase() {
        XCTAssertEqual(matchedElements("allow", ["Cancel", "Always Allow"]), [1])
    }

    func testPrefersWholeLabelOverPartialMatch() {
        XCTAssertEqual(matchedElements("Add", ["Add to Favorites", "Add"]), [1])
    }

    func testWholeLabelOnlyIgnoresPartialMatch() {
        XCTAssertEqual(matchedElements("OK", ["Book"], matchesWholeLabel: true), [])
    }

    func testMatchesTurkishLetters() {
        XCTAssertEqual(matchedElements("izin ver", ["İzin Ver"]), [0])
        XCTAssertEqual(matchedElements("ISINMA", ["ısınma"]), [0])
    }

    func testMatchesSymbolKeyword() {
        XCTAssertEqual(matchedElements("+", ["-", "+"]), [1])
    }

    func testBlankKeywordMatchesNothing() {
        XCTAssertEqual(matchedElements("  ", ["Add"]), [])
    }

    private func matchedElements(
        _ keyword: String,
        _ labels: [String],
        matchesWholeLabel: Bool = false
    ) -> [Int] {
        let buttons = labels.enumerated().map { index, label in
            FoundButton(element: index, labels: [label], isEnabled: true)
        }

        return KeywordMatcher(keyword: keyword, matchesWholeLabel: matchesWholeLabel)
            .matches(in: buttons)
            .map(\.element)
    }
}
