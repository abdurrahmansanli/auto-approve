import Foundation
import os

/// Moves AutoPress to the Trash after an update, so that two copies don't press the same buttons.
final class PreviousNameCleaner {

    private let otherCopies = OtherCopies()
    private let loginItemManager = LoginItemManager()
    private let logger = Logger(subsystem: "dev.asanli.autopress", category: "PreviousNameCleaner")

    func cleanIfNeeded() {
        let previousURLs = PreviousNameCopy.current.urls

        guard InstallLocation.current.isInApplications, !previousURLs.isEmpty else {
            return
        }

        let wasOpenedAtLogin = loginItemManager.isEnabled
        logger.notice("Replacing AutoPress, opened at login: \(wasOpenedAtLogin)")

        otherCopies.quit { [weak self] in
            self?.moveToTrash(previousURLs)

            if wasOpenedAtLogin {
                self?.keepOpeningAtLogin()
            }
        }
    }

    private func moveToTrash(_ urls: [URL]) {
        for url in urls {
            do {
                try FileManager.default.trashItem(at: url, resultingItemURL: nil)
            } catch {
                logger.error("AutoPress stays in place: \(error.localizedDescription)")
            }
        }
    }

    /// The login item may still point to the copy that was moved to the Trash.
    private func keepOpeningAtLogin() {
        do {
            try loginItemManager.setEnabled(true)
        } catch {
            logger.error("Could not open at login: \(error.localizedDescription)")
        }

        logger.notice("Opens at login after the update: \(self.loginItemManager.isEnabled)")
    }
}
