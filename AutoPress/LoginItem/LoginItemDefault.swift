import Foundation
import os

/// Turns on opening at login for new users, once, so that switching it off later sticks.
struct LoginItemDefault {

    private static let isAppliedKey = "isLoginItemDefaultApplied"

    private let defaults: UserDefaults
    private let isInApplications: Bool
    private let enableLoginItem: () throws -> Void
    private let logger = Logger(subsystem: "dev.asanli.autopress", category: "LoginItemDefault")

    init(
        defaults: UserDefaults = .standard,
        isInApplications: Bool = InstallLocation.current.isInApplications,
        enableLoginItem: @escaping () throws -> Void = { try LoginItemManager().setEnabled(true) }
    ) {
        self.defaults = defaults
        self.isInApplications = isInApplications
        self.enableLoginItem = enableLoginItem
    }

    func applyOnFirstLaunch() {
        guard !defaults.bool(forKey: Self.isAppliedKey) else {
            return
        }

        defaults.set(true, forKey: Self.isAppliedKey)

        guard isInApplications, !WatchRuleStore(defaults: defaults).hasSavedSettings else {
            return
        }

        do {
            try enableLoginItem()
        } catch {
            logger.error("Could not open at login: \(error.localizedDescription)")
        }
    }
}
