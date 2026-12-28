import AppKit
import SwiftUI

final class WatcherListWindowController: NSWindowController {

    init(viewModel: WatcherListViewModel) {
        let hostingController = NSHostingController(rootView: WatcherListView(viewModel: viewModel))
        let window = NSWindow(contentViewController: hostingController)
        window.title = "AutoPress"
        window.styleMask = [.titled, .closable, .miniaturizable, .resizable]
        window.isReleasedWhenClosed = false
        window.setContentSize(NSSize(width: 560, height: 520))
        window.center()
        super.init(window: window)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    func present() {
        window?.deminiaturize(nil)
        showWindow(nil)
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate()
    }
}
