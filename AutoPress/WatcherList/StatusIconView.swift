import SwiftUI

struct StatusIconView: View {

    @ObservedObject var viewModel: WatcherListViewModel

    var body: some View {
        Image(systemName: viewModel.isAnyWatcherEnabled ? "cursorarrow.rays" : "cursorarrow")
            .accessibilityLabel("AutoPress")
    }
}
