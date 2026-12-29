import Foundation

struct InstallLocation {

    let bundleURL: URL
    let applicationDirectories: [URL]

    static var current: InstallLocation {
        InstallLocation(
            bundleURL: Bundle.main.bundleURL,
            applicationDirectories: FileManager.default.urls(
                for: .applicationDirectory,
                in: .allDomainsMask
            )
        )
    }

    var isInApplications: Bool {
        let bundleComponents = resolvedComponents(of: bundleURL)
        return applicationDirectories.contains { directory in
            bundleComponents.starts(with: resolvedComponents(of: directory))
        }
    }

    /// macOS runs a quarantined app from a random read-only path, which hides where it really is.
    var isTranslocated: Bool {
        bundleURL.pathComponents.contains("AppTranslocation")
    }

    private func resolvedComponents(of url: URL) -> [String] {
        url.resolvingSymlinksInPath().standardizedFileURL.pathComponents
    }
}
