import AppKit
import SwiftUI

final class WatcherListWindowController: NSWindowController {

    init(viewModel: WatcherListViewModel) {
        let hostingController = NSHostingController(rootView: WatcherListView(viewModel: viewModel))
        let window = NSWindow(contentViewController: hostingController)
        window.title = "Auto Approve"
        window.styleMask = [.titled, .closable, .miniaturizable]
        window.isReleasedWhenClosed = false
        window.collectionBehavior = .moveToActiveSpace
        window.center()
        super.init(window: window)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    /// Brings a covered window forward instead of hiding it. An open sheet keeps the window up.
    func toggle() {
        guard let window,
              window.isVisible,
              window.occlusionState.contains(.visible),
              window.isOnActiveSpace,
              window.attachedSheet == nil else {
            present()
            return
        }

        window.orderOut(nil)
        // Gives the keyboard back to the app that was in use before.
        NSApp.hide(nil)
    }

    /// An open sheet keeps the window up, because its text may come from another app.
    func hideAfterClickOutside() {
        guard let window, window.isVisible, window.attachedSheet == nil else {
            return
        }

        window.orderOut(nil)
    }

    /// macOS refuses plain `activate()` after a click on the menu bar icon, which leaves the window
    /// behind the active app.
    func present() {
        NSApp.activate(ignoringOtherApps: true)
        window?.deminiaturize(nil)
        showWindow(nil)
        window?.makeKeyAndOrderFront(nil)
    }
}
