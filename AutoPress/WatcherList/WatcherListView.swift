import SwiftUI

struct WatcherListView: View {

    @ObservedObject var viewModel: WatcherListViewModel
    @State private var editorViewModel: WatcherEditorViewModel?
    @State private var ruleToRemove: WatchRule?

    var body: some View {
        VStack(spacing: 0) {
            Form {
                if !viewModel.hasPermission {
                    permissionSection
                }

                watcherSection
                LoginItemSection()
            }
            .formStyle(.grouped)

            Text(viewModel.creditText)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding(.bottom)
        }
        .frame(minWidth: 500, minHeight: 400)
        .sheet(item: $editorViewModel) { editorViewModel in
            WatcherEditorView(viewModel: editorViewModel) { rule in
                viewModel.save(rule)
            }
        }
        .confirmationDialog(
            String(localized: "remove.title", defaultValue: "Remove this watcher?"),
            isPresented: Binding(
                get: { ruleToRemove != nil },
                set: { isPresented in
                    if !isPresented {
                        ruleToRemove = nil
                    }
                }
            ),
            presenting: ruleToRemove
        ) { rule in
            Button(
                String(localized: "remove.confirm", defaultValue: "Remove"),
                role: .destructive
            ) {
                viewModel.remove(ruleID: rule.id)
            }
        } message: { rule in
            Text(String(
                localized: "remove.message",
                defaultValue: """
                AutoPress will stop pressing “\(rule.trimmedKeyword)” in \
                \(rule.applicationName).
                """
            ))
        }
    }

    private var permissionSection: some View {
        Section {
            Text(String(
                localized: "permission.message",
                defaultValue: """
                AutoPress needs Accessibility permission to see and press buttons in other apps.
                """
            ))

            Button(String(localized: "permission.button", defaultValue: "Allow Accessibility…")) {
                viewModel.requestPermission()
            }
        }
    }

    private var watcherSection: some View {
        Section {
            if viewModel.rules.isEmpty {
                ContentUnavailableView(
                    String(localized: "list.empty.title", defaultValue: "No Watchers Yet"),
                    systemImage: "cursorarrow.rays",
                    description: Text(String(
                        localized: "list.empty.message",
                        defaultValue: "Add one to press a button as soon as it appears in an app."
                    ))
                )
            }

            ForEach(viewModel.rules) { rule in
                WatcherRowView(
                    rule: rule,
                    statusText: viewModel.statusText(for: rule),
                    lastPressText: viewModel.lastPressText(for: rule),
                    onSetEnabled: { viewModel.setEnabled($0, ruleID: rule.id) },
                    onEdit: { editorViewModel = WatcherEditorViewModel(editing: rule) },
                    onRemove: { ruleToRemove = rule }
                )
            }

            Button {
                editorViewModel = WatcherEditorViewModel()
            } label: {
                Label(
                    String(localized: "list.add", defaultValue: "Add Watcher…"),
                    systemImage: "plus"
                )
            }
        }
    }
}
