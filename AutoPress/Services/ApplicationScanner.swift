import Foundation

/// Scans every running copy of an app. Calls block, so use each instance from one queue only.
final class ApplicationScanner {

    private let scanner = AccessibilityScanner()
    private let applicationCatalog = ApplicationCatalog()
    private var preparedProcessIdentifiers: Set<pid_t> = []

    /// Returns nil when the app is not running.
    func scan(_ application: WatchedApplication) -> ButtonScan? {
        let processIdentifiers = applicationCatalog.processIdentifiers(of: application)

        for processIdentifier in processIdentifiers
        where !preparedProcessIdentifiers.contains(processIdentifier) {
            scanner.enableElectronAccessibility(processIdentifier: processIdentifier)
        }
        preparedProcessIdentifiers = Set(processIdentifiers)

        guard !processIdentifiers.isEmpty else {
            return nil
        }

        return processIdentifiers.reduce(into: ButtonScan()) { combinedScan, processIdentifier in
            let processScan = scanner.scan(processIdentifier: processIdentifier)
            combinedScan.buttons += processScan.buttons
            combinedScan.isComplete = combinedScan.isComplete && processScan.isComplete
        }
    }
}
