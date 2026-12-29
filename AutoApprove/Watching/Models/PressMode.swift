import Foundation

enum PressMode: String, Codable, CaseIterable {

    case oncePerAppearance
    case everySecond
    case onceThenStop

    var title: String {
        switch self {
        case .oncePerAppearance:
            return String(
                localized: "pressMode.oncePerAppearance",
                defaultValue: "Once each time it appears"
            )
        case .everySecond:
            return String(
                localized: "pressMode.everySecond",
                defaultValue: "Every second while it’s there"
            )
        case .onceThenStop:
            return String(
                localized: "pressMode.onceThenStop",
                defaultValue: "Once, then stop watching"
            )
        }
    }
}
