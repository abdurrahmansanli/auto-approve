import Foundation

/// Scans every running copy of an app. Calls block, so use each instance from one queue only.
final class ApplicationScanner {

    private let scanner = AccessibilityScanner()
    private let applicationCatalog = ApplicationCatalog()
    /// Whether each running copy is a Chromium app that was asked to expose its page.
    private var isChromiumByProcessIdentifier: [pid_t: Bool] = [:]

    /// Returns nil when the app is not running.
    func scan(_ application: WatchedApplication) -> ButtonScan? {
        let processIdentifiers = applicationCatalog.processIdentifiers(of: application)

        prepare(processIdentifiers)

        guard !processIdentifiers.isEmpty else {
            return nil
        }

        return processIdentifiers.reduce(into: ButtonScan()) { combinedScan, processIdentifier in
            let processScan = scanner.scan(processIdentifier: processIdentifier)
            combinedScan.buttons += processScan.buttons
            combinedScan.isComplete = combinedScan.isComplete && processScan.isComplete
            combinedScan.hasPageButtons = combinedScan.hasPageButtons || processScan.hasPageButtons

            let isChromium = isChromiumByProcessIdentifier[processIdentifier] ?? true
            combinedScan.isAwaitingPage = combinedScan.isAwaitingPage
                || (isChromium && !processScan.hasPageButtons)
        }
    }

    /// An app that did not answer, such as one still launching, is asked again on the next scan.
    private func prepare(_ processIdentifiers: [pid_t]) {
        isChromiumByProcessIdentifier = isChromiumByProcessIdentifier.filter {
            processIdentifiers.contains($0.key)
        }

        for processIdentifier in processIdentifiers
        where isChromiumByProcessIdentifier[processIdentifier] == nil {
            guard applicationCatalog.isChromiumApplication(processIdentifier) else {
                isChromiumByProcessIdentifier[processIdentifier] = false
                continue
            }

            if scanner.enablePageAccessibility(processIdentifier: processIdentifier) {
                isChromiumByProcessIdentifier[processIdentifier] = true
            }
        }
    }
}
