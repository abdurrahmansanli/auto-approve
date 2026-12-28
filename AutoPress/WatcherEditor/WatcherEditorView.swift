import SwiftUI

/// Walks through the steps for a new watcher. When editing, any step can be opened directly.
struct WatcherEditorView: View {

    @ObservedObject var viewModel: WatcherEditorViewModel
    let onSave: (WatchRule) -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            header
                .padding()

            stepContent
                .frame(maxHeight: .infinity)

            Divider()

            footer
                .padding()
        }
        .frame(width: 480, height: 500)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            if viewModel.isEditing {
                Picker(
                    String(localized: "editor.steps", defaultValue: "Settings"),
                    selection: $viewModel.step
                ) {
                    ForEach(EditorStep.allCases, id: \.self) { step in
                        Text(step.title)
                            .tag(step)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            } else {
                let stepNumber = viewModel.step.rawValue + 1
                Text(String(
                    localized: "editor.progress",
                    defaultValue: "Step \(stepNumber) of \(EditorStep.allCases.count)"
                ))
                .foregroundStyle(.secondary)
            }

            Text(viewModel.step.question)
                .font(.title2.bold())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var stepContent: some View {
        switch viewModel.step {
        case .application:
            ApplicationStepView(viewModel: viewModel)
        case .keyword:
            KeywordStepView(viewModel: viewModel)
        case .options:
            OptionsStepView(rule: $viewModel.rule)
        }
    }

    private var footer: some View {
        HStack {
            Button(String(localized: "editor.cancel", defaultValue: "Cancel")) {
                dismiss()
            }
            .keyboardShortcut(.cancelAction)

            Spacer()

            if !viewModel.isEditing, viewModel.step.previous != nil {
                Button(String(localized: "editor.back", defaultValue: "Back")) {
                    viewModel.goToPreviousStep()
                }
            }

            primaryButton
                .keyboardShortcut(.defaultAction)
        }
    }

    @ViewBuilder
    private var primaryButton: some View {
        if viewModel.isEditing {
            Button(String(localized: "editor.save", defaultValue: "Save")) {
                saveAndDismiss()
            }
            .disabled(!viewModel.rule.isComplete)
        } else if viewModel.step.next != nil {
            Button(String(localized: "editor.next", defaultValue: "Next")) {
                viewModel.goToNextStep()
            }
            .disabled(!viewModel.canContinue)
        } else {
            Button(String(localized: "editor.add", defaultValue: "Add Watcher")) {
                saveAndDismiss()
            }
            .disabled(!viewModel.rule.isComplete)
        }
    }

    private func saveAndDismiss() {
        onSave(viewModel.rule)
        dismiss()
    }
}
