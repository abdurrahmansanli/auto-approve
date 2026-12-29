import Foundation

struct PressHistoryEntry: Codable, Equatable, Identifiable {

    let id: UUID
    let application: WatchedApplication
    let label: String
    let date: Date

    init(application: WatchedApplication, label: String, date: Date) {
        id = UUID()
        self.application = application
        self.label = label
        self.date = date
    }
}
