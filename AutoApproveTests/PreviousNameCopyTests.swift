import XCTest

final class PreviousNameCopyTests: XCTestCase {

    private let applicationsURL = FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString)

    override func tearDownWithError() throws {
        try FileManager.default.removeItem(at: applicationsURL)
    }

    func testFindsAppWithTheSameBundleIdentifier() throws {
        let appURL = try writeApp(bundleIdentifier: "test.app")

        XCTAssertEqual(makeCopy().urls.map(\.path), [appURL.path])
    }

    func testIgnoresAnotherAppWithTheSameName() throws {
        try writeApp(bundleIdentifier: "test.other")

        XCTAssertTrue(makeCopy().urls.isEmpty)
    }

    private func makeCopy() -> PreviousNameCopy {
        PreviousNameCopy(
            bundleIdentifier: "test.app",
            applicationDirectories: [applicationsURL]
        )
    }

    @discardableResult
    private func writeApp(bundleIdentifier: String) throws -> URL {
        let appURL = applicationsURL.appendingPathComponent("AutoPress.app")
        let contentsURL = appURL.appendingPathComponent("Contents")
        try FileManager.default.createDirectory(
            at: contentsURL,
            withIntermediateDirectories: true
        )
        let info = try PropertyListSerialization.data(
            fromPropertyList: ["CFBundleIdentifier": bundleIdentifier],
            format: .xml,
            options: 0
        )
        try info.write(to: contentsURL.appendingPathComponent("Info.plist"))
        return appURL
    }
}
