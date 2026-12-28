import Foundation

final class ButtonLabelLister {

    private enum PageWait {

        static let limit: TimeInterval = 8
        static let interval: TimeInterval = 0.5
    }

    private let queue = DispatchQueue(label: "dev.asanli.autopress.lister", qos: .userInitiated)
    private let applicationScanner = ApplicationScanner()

    /// Calls back on the main queue with the label of every button in the app's windows.
    func listLabels(
        in application: WatchedApplication,
        completion: @escaping ([String]) -> Void
    ) {
        queue.async { [applicationScanner] in
            let buttons = Self.scanOncePageIsExposed(application, using: applicationScanner)
                .buttons
            let labels = Set(buttons.compactMap(\.labels.first)).sorted {
                $0.localizedStandardCompare($1) == .orderedAscending
            }

            DispatchQueue.main.async {
                completion(labels)
            }
        }
    }

    /// Chromium apps take about two seconds to expose their page after being asked.
    private static func scanOncePageIsExposed(
        _ application: WatchedApplication,
        using applicationScanner: ApplicationScanner
    ) -> ButtonScan {
        let deadline = Date().addingTimeInterval(PageWait.limit)
        var scan = applicationScanner.scan(application) ?? ButtonScan()

        while scan.isAwaitingPage && Date() < deadline {
            Thread.sleep(forTimeInterval: PageWait.interval)
            scan = applicationScanner.scan(application) ?? ButtonScan()
        }

        return scan
    }
}
