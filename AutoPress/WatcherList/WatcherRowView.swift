import SwiftUI

struct WatcherRowView: View {

    let rule: WatchRule
    let statusText: String
    let lastPressText: String?
    let onSetEnabled: (Bool) -> Void
    let onEdit: () -> Void
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            if let application = rule.application {
                ApplicationIconView(application: application, size: 36)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(rule.applicationName)
                    .font(.headline)

                Text(String(
                    localized: "row.keyword",
                    defaultValue: "Presses “\(rule.trimmedKeyword)”"
                ))

                Text(settingsText)
                    .foregroundStyle(.secondary)

                Text(statusText)
                    .foregroundStyle(.secondary)

                if let lastPressText {
                    Text(lastPressText)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Button(String(localized: "row.edit", defaultValue: "Edit…")) {
                onEdit()
            }

            Button(role: .destructive) {
                onRemove()
            } label: {
                Label(removeTitle, systemImage: "trash")
                    .labelStyle(.iconOnly)
            }
            .help(removeTitle)

            Toggle(
                String(localized: "row.enabled", defaultValue: "Watch"),
                isOn: Binding(get: { rule.isEnabled }, set: onSetEnabled)
            )
            .labelsHidden()
            .toggleStyle(.switch)
        }
        .padding(.vertical, 4)
    }

    private var removeTitle: String {
        String(localized: "row.remove", defaultValue: "Remove")
    }

    private var settingsText: String {
        guard rule.matchesWholeLabel else {
            return rule.pressMode.title
        }

        return String(
            localized: "row.wholeLabel",
            defaultValue: "\(rule.pressMode.title), whole label only"
        )
    }
}
