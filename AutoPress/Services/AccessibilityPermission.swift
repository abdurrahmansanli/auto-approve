import ApplicationServices

struct AccessibilityPermission {

    var isGranted: Bool {
        AXIsProcessTrusted()
    }

    /// Adds AutoPress to the Accessibility list and shows the system prompt.
    func request() {
        let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        AXIsProcessTrustedWithOptions(options)
    }
}
