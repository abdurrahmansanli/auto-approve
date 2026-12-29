import SwiftUI

struct KeywordStepView: View {

    @ObservedObject var viewModel: WatcherEditorViewModel

    var body: some View {
        Form {
            Section {
                TextField(
                    String(localized: "keyword.title", defaultValue: "Keyword"),
                    text: $viewModel.rule.keyword
                )
            } footer: {
                Text(String(
                    localized: "keyword.caseInsensitive",
                    defaultValue: "The keyword is case insensitive."
                ))
            }

            Section {
                buttonListControls

                if !viewModel.hasPermission {
                    Text(String(
                        localized: "buttonList.permission",
                        defaultValue: "Showing buttons needs Accessibility permission."
                    ))
                    .foregroundStyle(.secondary)
                }

                if let buttonLabels = viewModel.buttonLabels {
                    buttonList(buttonLabels)
                }
            }
        }
        .formStyle(.grouped)
    }

    private var buttonListControls: some View {
        HStack {
            Button(String(localized: "buttonList.load", defaultValue: "Show Its Buttons")) {
                viewModel.listButtons()
            }
            .disabled(!viewModel.hasPermission || viewModel.isListingButtons)

            if viewModel.buttonLabels != nil {
                Button(String(localized: "buttonList.clear", defaultValue: "Clear")) {
                    viewModel.clearButtonList()
                }
                .disabled(viewModel.isListingButtons)
            }

            if viewModel.isListingButtons {
                ProgressView()
                    .controlSize(.small)
            }
        }
    }

    @ViewBuilder
    private func buttonList(_ buttonLabels: [String]) -> some View {
        if buttonLabels.isEmpty {
            Text(String(
                localized: "buttonList.empty",
                defaultValue: "No buttons found. Check that the app has a window open."
            ))
            .foregroundStyle(.secondary)
        }

        ForEach(buttonLabels, id: \.self) { label in
            LabeledContent(label) {
                Button(String(localized: "buttonList.use", defaultValue: "Use")) {
                    viewModel.rule.keyword = label
                }
            }
        }
    }
}
