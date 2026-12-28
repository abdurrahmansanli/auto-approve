import SwiftUI

struct StatusMenuView: View {

    @ObservedObject var viewModel: WatcherListViewModel
    let onOpenWindow: () -> Void

    var body: some View {
        Button(String(localized: "menu.openWindow", defaultValue: "Open AutoPress…")) {
            onOpenWindow()
        }

        Divider()

        if viewModel.rules.isEmpty {
            Text(String(localized: "menu.empty", defaultValue: "No Watchers"))
        }

        ForEach(viewModel.rules) { rule in
            Toggle(
                String(
                    localized: "menu.watcher",
                    defaultValue: "\(rule.applicationName): “\(rule.trimmedKeyword)”"
                ),
                isOn: Binding(
                    get: { rule.isEnabled },
                    set: { viewModel.setEnabled($0, ruleID: rule.id) }
                )
            )
        }

        Divider()

        Button(String(localized: "menu.quit", defaultValue: "Quit AutoPress")) {
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q")
    }
}
