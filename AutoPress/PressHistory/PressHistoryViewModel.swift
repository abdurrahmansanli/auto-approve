import Combine
import Foundation

final class PressHistoryViewModel: ObservableObject {

    @Published private(set) var entries: [PressHistoryEntry]

    private let store = PressHistoryStore()

    init() {
        entries = store.loadEntries()
    }

    var days: [PressHistoryDay] {
        PressHistoryDay.days(from: entries)
    }

    func add(_ entry: PressHistoryEntry) {
        entries = store.add(entry, to: entries)
    }

    func clear() {
        store.removeAll()
        entries = []
    }

    func title(for day: PressHistoryDay) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.doesRelativeDateFormatting = true
        return formatter.string(from: day.id)
    }

    func timeText(for entry: PressHistoryEntry) -> String {
        entry.date.formatted(date: .omitted, time: .standard)
    }
}
