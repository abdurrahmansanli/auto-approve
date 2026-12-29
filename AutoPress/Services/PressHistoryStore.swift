import Foundation
import os

/// Keeps the latest presses, newest first.
struct PressHistoryStore {

    private static let entriesKey = "pressHistory"

    private let defaults: UserDefaults
    private let limit: Int
    private let logger = Logger(subsystem: "dev.asanli.autopress", category: "PressHistoryStore")

    init(defaults: UserDefaults = .standard, limit: Int = 500) {
        self.defaults = defaults
        self.limit = limit
    }

    func loadEntries() -> [PressHistoryEntry] {
        guard let data = defaults.data(forKey: Self.entriesKey) else {
            return []
        }

        do {
            return try JSONDecoder().decode([PressHistoryEntry].self, from: data)
        } catch {
            logger.error("Could not read the history: \(error.localizedDescription)")
            return []
        }
    }

    /// Returns the entries that are kept.
    func add(_ entry: PressHistoryEntry, to entries: [PressHistoryEntry]) -> [PressHistoryEntry] {
        let keptEntries = Array(([entry] + entries).prefix(limit))

        do {
            defaults.set(try JSONEncoder().encode(keptEntries), forKey: Self.entriesKey)
        } catch {
            logger.error("Could not save the history: \(error.localizedDescription)")
        }

        return keptEntries
    }

    func removeAll() {
        defaults.removeObject(forKey: Self.entriesKey)
    }
}
