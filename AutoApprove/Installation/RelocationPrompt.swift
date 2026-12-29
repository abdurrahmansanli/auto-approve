import AppKit

final class RelocationPrompt {

    private let relocator = ApplicationRelocator()

    /// Calls `onStay` when the app should carry on from where it is.
    func offerIfNeeded(onStay: @escaping () -> Void) {
        guard relocator.isNeeded else {
            onStay()
            return
        }

        guard isMoveAccepted() else {
            onStay()
            return
        }

        relocator.relocate { [weak self] error in
            self?.showFailure(error)
            onStay()
        }
    }

    private func isMoveAccepted() -> Bool {
        let alert = NSAlert()

        if relocator.replacesInstalledCopy {
            alert.messageText = String(
                localized: "relocation.replace.title",
                defaultValue: "Replace the Auto Approve in your Applications folder?"
            )
            alert.informativeText = String(
                localized: "relocation.replace.message",
                defaultValue: """
                There is already a copy there. Auto Approve can replace it with this one and \
                reopen. Your watchers are kept.
                """
            )
            alert.addButton(withTitle: String(
                localized: "relocation.replace.button",
                defaultValue: "Replace"
            ))
        } else {
            alert.messageText = String(
                localized: "relocation.move.title",
                defaultValue: "Move Auto Approve to your Applications folder?"
            )
            alert.informativeText = String(
                localized: "relocation.move.message",
                defaultValue: """
                Auto Approve works best from there. It will move itself and reopen.
                """
            )
            alert.addButton(withTitle: String(
                localized: "relocation.move.button",
                defaultValue: "Move to Applications"
            ))
        }

        alert.addButton(withTitle: String(
            localized: "relocation.decline",
            defaultValue: "Not Now"
        ))
        NSApp.activate(ignoringOtherApps: true)
        return alert.runModal() == .alertFirstButtonReturn
    }

    private func showFailure(_ error: Error) {
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = String(
            localized: "relocation.failed.title",
            defaultValue: "Auto Approve couldn't move to your Applications folder"
        )
        alert.informativeText = String(
            localized: "relocation.failed.message",
            defaultValue: """
            You can drag it there yourself in Finder. \(error.localizedDescription)
            """
        )
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
    }
}
