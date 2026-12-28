/// Adds each preset once, switched off, as soon as its app is installed.
struct PresetInstaller {

    var presets = WatchPreset.all
    let installedApplication: (_ bundleIdentifier: String) -> WatchedApplication?

    /// Returns the rules to add and the presets that must not be offered again.
    func newRules(
        existingRules: [WatchRule],
        offeredPresetIDs: Set<String>
    ) -> (rules: [WatchRule], offeredPresetIDs: Set<String>) {
        var rules: [WatchRule] = []
        var offeredPresetIDs = offeredPresetIDs

        for preset in presets where !offeredPresetIDs.contains(preset.id) {
            guard let application = installedApplication(preset.bundleIdentifier) else {
                continue
            }

            offeredPresetIDs.insert(preset.id)

            if !existingRules.contains(where: { isSameWatcher($0, preset) }) {
                rules.append(makeRule(from: preset, application: application))
            }
        }

        return (rules, offeredPresetIDs)
    }

    private func isSameWatcher(_ rule: WatchRule, _ preset: WatchPreset) -> Bool {
        rule.application?.bundleIdentifier == preset.bundleIdentifier
            && KeywordMatcher.normalized(rule.keyword) == KeywordMatcher.normalized(preset.keyword)
    }

    private func makeRule(
        from preset: WatchPreset,
        application: WatchedApplication
    ) -> WatchRule {
        var rule = WatchRule()
        rule.application = application
        rule.keyword = preset.keyword
        rule.matchesWholeLabel = preset.matchesWholeLabel
        rule.pressMode = preset.pressMode
        rule.isEnabled = false
        return rule
    }
}
