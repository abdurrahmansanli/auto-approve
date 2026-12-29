import Foundation

/// Recognizes apps built on Chromium, including Electron apps, by the resources they ship.
struct ChromiumDetector {

    func isChromiumApplication(at bundleURL: URL) -> Bool {
        let frameworksURL = bundleURL.appendingPathComponent("Contents/Frameworks")

        do {
            return try FileManager.default
                .contentsOfDirectory(at: frameworksURL, includingPropertiesForKeys: nil)
                .contains { frameworkURL in
                    FileManager.default.fileExists(
                        atPath: frameworkURL
                            .appendingPathComponent("Resources/chrome_100_percent.pak")
                            .path
                    )
                }
        } catch {
            return false
        }
    }
}
