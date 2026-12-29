import Foundation

struct PressHistoryDay: Identifiable, Equatable {

    /// The start of the day.
    let id: Date
    private(set) var entries: [PressHistoryEntry]

    /// Expects the newest entry first and keeps that order.
    static func days(
        from entries: [PressHistoryEntry],
        calendar: Calendar = .current
    ) -> [PressHistoryDay] {
        entries.reduce(into: []) { days, entry in
            let startOfDay = calendar.startOfDay(for: entry.date)

            if let index = days.firstIndex(where: { $0.id == startOfDay }) {
                days[index].entries.append(entry)
            } else {
                days.append(PressHistoryDay(id: startOfDay, entries: [entry]))
            }
        }
    }
}
