import Foundation

/// Finds the app under the name it had before version 2.1, AutoPress.
struct PreviousNameCopy {

    private static let fileName = "AutoPress.app"

    let bundleIdentifier: String?
    let applicationDirectories: [URL]

    static var current: PreviousNameCopy {
        PreviousNameCopy(
            bundleIdentifier: Bundle.main.bundleIdentifier,
            applicationDirectories: InstallLocation.current.applicationDirectories
        )
    }

    /// Leaves out an app that only shares the name.
    var urls: [URL] {
        guard let bundleIdentifier else {
            return []
        }

        return applicationDirectories
            .map { $0.appendingPathComponent(Self.fileName) }
            .filter { Bundle(url: $0)?.bundleIdentifier == bundleIdentifier }
    }
}
