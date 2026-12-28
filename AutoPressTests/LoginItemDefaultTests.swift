import XCTest

final class LoginItemDefaultTests: XCTestCase {

    private let suiteName = "dev.asanli.autopress.tests.login"
    private var enableCount = 0

    override func tearDown() {
        UserDefaults.standard.removePersistentDomain(forName: suiteName)
        super.tearDown()
    }

    func testTurnsOnOnlyOnceForNewUser() throws {
        let defaults = try makeDefaults()

        makeDefault(defaults).applyOnFirstLaunch()
        makeDefault(defaults).applyOnFirstLaunch()

        XCTAssertEqual(enableCount, 1)
    }

    func testLeavesExistingUserAlone() throws {
        let defaults = try makeDefaults()
        WatchRuleStore(defaults: defaults).saveOfferedPresetIDs(["notes.add"])

        makeDefault(defaults).applyOnFirstLaunch()

        XCTAssertEqual(enableCount, 0)
    }

    func testSkipsCopyOutsideApplications() throws {
        makeDefault(try makeDefaults(), isInApplications: false).applyOnFirstLaunch()

        XCTAssertEqual(enableCount, 0)
    }

    private func makeDefault(
        _ defaults: UserDefaults,
        isInApplications: Bool = true
    ) -> LoginItemDefault {
        LoginItemDefault(defaults: defaults, isInApplications: isInApplications) { [weak self] in
            self?.enableCount += 1
        }
    }

    private func makeDefaults() throws -> UserDefaults {
        try XCTUnwrap(UserDefaults(suiteName: suiteName))
    }
}
