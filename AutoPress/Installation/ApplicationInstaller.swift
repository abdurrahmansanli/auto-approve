import Foundation

struct ApplicationInstaller {

    let sourceURL: URL
    let applicationsDirectory: URL

    private let fileManager = FileManager.default

    init(
        sourceURL: URL = Bundle.main.bundleURL,
        applicationsDirectory: URL = URL(fileURLWithPath: "/Applications", isDirectory: true)
    ) {
        self.sourceURL = sourceURL
        self.applicationsDirectory = applicationsDirectory
    }

    var destinationURL: URL {
        applicationsDirectory.appendingPathComponent(sourceURL.lastPathComponent)
    }

    var isAlreadyInstalled: Bool {
        fileManager.fileExists(atPath: destinationURL.path)
    }

    /// Copies next to the destination first, so a failed copy leaves an installed app untouched.
    func install() throws {
        let stagingDirectory = try fileManager.url(
            for: .itemReplacementDirectory,
            in: .userDomainMask,
            appropriateFor: applicationsDirectory,
            create: true
        )
        defer {
            try? fileManager.removeItem(at: stagingDirectory)
        }

        let stagedURL = stagingDirectory.appendingPathComponent(sourceURL.lastPathComponent)
        try fileManager.copyItem(at: sourceURL, to: stagedURL)
        removeQuarantine(from: stagedURL)

        if isAlreadyInstalled {
            _ = try fileManager.replaceItemAt(
                destinationURL,
                withItemAt: stagedURL,
                options: .usingNewMetadataOnly
            )
        } else {
            try fileManager.moveItem(at: stagedURL, to: destinationURL)
        }
    }

    /// The user already approved opening this app. Left in place, the attribute would make macOS
    /// run the installed copy from a temporary location too.
    private func removeQuarantine(from bundleURL: URL) {
        let contents = fileManager.enumerator(at: bundleURL, includingPropertiesForKeys: nil)
        let contentURLs = contents?.compactMap { $0 as? URL } ?? []

        for url in [bundleURL] + contentURLs {
            removexattr(url.path, "com.apple.quarantine", XATTR_NOFOLLOW)
        }
    }
}
