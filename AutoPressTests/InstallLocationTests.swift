import XCTest

final class InstallLocationTests: XCTestCase {

    func testRecognizesApplicationsAndItsSubfolders() {
        XCTAssertTrue(location("/Applications/AutoPress.app").isInApplications)
        XCTAssertTrue(location("/Applications/Tools/AutoPress.app").isInApplications)
        XCTAssertTrue(location("/Users/me/Applications/AutoPress.app").isInApplications)
    }

    func testRejectsOtherFolders() {
        XCTAssertFalse(location("/Users/me/Downloads/AutoPress.app").isInApplications)
        XCTAssertFalse(location("/Volumes/AutoPress/AutoPress.app").isInApplications)
        XCTAssertFalse(location("/Applications Old/AutoPress.app").isInApplications)
    }

    func testRecognizesTemporaryLocation() {
        let translocated = location("/private/var/folders/x/T/AppTranslocation/ID/d/AutoPress.app")
        XCTAssertTrue(translocated.isTranslocated)
        XCTAssertFalse(translocated.isInApplications)
        XCTAssertFalse(location("/Users/me/Downloads/AutoPress.app").isTranslocated)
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
