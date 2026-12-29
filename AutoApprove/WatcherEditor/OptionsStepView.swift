import SwiftUI

struct OptionsStepView: View {

    @Binding var rule: WatchRule

    var body: some View {
        Form {
            Picker(
                String(localized: "pressMode.title", defaultValue: "Press"),
                selection: $rule.pressMode
            ) {
                ForEach(PressMode.allCases, id: \.self) { pressMode in
                    Text(pressMode.title)
                        .tag(pressMode)
                }
            }
            .pickerStyle(.inline)

            Toggle(
                String(localized: "keyword.wholeLabel", defaultValue: "Match the whole label only"),
                isOn: $rule.matchesWholeLabel
            )
        }
        .formStyle(.grouped)
    }
}
