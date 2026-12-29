import SwiftUI

struct PressHistoryView: View {

    @ObservedObject var viewModel: PressHistoryViewModel

    var body: some View {
        if viewModel.entries.isEmpty {
            ContentUnavailableView(
                String(localized: "history.empty.title", defaultValue: "Nothing Pressed Yet"),
                systemImage: "clock",
                description: Text(String(
                    localized: "history.empty.message",
                    defaultValue: "Every button Auto Approve presses is listed here."
                ))
            )
        } else {
            List {
                ForEach(viewModel.days) { day in
                    Section(viewModel.title(for: day)) {
                        ForEach(day.entries) { entry in
                            row(for: entry)
                        }
                    }
                }
            }
            .listStyle(.inset)
        }
    }

    private func row(for entry: PressHistoryEntry) -> some View {
        HStack(spacing: 8) {
            ApplicationIconView(application: entry.application, size: 20)

            VStack(alignment: .leading, spacing: 1) {
                Text(entry.label)

                Text(entry.application.name)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(viewModel.timeText(for: entry))
                .monospacedDigit()
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
    }
}
