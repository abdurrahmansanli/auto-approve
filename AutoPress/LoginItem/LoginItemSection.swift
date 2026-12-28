import SwiftUI

struct LoginItemSection: View {

    @StateObject private var viewModel = LoginItemViewModel()

    var body: some View {
        Section {
            Toggle(
                String(localized: "login.title", defaultValue: "Open when I log in"),
                isOn: Binding(
                    get: { viewModel.isEnabled },
                    set: { viewModel.setEnabled($0) }
                )
            )
            .onReceive(NotificationCenter.default.publisher(
                for: NSApplication.didBecomeActiveNotification
            )) { _ in
                viewModel.refresh()
            }

            if viewModel.needsApproval {
                Button(String(
                    localized: "login.approve",
                    defaultValue: "Allow in Login Items Settings…"
                )) {
                    viewModel.openSystemSettings()
                }
            }

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .foregroundStyle(.red)
            }
        }
    }
}
