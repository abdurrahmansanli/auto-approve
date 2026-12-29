import SwiftUI

struct StatusMenuView: View {

    @ObservedObject var viewModel: WatcherListViewModel
    let onOpenWindow: () -> Void

    var body: some View {
        Button(String(localized: "menu.openWindow", defaultValue: "Open Auto Approve…")) {
            onOpenWindow()
        }

        Divider()

        if viewModel.rules.isEmpty {
            Text(String(localized: "menu.empty", defaultValue: "No Watchers"))
        }

        ForEach(viewModel.ruleGroups) { group in
            Section(group.application.name) {
                ForEach(group.rules) { rule in
                    Toggle(
                        rule.trimmedKeyword,
                        isOn: Binding(
                            get: { rule.isEnabled },
                            set: { viewModel.setEnabled($0, ruleID: rule.id) }
                        )
                    )
                }
            }
        }

        Divider()

        Button(String(localized: "menu.quit", defaultValue: "Quit Auto Approve")) {
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q")
    }
}
