import XCTest

final class ApplicationInstallerTests: XCTestCase {

    private let rootURL = FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString)

    private var installer: ApplicationInstaller {
        ApplicationInstaller(
            sourceURL: rootURL.appendingPathComponent("Downloads/Auto Approve.app"),
            applicationsDirectory: rootURL.appendingPathComponent("Applications")
        )
    }

    override func setUpWithError() throws {
        try writeApp(at: installer.sourceURL, contents: "new")
        try FileManager.default.createDirectory(
            at: installer.applicationsDirectory,
            withIntermediateDirectories: true
        )
    }

    override func tearDownWithError() throws {
        try FileManager.default.removeItem(at: rootURL)
    }

    func testInstallsCopyAndKeepsSource() throws {
        XCTAssertFalse(installer.isAlreadyInstalled)
        try installer.install()

        XCTAssertEqual(try contents(of: installer.destinationURL), "new")
        XCTAssertEqual(try contents(of: installer.sourceURL), "new")
    }

    func testReplacesInstalledCopy() throws {
        try writeApp(at: installer.destinationURL, contents: "old")
        XCTAssertTrue(installer.isAlreadyInstalled)
        try installer.install()

        XCTAssertEqual(try contents(of: installer.destinationURL), "new")
    }

    func testRemovesQuarantineFromInstalledCopyOnly() throws {
        try writeApp(at: installer.destinationURL, contents: "old")

        for url in [installer.sourceURL, installer.destinationURL] {
            addQuarantine(to: url)
            addQuarantine(to: executableURL(in: url))
        }
        try installer.install()

        XCTAssertTrue(isQuarantined(installer.sourceURL))
        XCTAssertFalse(isQuarantined(installer.destinationURL))
        XCTAssertFalse(isQuarantined(executableURL(in: installer.destinationURL)))
    }

    func testFailedCopyKeepsInstalledCopy() throws {
        try writeApp(at: installer.destinationURL, contents: "old")
        try FileManager.default.removeItem(at: installer.sourceURL)

        XCTAssertThrowsError(try installer.install())
        XCTAssertEqual(try contents(of: installer.destinationURL), "old")
    }

    private func executableURL(in appURL: URL) -> URL {
        appURL.appendingPathComponent("Contents/MacOS/Auto Approve")
    }

    private func writeApp(at appURL: URL, contents: String) throws {
        let executableURL = executableURL(in: appURL)
        try FileManager.default.createDirectory(
            at: executableURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try Data(contents.utf8).write(to: executableURL)
    }

    private func contents(of appURL: URL) throws -> String {
        try String(contentsOf: executableURL(in: appURL), encoding: .utf8)
    }

    private func addQuarantine(to url: URL) {
        let value = "0081;00000000;Safari;"
        setxattr(url.path, "com.apple.quarantine", value, value.utf8.count, 0, 0)
    }

    private func isQuarantined(_ url: URL) -> Bool {
        getxattr(url.path, "com.apple.quarantine", nil, 0, 0, 0) >= 0
    }
}
