import XCTest

final class InstallLocationTests: XCTestCase {

    func testRecognizesApplicationsAndItsSubfolders() {
        XCTAssertTrue(location("/Applications/Auto Approve.app").isInApplications)
        XCTAssertTrue(location("/Applications/Tools/Auto Approve.app").isInApplications)
        XCTAssertTrue(location("/Users/me/Applications/Auto Approve.app").isInApplications)
    }

    func testRejectsOtherFolders() {
        XCTAssertFalse(location("/Users/me/Downloads/Auto Approve.app").isInApplications)
        XCTAssertFalse(location("/Volumes/Auto Approve/Auto Approve.app").isInApplications)
        XCTAssertFalse(location("/Applications Old/Auto Approve.app").isInApplications)
    }

    func testRecognizesTemporaryLocation() {
        let translocated = location(
            "/private/var/folders/x/T/AppTranslocation/ID/d/Auto Approve.app"
        )
        XCTAssertTrue(translocated.isTranslocated)
        XCTAssertFalse(translocated.isInApplications)
        XCTAssertFalse(location("/Users/me/Downloads/Auto Approve.app").isTranslocated)
    }

    private func location(_ path: String) -> InstallLocation {
        InstallLocation(
            bundleURL: URL(fileURLWithPath: path),
            applicationDirectories: [
                URL(fileURLWithPath: "/Applications"),
                URL(fileURLWithPath: "/Users/me/Applications")
            ]
        )
    }
}
