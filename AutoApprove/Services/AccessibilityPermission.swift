import ApplicationServices

struct AccessibilityPermission {

    var isGranted: Bool {
        AXIsProcessTrusted()
    }

    /// Adds Auto Approve to the Accessibility list and shows the system prompt.
    func request() {
        let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        AXIsProcessTrustedWithOptions(options)
    }
}
