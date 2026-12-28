import Foundation
import os

struct WatchRuleStore {

    private enum Key {

        static let rules = "watchRules"
        static let singleRule = "watchRule"
        static let singleRuleIsWatching = "isWatching"
        static let offeredPresetIDs = "offeredPresetIDs"
    }

    private let defaults: UserDefaults
    private let logger = Logger(subsystem: "dev.asanli.autopress", category: "WatchRuleStore")

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var hasSavedSettings: Bool {
        [Key.rules, Key.singleRule, Key.offeredPresetIDs].contains {
            defaults.object(forKey: $0) != nil
        }
    }

    func loadRules() -> [WatchRule] {
        guard let data = defaults.data(forKey: Key.rules) else {
            return loadSingleRule()
        }

        return decode([WatchRule].self, from: data) ?? []
    }

    func saveRules(_ rules: [WatchRule]) {
        do {
            defaults.set(try JSONEncoder().encode(rules), forKey: Key.rules)
        } catch {
            logger.error("Could not save the rules: \(error.localizedDescription)")
        }
    }

    func loadOfferedPresetIDs() -> Set<String> {
        Set(defaults.stringArray(forKey: Key.offeredPresetIDs) ?? [])
    }

    func saveOfferedPresetIDs(_ presetIDs: Set<String>) {
        defaults.set(presetIDs.sorted(), forKey: Key.offeredPresetIDs)
    }

    /// Version 1.0 supported one rule and stored it separately from its on/off state.
    private func loadSingleRule() -> [WatchRule] {
        guard let data = defaults.data(forKey: Key.singleRule),
              var rule = decode(WatchRule.self, from: data),
              rule.isComplete else {
            return []
        }

        rule.isEnabled = defaults.bool(forKey: Key.singleRuleIsWatching)
        saveRules([rule])
        return [rule]
    }

    private func decode<Value: Decodable>(_ type: Value.Type, from data: Data) -> Value? {
        do {
            return try JSONDecoder().decode(type, from: data)
        } catch {
            logger.error("Could not read saved rules: \(error.localizedDescription)")
            return nil
        }
    }
}
