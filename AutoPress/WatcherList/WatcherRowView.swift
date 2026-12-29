import SwiftUI

struct WatcherRowView: View {

    let rule: WatchRule
    let statusText: String
    let onSetEnabled: (Bool) -> Void
    let onEdit: () -> Void
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 1) {
                Text(rule.trimmedKeyword)

                Text(statusText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .help(settingsText)

            Spacer()

            Button {
                onEdit()
            } label: {
                Label(editTitle, systemImage: "pencil")
            }
            .help(editTitle)

            Button(role: .destructive) {
                onRemove()
            } label: {
                Label(removeTitle, systemImage: "trash")
            }
            .help(removeTitle)

            Toggle(
                String(localized: "row.enabled", defaultValue: "Watch"),
                isOn: Binding(get: { rule.isEnabled }, set: onSetEnabled)
            )
            .labelsHidden()
            .toggleStyle(.switch)
            .controlSize(.mini)
        }
        .labelStyle(.iconOnly)
        .buttonStyle(.borderless)
    }

    private var editTitle: String {
        String(localized: "row.edit", defaultValue: "Edit…")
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
