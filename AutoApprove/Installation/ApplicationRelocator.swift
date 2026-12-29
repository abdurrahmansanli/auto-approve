import AppKit

/// Installs the running app in Applications and hands over to the installed copy.
final class ApplicationRelocator {

    private let location: InstallLocation
    private let installer: ApplicationInstaller
    private let otherCopies = OtherCopies()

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
        otherCopies.quit { [weak self] in
            self?.installAndRelaunch(onFailure: onFailure)
        }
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
