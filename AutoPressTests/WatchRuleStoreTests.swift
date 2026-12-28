import XCTest

final class WatchRuleStoreTests: XCTestCase {

    private let suiteName = "dev.asanli.autopress.tests.store"

    override func tearDown() {
        UserDefaults.standard.removePersistentDomain(forName: suiteName)
        super.tearDown()
    }

    func testSavesSeveralRulesInOrder() throws {
        let store = WatchRuleStore(defaults: try makeDefaults())
        var firstRule = WatchRule()
        firstRule.keyword = "Add"
        var secondRule = WatchRule()
        secondRule.keyword = "Allow"
        secondRule.isEnabled = false

        store.saveRules([firstRule, secondRule])

        XCTAssertEqual(store.loadRules(), [firstRule, secondRule])
    }

    func testKeepsRuleFromFirstVersion() throws {
        let defaults = try makeDefaults()
        let savedRule = """
        {"application":{"bundleIdentifier":"com.apple.calculator","name":"Calculator"},\
        "keyword":"Add","matchesWholeLabel":true,"pressMode":"everySecond"}
        """
        defaults.set(Data(savedRule.utf8), forKey: "watchRule")
        defaults.set(true, forKey: "isWatching")
        let store = WatchRuleStore(defaults: defaults)

        let rules = store.loadRules()

        XCTAssertEqual(rules.count, 1)
        XCTAssertEqual(rules.first?.application?.name, "Calculator")
        XCTAssertEqual(rules.first?.keyword, "Add")
        XCTAssertEqual(rules.first?.matchesWholeLabel, true)
        XCTAssertEqual(rules.first?.pressMode, .everySecond)
        XCTAssertEqual(rules.first?.isEnabled, true)
        XCTAssertEqual(store.loadRules().first?.id, rules.first?.id)
    }

    func testRemovingEveryRuleDoesNotBringTheOldOneBack() throws {
        let defaults = try makeDefaults()
        defaults.set(Data(#"{"keyword":"Add"}"#.utf8), forKey: "watchRule")
        let store = WatchRuleStore(defaults: defaults)

        store.saveRules([])

        XCTAssertEqual(store.loadRules(), [])
    }

    private func makeDefaults() throws -> UserDefaults {
        try XCTUnwrap(UserDefaults(suiteName: suiteName))
    }
}
