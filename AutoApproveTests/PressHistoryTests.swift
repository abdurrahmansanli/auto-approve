import XCTest

final class PressHistoryTests: XCTestCase {

    private let suiteName = "dev.asanli.autopress.tests.history"
    private let claude = WatchedApplication(bundleIdentifier: "test.claude", name: "Claude")

    override func tearDown() {
        UserDefaults.standard.removePersistentDomain(forName: suiteName)
        super.tearDown()
    }

    func testSavesNewestFirstAndDropsTheOldest() throws {
        let store = PressHistoryStore(defaults: try makeDefaults(), limit: 2)
        let saved = [makeEntry("second", 200), makeEntry("first", 100)]

        let kept = store.add(makeEntry("third", 300), to: saved)

        XCTAssertEqual(kept.map(\.label), ["third", "second"])
        XCTAssertEqual(store.loadEntries(), kept)
    }

    func testRemovesEverything() throws {
        let store = PressHistoryStore(defaults: try makeDefaults())
        _ = store.add(makeEntry("Allow", 100), to: [])

        store.removeAll()

        XCTAssertTrue(store.loadEntries().isEmpty)
    }

    func testGroupsByDay() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(secondsFromGMT: 0))
        let secondsPerDay: TimeInterval = 86_400
        let entries = [
            makeEntry("c", secondsPerDay + 1),
            makeEntry("b", secondsPerDay - 1),
            makeEntry("a", 0)
        ]

        let days = PressHistoryDay.days(from: entries, calendar: calendar)

        XCTAssertEqual(days.map { $0.entries.map(\.label) }, [["c"], ["b", "a"]])
    }

    private func makeEntry(_ label: String, _ seconds: TimeInterval) -> PressHistoryEntry {
        PressHistoryEntry(
            application: claude,
            label: label,
            date: Date(timeIntervalSince1970: seconds)
        )
    }

    private func makeDefaults() throws -> UserDefaults {
        try XCTUnwrap(UserDefaults(suiteName: suiteName))
    }
}
