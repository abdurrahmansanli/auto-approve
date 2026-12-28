import AppKit
import SwiftUI

struct ApplicationIconView: View {

    let application: WatchedApplication
    let size: CGFloat

    var body: some View {
        Image(nsImage: icon)
            .resizable()
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }

    private var icon: NSImage {
        guard let url = NSWorkspace.shared.urlForApplication(
            withBundleIdentifier: application.bundleIdentifier
        ) else {
            return NSWorkspace.shared.icon(for: .application)
        }

        return NSWorkspace.shared.icon(forFile: url.path)
    }
}
