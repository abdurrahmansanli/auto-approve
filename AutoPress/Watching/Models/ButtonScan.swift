import ApplicationServices

struct ButtonScan {

    var buttons: [FoundButton<AXUIElement>] = []
    /// False when the app stopped answering or was too large to read in time.
    var isComplete = true
}
