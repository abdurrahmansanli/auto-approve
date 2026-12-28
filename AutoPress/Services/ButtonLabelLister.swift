import Foundation

final class ButtonLabelLister {

    private let queue = DispatchQueue(label: "dev.asanli.autopress.lister", qos: .userInitiated)
    private let applicationScanner = ApplicationScanner()

    /// Calls back on the main queue with the label of every button in the app's windows.
    func listLabels(
        in application: WatchedApplication,
        completion: @escaping ([String]) -> Void
    ) {
        queue.async { [applicationScanner] in
            let buttons = applicationScanner.scan(application)?.buttons ?? []
            let labels = Set(buttons.compactMap(\.labels.first)).sorted {
                $0.localizedStandardCompare($1) == .orderedAscending
            }

            DispatchQueue.main.async {
                completion(labels)
            }
        }
    }
}
