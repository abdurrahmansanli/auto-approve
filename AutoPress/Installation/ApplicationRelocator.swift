import AppKit
import Combine

/// Installs the running app in Applications and hands over to the installed copy.
final class ApplicationRelocator {

    private let location: InstallLocation
    private let installer: ApplicationInstaller
    private var cancellable: AnyCancellable?

    init(location: InstallLocation = .current, installer: ApplicationInstaller = .init()) {
        self.location = location
        self.installer = installer
    }

    var isNeeded: Bool {
        !location.isInApplications
    }

    var replacesInstalledCopy: Bool {
        installer.isAlreadyInstalled
    }

    /// Quits this app on success, so `onFailure` is the only way back.
    func relocate(onFailure: @escaping (Error) -> Void) {
        let otherCopies = runningCopies()

        guard !otherCopies.isEmpty else {
            installAndRelaunch(onFailure: onFailure)
            return
        }

        cancellable = Publishers.MergeMany(
            otherCopies.map { copy in
                copy.publisher(for: \.isTerminated).first { $0 }
            }
        )
        .collect()
        .receive(on: DispatchQueue.main)
        .sink { [weak self] _ in
            self?.installAndRelaunch(onFailure: onFailure)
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

    private func installAndRelaunch(onFailure: @escaping (Error) -> Void) {
        do {
            try installer.install()
        } catch {
            onFailure(error)
            return
        }

        let configuration = NSWorkspace.OpenConfiguration()
        configuration.createsNewApplicationInstance = true
        NSWorkspace.shared.openApplication(
            at: installer.destinationURL,
            configuration: configuration
        ) { [weak self] _, error in
            DispatchQueue.main.async {
                if let error {
                    onFailure(error)
                    return
                }

                self?.trashOriginal()
                NSApp.terminate(nil)
            }
        }
    }

    /// Fails harmlessly on a disk image, which is read-only.
    private func trashOriginal() {
        guard !location.isTranslocated else {
            return
        }

        do {
            try FileManager.default.trashItem(at: location.bundleURL, resultingItemURL: nil)
        } catch {
            NSLog("Original copy stays in place: %@", error.localizedDescription)
        }
    }
}
