import SwiftUI
import UniformTypeIdentifiers

struct ApplicationStepView: View {

    @ObservedObject var viewModel: WatcherEditorViewModel
    @State private var isChoosingApplication = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            List(
                viewModel.selectableApplications,
                id: \.bundleIdentifier,
                selection: Binding(
                    get: { viewModel.rule.application?.bundleIdentifier },
                    set: { viewModel.selectApplication(bundleIdentifier: $0) }
                )
            ) { application in
                HStack {
                    ApplicationIconView(application: application, size: 24)
                    Text(application.name)
                }
            }
            .listStyle(.bordered)

            Button(String(localized: "application.other", defaultValue: "Choose Another App…")) {
                isChoosingApplication = true
            }
        }
        .padding([.horizontal, .bottom])
        .onReceive(NotificationCenter.default.publisher(
            for: NSApplication.didBecomeActiveNotification
        )) { _ in
            viewModel.refreshApplications()
        }
        .fileImporter(
            isPresented: $isChoosingApplication,
            allowedContentTypes: [.application]
        ) { result in
            if case .success(let url) = result {
                viewModel.selectApplication(at: url)
            }
        }
        .fileDialogDefaultDirectory(URL(filePath: "/Applications"))
    }
}
