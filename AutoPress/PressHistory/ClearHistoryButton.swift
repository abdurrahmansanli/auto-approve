import SwiftUI

struct ClearHistoryButton: View {

    @ObservedObject var viewModel: PressHistoryViewModel
    @State private var isConfirming = false

    var body: some View {
        Button(
            String(localized: "history.clear", defaultValue: "Clear History…"),
            role: .destructive
        ) {
            isConfirming = true
        }
        .disabled(viewModel.entries.isEmpty)
        .confirmationDialog(
            String(localized: "history.clear.title", defaultValue: "Clear the history?"),
            isPresented: $isConfirming
        ) {
            Button(
                String(localized: "history.clear.confirm", defaultValue: "Clear"),
                role: .destructive
            ) {
                viewModel.clear()
            }
        } message: {
            Text(String(
                localized: "history.clear.message",
                defaultValue: "Your watchers stay as they are. This can’t be undone."
            ))
        }
    }
}
