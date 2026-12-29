import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {

    private let relocationPrompt = RelocationPrompt()
    private let previousNameCleaner = PreviousNameCleaner()
    private lazy var watcherListViewModel = WatcherListViewModel()
    private var statusItemController: StatusItemController?

    private lazy var watcherListWindowController = WatcherListWindowController(
        viewModel: watcherListViewModel
    )

    func applicationDidFinishLaunching(_ notification: Notification) {
        let wasLaunchedAtLogin = wasLaunchedAtLogin
        #if DEBUG
        start(wasLaunchedAtLogin: wasLaunchedAtLogin)
        #else
        relocationPrompt.offerIfNeeded { [weak self] in
            self?.start(wasLaunchedAtLogin: wasLaunchedAtLogin)
        }
        #endif
    }

    private func start(wasLaunchedAtLogin: Bool) {
        // Runs before the view model saves the presets, which would hide that this is a new user.
        #if !DEBUG
        LoginItemDefault().applyOnFirstLaunch()
        previousNameCleaner.cleanIfNeeded()
        #endif
        statusItemController = StatusItemController(
            viewModel: watcherListViewModel,
            onToggleWindow: { [weak self] in
                self?.watcherListWindowController.toggle()
            },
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
        // Still asking about the move to Applications.
        guard statusItemController != nil else {
            return false
        }

        showWatcherList()
        return false
    }

    /// A click on the menu bar icon is left to the icon, which would otherwise reopen the window.
    /// Without permission the window stays, so that it is still there after System Settings.
    func applicationDidResignActive(_ notification: Notification) {
        guard let statusItemController,
              !statusItemController.isMouseOverIcon,
              watcherListViewModel.hasPermission else {
            return
        }

        watcherListWindowController.hideAfterClickOutside()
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
