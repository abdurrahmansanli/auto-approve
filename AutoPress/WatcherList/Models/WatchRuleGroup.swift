/// The watchers of one app, in the order they were added.
struct WatchRuleGroup: Identifiable, Equatable {

    let id: String
    let application: WatchedApplication
    private(set) var rules: [WatchRule]

    /// Keeps the apps in the order their first watcher was added.
    static func groups(from rules: [WatchRule]) -> [WatchRuleGroup] {
        rules.reduce(into: []) { groups, rule in
            guard let application = rule.application else {
                return
            }

            let id = application.bundleIdentifier

            if let index = groups.firstIndex(where: { $0.id == id }) {
                groups[index].rules.append(rule)
            } else {
                groups.append(WatchRuleGroup(id: id, application: application, rules: [rule]))
            }
        }
    }
}
