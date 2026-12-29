import Combine

final class LoginItemViewModel: ObservableObject {

    @Published private(set) var isEnabled: Bool
    @Published private(set) var needsApproval: Bool
    @Published private(set) var errorMessage: String?

    private let loginItemManager = LoginItemManager()

    init() {
        isEnabled = loginItemManager.isEnabled
        needsApproval = loginItemManager.needsApproval
    }

    func refresh() {
        isEnabled = loginItemManager.isEnabled
        needsApproval = loginItemManager.needsApproval
    }

    func setEnabled(_ isEnabled: Bool) {
        do {
            try loginItemManager.setEnabled(isEnabled)
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
        refresh()
    }

    func openSystemSettings() {
        loginItemManager.openSystemSettings()
    }
}
