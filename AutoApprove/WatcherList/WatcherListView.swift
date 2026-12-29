import SwiftUI

struct WatcherListView: View {

    @ObservedObject var viewModel: WatcherListViewModel
    @State private var tab = WindowTab.watchers
    @State private var editorViewModel: WatcherEditorViewModel?
    @State private var ruleToRemove: WatchRule?

    var body: some View {
        VStack(spacing: 0) {
            if !viewModel.hasPermission {
                permissionBanner
                Divider()
            }

            tabPicker

            tabContent
                .frame(maxHeight: .infinity)

            Divider()
            footer
        }
        .frame(width: 540, height: 640)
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
                Auto Approve will stop pressing “\(rule.trimmedKeyword)” in \
                \(rule.applicationName).
                """
            ))
        }
    }

    private var permissionBanner: some View {
        HStack(spacing: 12) {
            Text(String(
                localized: "permission.message",
                defaultValue: """
                Auto Approve needs Accessibility permission to see and press buttons in other apps.
                """
            ))
            .frame(maxWidth: .infinity, alignment: .leading)

            Button(String(localized: "permission.button", defaultValue: "Allow Accessibility…")) {
                viewModel.requestPermission()
            }
        }
        .padding(20)
    }

    private var tabPicker: some View {
        Picker(String(localized: "tab.title", defaultValue: "Show"), selection: $tab) {
            ForEach(WindowTab.allCases, id: \.self) { tab in
                Text(tab.title)
                    .tag(tab)
            }
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .fixedSize()
        .padding(.vertical, 12)
    }

    @ViewBuilder
    private var tabContent: some View {
        switch tab {
        case .watchers:
            watcherList
        case .history:
            PressHistoryView(viewModel: viewModel.history)
        }
    }

    @ViewBuilder
    private var watcherList: some View {
        if viewModel.rules.isEmpty {
            ContentUnavailableView(
                String(localized: "list.empty.title", defaultValue: "No Watchers Yet"),
                systemImage: "cursorarrow.rays",
                description: Text(String(
                    localized: "list.empty.message",
                    defaultValue: "Add one to press a button as soon as it appears in an app."
                ))
            )
        } else {
            Form {
                ForEach(viewModel.ruleGroups) { group in
                    groupSection(group)
                }
            }
            .formStyle(.grouped)
        }
    }

    private func groupSection(_ group: WatchRuleGroup) -> some View {
        Section {
            ForEach(group.rules) { rule in
                WatcherRowView(
                    rule: rule,
                    statusText: viewModel.statusText(for: rule),
                    onSetEnabled: { viewModel.setEnabled($0, ruleID: rule.id) },
                    onEdit: { editorViewModel = WatcherEditorViewModel(editing: rule) },
                    onRemove: { ruleToRemove = rule }
                )
            }
        } header: {
            HStack(spacing: 8) {
                ApplicationIconView(application: group.application, size: 20)
                Text(group.application.name)
            }
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 16) {
            tabButton
            LoginItemView()

            Text(viewModel.creditText)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
        }
        .padding(20)
    }

    @ViewBuilder
    private var tabButton: some View {
        switch tab {
        case .watchers:
            Button {
                editorViewModel = WatcherEditorViewModel()
            } label: {
                Label(
                    String(localized: "list.add", defaultValue: "Add Watcher…"),
                    systemImage: "plus"
                )
            }
        case .history:
            ClearHistoryButton(viewModel: viewModel.history)
        }
    }
}
