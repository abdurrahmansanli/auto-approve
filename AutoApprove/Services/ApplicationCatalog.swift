import AppKit

struct ApplicationCatalog {

    private let chromiumDetector = ChromiumDetector()

    func runningApplications() -> [WatchedApplication] {
        let applications = NSWorkspace.shared.runningApplications
            .filter { $0.activationPolicy == .regular }
            .compactMap { application -> WatchedApplication? in
                guard let bundleIdentifier = application.bundleIdentifier,
                      bundleIdentifier != Bundle.main.bundleIdentifier else {
                    return nil
                }

                return WatchedApplication(
                    bundleIdentifier: bundleIdentifier,
                    name: application.localizedName ?? bundleIdentifier
                )
            }

        return Set(applications).sorted {
            $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
        }
    }

    func application(at url: URL) -> WatchedApplication? {
        guard let bundleIdentifier = Bundle(url: url)?.bundleIdentifier else {
            return nil
        }

        return WatchedApplication(
            bundleIdentifier: bundleIdentifier,
            name: url.deletingPathExtension().lastPathComponent
        )
    }

    func installedApplication(bundleIdentifier: String) -> WatchedApplication? {
        NSWorkspace.shared
            .urlForApplication(withBundleIdentifier: bundleIdentifier)
            .flatMap(application(at:))
    }

    func processIdentifiers(of application: WatchedApplication) -> [pid_t] {
        NSRunningApplication
            .runningApplications(withBundleIdentifier: application.bundleIdentifier)
            .filter { !$0.isTerminated }
            .map(\.processIdentifier)
    }

    func isChromiumApplication(_ processIdentifier: pid_t) -> Bool {
        guard let bundleURL = NSRunningApplication(
            processIdentifier: processIdentifier
        )?.bundleURL else {
            return false
        }

        return chromiumDetector.isChromiumApplication(at: bundleURL)
    }
}
