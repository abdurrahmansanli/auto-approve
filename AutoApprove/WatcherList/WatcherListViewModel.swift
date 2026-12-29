import Combine
import Foundation

final class WatcherListViewModel: ObservableObject {

    @Published private(set) var rules: [WatchRule]
    @Published private(set) var hasPermission: Bool
    @Published private var states: [WatchRule.ID: WatcherState] = [:]

    let history = PressHistoryViewModel()

    private let permission = AccessibilityPermission()
    private let ruleStore = WatchRuleStore()
    private var runningWatchers: [WatchRule.ID: RunningWatcher] = [:]
    private var cancellables = Set<AnyCancellable>()

    init() {
        rules = ruleStore.loadRules()
        hasPermission = permission.isGranted
        addNewPresets()
        bindPermission()
    }

    var ruleGroups: [WatchRuleGroup] {
        WatchRuleGroup.groups(from: rules)
    }

    var isAnyWatcherEnabled: AnyPublisher<Bool, Never> {
        $rules
            .map { $0.contains(where: \.isEnabled) }
            .removeDuplicates()
            .eraseToAnyPublisher()
    }

    var creditText: String {
        let version = Bundle.main.object(
            forInfoDictionaryKey: "CFBundleShortVersionString"
        ) as? String ?? ""
        return String(
            localized: "list.credit",
            defaultValue: "Auto Approve \(version), made by Abdurrahman Sanli"
        )
    }

    func startEnabledWatchers() {
        rules.filter(\.isEnabled).forEach(startWatcher)
    }

    func requestPermission() {
        permission.request()
    }

    /// Adds the rule, or replaces the one it was edited from.
    func save(_ rule: WatchRule) {
        guard let index = rules.firstIndex(where: { $0.id == rule.id }) else {
            rules.append(rule)
            ruleStore.saveRules(rules)
            applyEnabledState(of: rule)
            return
        }

        guard rules[index] != rule else {
            return
        }

        rules[index] = rule
        ruleStore.saveRules(rules)
        applyEnabledState(of: rule)
    }

    func setEnabled(_ isEnabled: Bool, ruleID: WatchRule.ID) {
        guard var rule = rules.first(where: { $0.id == ruleID }) else {
            return
        }

        rule.isEnabled = isEnabled
        save(rule)
    }

    func remove(ruleID: WatchRule.ID) {
        stopWatcher(ruleID: ruleID)
        states[ruleID] = nil
        rules.removeAll { $0.id == ruleID }
        ruleStore.saveRules(rules)
    }

    /// Shows the last press unless there is a problem to report.
    func statusText(for rule: WatchRule) -> String {
        guard rule.isEnabled else {
            return lastPressText(for: rule)
                ?? String(localized: "status.off", defaultValue: "Off")
        }

        switch states[rule.id]?.lastEvent {
        case .permissionMissing:
            return String(
                localized: "status.permissionMissing",
                defaultValue: "Waiting for Accessibility permission"
            )
        case .applicationNotRunning:
            return String(
                localized: "status.applicationNotRunning",
                defaultValue: "Waiting for \(rule.applicationName) to open"
            )
        case .scanIncomplete:
            return String(
                localized: "status.scanIncomplete",
                defaultValue: """
                \(rule.applicationName) is slow to answer, so some buttons may be missed
                """
            )
        case .pressFailed(let label):
            return String(
                localized: "status.pressFailed",
                defaultValue: "Found “\(label)” but could not press it"
            )
        case .searching, .pressed, nil:
            return lastPressText(for: rule)
                ?? String(localized: "status.watching", defaultValue: "Watching")
        }
    }

    private func lastPressText(for rule: WatchRule) -> String? {
        guard let lastPress = states[rule.id]?.lastPress else {
            return nil
        }

        let time = lastPress.date.formatted(date: .omitted, time: .standard)
        return String(
            localized: "status.lastPress",
            defaultValue: "Last pressed “\(lastPress.label)” at \(time)"
        )
    }

    private func addNewPresets() {
        let offeredPresetIDs = ruleStore.loadOfferedPresetIDs()
        let presetInstaller = PresetInstaller(
            installedApplication: ApplicationCatalog().installedApplication(bundleIdentifier:)
        )
        let result = presetInstaller.newRules(
            existingRules: rules,
            offeredPresetIDs: offeredPresetIDs
        )

        if !result.rules.isEmpty {
            rules += result.rules
            ruleStore.saveRules(rules)
        }

        if result.offeredPresetIDs != offeredPresetIDs {
            ruleStore.saveOfferedPresetIDs(result.offeredPresetIDs)
        }
    }

    private func bindPermission() {
        Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.refreshPermission()
            }
            .store(in: &cancellables)
    }

    private func refreshPermission() {
        let isGranted = permission.isGranted

        if hasPermission != isGranted {
            hasPermission = isGranted
        }
    }

    private func applyEnabledState(of rule: WatchRule) {
        if rule.isEnabled {
            startWatcher(for: rule)
        } else {
            stopWatcher(ruleID: rule.id)
        }
    }

    private func startWatcher(for rule: WatchRule) {
        stopWatcher(ruleID: rule.id)
        states[rule.id, default: WatcherState()].lastEvent = nil

        let watcher = ButtonWatcher()
        let eventSubscription = watcher.events
            .receive(on: DispatchQueue.main)
            .sink { [weak self] event in
                self?.handle(event, ruleID: rule.id)
            }
        runningWatchers[rule.id] = RunningWatcher(
            watcher: watcher,
            eventSubscription: eventSubscription
        )
        watcher.start(rule: rule)
    }

    private func stopWatcher(ruleID: WatchRule.ID) {
        guard let runningWatcher = runningWatchers.removeValue(forKey: ruleID) else {
            return
        }

        runningWatcher.eventSubscription.cancel()
        runningWatcher.watcher.stop()
    }

    private func addToHistory(_ press: PressRecord, application: WatchedApplication?) {
        guard let application else {
            return
        }

        history.add(PressHistoryEntry(
            application: application,
            label: press.label,
            date: press.date
        ))
    }

    private func handle(_ event: WatchEvent, ruleID: WatchRule.ID) {
        guard let rule = rules.first(where: { $0.id == ruleID }) else {
            return
        }

        if case .pressed(let label) = event {
            let press = PressRecord(label: label, date: Date())
            states[ruleID, default: WatcherState()].lastPress = press
            addToHistory(press, application: rule.application)

            if rule.pressMode == .onceThenStop {
                setEnabled(false, ruleID: ruleID)
            }
        }

        if states[ruleID]?.lastEvent != event {
            states[ruleID, default: WatcherState()].lastEvent = event
        }
    }
}
