import XCTest

final class PresetInstallerTests: XCTestCase {

    private let preset = WatchPreset(
        id: "notes.add",
        bundleIdentifier: "test.notes",
        keyword: "Add"
    )
    private let notes = WatchedApplication(bundleIdentifier: "test.notes", name: "Notes")

    func testAddsPresetForInstalledAppSwitchedOff() {
        let result = makeInstaller().newRules(existingRules: [], offeredPresetIDs: [])

        XCTAssertEqual(result.rules.map(\.application), [notes])
        XCTAssertEqual(result.rules.map(\.keyword), ["Add"])
        XCTAssertEqual(result.rules.map(\.isEnabled), [false])
        XCTAssertEqual(result.offeredPresetIDs, ["notes.add"])
    }

    func testWaitsUntilAppIsInstalled() {
        let result = makeInstaller(isInstalled: false)
            .newRules(existingRules: [], offeredPresetIDs: [])

        XCTAssertTrue(result.rules.isEmpty)
        XCTAssertTrue(result.offeredPresetIDs.isEmpty)
    }

    func testDoesNotBringBackRemovedPreset() {
        let result = makeInstaller()
            .newRules(existingRules: [], offeredPresetIDs: ["notes.add"])

        XCTAssertTrue(result.rules.isEmpty)
    }

    func testDoesNotDuplicateExistingWatcher() {
        var existingRule = WatchRule()
        existingRule.application = notes
        existingRule.keyword = " add"
        let result = makeInstaller()
            .newRules(existingRules: [existingRule], offeredPresetIDs: [])

        XCTAssertTrue(result.rules.isEmpty)
        XCTAssertEqual(result.offeredPresetIDs, ["notes.add"])
    }

    func testBuiltInPresetsHaveUniqueIDs() {
        XCTAssertEqual(Set(WatchPreset.all.map(\.id)).count, WatchPreset.all.count)
    }

    private func makeInstaller(isInstalled: Bool = true) -> PresetInstaller {
        PresetInstaller(presets: [preset]) { [notes] _ in
            isInstalled ? notes : nil
        }
    }
}
