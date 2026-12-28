import XCTest

final class ChromiumDetectorTests: XCTestCase {

    private let bundleURL = FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString)
        .appendingPathExtension("app")

    override func tearDownWithError() throws {
        if FileManager.default.fileExists(atPath: bundleURL.path) {
            try FileManager.default.removeItem(at: bundleURL)
        }
    }

    func testRecognizesChromiumFrameworkWithAnyName() throws {
        try addFramework(named: "Codex Framework", resource: "chrome_100_percent.pak")
        XCTAssertTrue(ChromiumDetector().isChromiumApplication(at: bundleURL))
    }

    func testIgnoresOtherFrameworks() throws {
        try addFramework(named: "Sparkle", resource: "Info.plist")
        XCTAssertFalse(ChromiumDetector().isChromiumApplication(at: bundleURL))
    }

    func testIgnoresAppWithoutFrameworks() {
        XCTAssertFalse(ChromiumDetector().isChromiumApplication(at: bundleURL))
    }

    private func addFramework(named name: String, resource: String) throws {
        let resourcesURL = bundleURL
            .appendingPathComponent("Contents/Frameworks/\(name).framework/Resources")
        try FileManager.default.createDirectory(
            at: resourcesURL,
            withIntermediateDirectories: true
        )
        try Data().write(to: resourcesURL.appendingPathComponent(resource))
    }
}
