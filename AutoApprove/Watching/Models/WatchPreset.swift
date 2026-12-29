/// A watcher that Auto Approve adds when its app is installed.
struct WatchPreset {

    /// Stays the same across releases, so a preset the user removed is not added again.
    let id: String
    let bundleIdentifier: String
    let keyword: String
    var matchesWholeLabel = false
    var pressMode = PressMode.oncePerAppearance

    static let all = [
        WatchPreset(
            id: "claude.apply",
            bundleIdentifier: "com.anthropic.claudefordesktop",
            keyword: "Apply"
        ),
        WatchPreset(
            id: "claude.alwaysAllow",
            bundleIdentifier: "com.anthropic.claudefordesktop",
            keyword: "Always allow"
        ),
        WatchPreset(
            id: "claude.allow",
            bundleIdentifier: "com.anthropic.claudefordesktop",
            keyword: "Allow"
        ),
        WatchPreset(
            id: "claude.tryAgain",
            bundleIdentifier: "com.anthropic.claudefordesktop",
            keyword: "Try again"
        ),
        WatchPreset(
            id: "chatgpt.allow",
            bundleIdentifier: "com.openai.codex",
            keyword: "Allow"
        ),
        WatchPreset(
            id: "chatgpt.allow.turkish",
            bundleIdentifier: "com.openai.codex",
            keyword: "İzin ver"
        )
    ]
}
