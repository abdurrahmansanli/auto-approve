import XCTest

final class WatchRuleGroupTests: XCTestCase {

    private let claude = WatchedApplication(bundleIdentifier: "test.claude", name: "Claude")
    private let chatGPT = WatchedApplication(bundleIdentifier: "test.chatgpt", name: "ChatGPT")

    func testGroupsRulesByAppInOrderOfFirstAppearance() {
        let rules = [
            makeRule(claude, "Apply"),
            makeRule(chatGPT, "Allow"),
            makeRule(claude, "Try again")
        ]

        let groups = WatchRuleGroup.groups(from: rules)

        XCTAssertEqual(groups.map(\.application), [claude, chatGPT])
        XCTAssertEqual(groups.map { $0.rules.map(\.keyword) }, [["Apply", "Try again"], ["Allow"]])
    }

    func testGroupsByBundleIdentifierWhenNamesDiffer() {
        let renamedClaude = WatchedApplication(bundleIdentifier: "test.claude", name: "Claude 2")
        let rules = [makeRule(claude, "Apply"), makeRule(renamedClaude, "Allow")]

        XCTAssertEqual(WatchRuleGroup.groups(from: rules).count, 1)
    }

    func testHasNoGroupsWithoutRules() {
        XCTAssertTrue(WatchRuleGroup.groups(from: []).isEmpty)
    }

    private func makeRule(_ application: WatchedApplication, _ keyword: String) -> WatchRule {
        var rule = WatchRule()
        rule.application = application
        rule.keyword = keyword
        return rule
    }
}
