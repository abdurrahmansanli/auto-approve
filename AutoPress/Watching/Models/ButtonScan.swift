import ApplicationServices

struct ButtonScan {

    var buttons: [FoundButton<AXUIElement>] = []
    /// False when the app stopped answering or was too large to read in time.
    var isComplete = true
    /// Whether any of the buttons belong to a web page, as they do in Chromium apps.
    var hasPageButtons = false
    /// True while a Chromium app has not exposed the buttons on its page yet.
    var isAwaitingPage = false
}
