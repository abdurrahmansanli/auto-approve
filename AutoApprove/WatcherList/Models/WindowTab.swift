import Foundation

enum WindowTab: CaseIterable {

    case watchers
    case history

    var title: String {
        switch self {
        case .watchers:
            return String(localized: "tab.watchers", defaultValue: "Watchers")
        case .history:
            return String(localized: "tab.history", defaultValue: "History")
        }
    }
}
