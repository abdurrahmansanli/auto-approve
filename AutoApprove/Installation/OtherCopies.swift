import AppKit
import Combine

/// Other running copies of this app.
final class OtherCopies {

    private var cancellable: AnyCancellable?

    /// Calls `completion` once every other copy has quit.
    func quit(completion: @escaping () -> Void) {
        let otherCopies = runningCopies()

        guard !otherCopies.isEmpty else {
            completion()
            return
        }

        // Observing the copies themselves crashes: AppKit frees them while they are observed.
        let processIDs = Set(otherCopies.map(\.processIdentifier))
        cancellable = NSWorkspace.shared.publisher(for: \.runningApplications)
            .map { applications in
                applications.contains { processIDs.contains($0.processIdentifier) }
            }
            .first { !$0 }
            .receive(on: DispatchQueue.main)
            .sink { _ in
                completion()
            }
        otherCopies.forEach { $0.terminate() }
    }

    private func runningCopies() -> [NSRunningApplication] {
        guard let bundleIdentifier = Bundle.main.bundleIdentifier else {
            return []
        }

        return NSRunningApplication
            .runningApplications(withBundleIdentifier: bundleIdentifier)
            .filter { $0 != .current && !$0.isTerminated }
    }
}
