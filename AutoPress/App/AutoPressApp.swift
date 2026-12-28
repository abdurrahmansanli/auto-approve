import SwiftUI

@main
struct AutoPressApp: App {

    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        MenuBarExtra {
            StatusMenuView(viewModel: appDelegate.watcherListViewModel) {
                appDelegate.showWatcherList()
            }
        } label: {
            StatusIconView(viewModel: appDelegate.watcherListViewModel)
        }
    }
}
