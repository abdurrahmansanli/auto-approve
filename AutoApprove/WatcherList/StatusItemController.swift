import AppKit
import Combine
import SwiftUI

/// Shows or hides the window on click and shows the menu on right-click or Control-click.
final class StatusItemController: NSObject {

    private let statusItem = NSStatusBar.system.statusItem(
        withLength: NSStatusItem.squareLength
    )
    private let menu: NSMenu
    private let onToggleWindow: () -> Void
    private var cancellables = Set<AnyCancellable>()

    init(
        viewModel: WatcherListViewModel,
        onToggleWindow: @escaping () -> Void,
        onOpenWindow: @escaping () -> Void
    ) {
        self.onToggleWindow = onToggleWindow
        menu = NSHostingMenu(
            rootView: StatusMenuView(viewModel: viewModel, onOpenWindow: onOpenWindow)
        )
        super.init()
        configureButton()
        bindIcon(to: viewModel)
    }

    var isMouseOverIcon: Bool {
        statusItem.button?.window?.frame.contains(NSEvent.mouseLocation) ?? false
    }

    private func configureButton() {
        statusItem.button?.target = self
        statusItem.button?.action = #selector(handleClick)
        statusItem.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
    }

    private func bindIcon(to viewModel: WatcherListViewModel) {
        viewModel.isAnyWatcherEnabled
            .sink { [weak self] isAnyWatcherEnabled in
                self?.statusItem.button?.image = NSImage(
                    systemSymbolName: isAnyWatcherEnabled ? "cursorarrow.rays" : "cursorarrow",
                    accessibilityDescription: "Auto Approve"
                )
            }
            .store(in: &cancellables)
    }

    @objc private func handleClick() {
        if isMenuClick(NSApp.currentEvent) {
            showMenu()
        } else {
            onToggleWindow()
        }
    }

    private func isMenuClick(_ event: NSEvent?) -> Bool {
        guard let event else {
            return false
        }

        return event.type == .rightMouseUp
            || (event.type == .leftMouseUp && event.modifierFlags.contains(.control))
    }

    /// The menu is attached only while it is open, otherwise every click would show it.
    private func showMenu() {
        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }
}
