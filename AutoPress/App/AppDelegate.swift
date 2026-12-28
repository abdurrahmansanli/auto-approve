import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {

    private let watcherListViewModel = WatcherListViewModel()
    private var statusItemController: StatusItemController?

    private lazy var watcherListWindowController = WatcherListWindowController(
        viewModel: watcherListViewModel
    )

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItemController = StatusItemController(
            viewModel: watcherListViewModel,
            onOpenWindow: { [weak self] in
                self?.showWatcherList()
            }
        )
        watcherListViewModel.startEnabledWatchers()

        if !wasLaunchedAtLogin || !watcherListViewModel.hasPermission {
            showWatcherList()
        }
    }

    func applicationShouldHandleReopen(
        _ sender: NSApplication,
        hasVisibleWindows: Bool
    ) -> Bool {
        showWatcherList()
        return false
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    private func showWatcherList() {
        watcherListWindowController.present()
    }

    private var wasLaunchedAtLogin: Bool {
        guard let event = NSAppleEventManager.shared().currentAppleEvent,
              event.eventID == AEEventID(kAEOpenApplication) else {
            return false
        }

        let launchReason = event.paramDescriptor(forKeyword: AEKeyword(keyAEPropData))
        return launchReason?.enumCodeValue == OSType(keyAELaunchedAsLogInItem)
    }
}
