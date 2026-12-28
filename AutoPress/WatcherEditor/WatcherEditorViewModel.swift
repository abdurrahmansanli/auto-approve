import Combine
import Foundation

final class WatcherEditorViewModel: ObservableObject, Identifiable {

    @Published var rule: WatchRule
    @Published var step = EditorStep.application
    @Published private(set) var runningApplications: [WatchedApplication] = []
    @Published private(set) var buttonLabels: [String]?
    @Published private(set) var isListingButtons = false

    let isEditing: Bool

    private let applicationCatalog = ApplicationCatalog()
    private let permission = AccessibilityPermission()
    private let buttonLabelLister = ButtonLabelLister()

    init() {
        rule = WatchRule()
        isEditing = false
        refreshApplications()
    }

    init(editing rule: WatchRule) {
        self.rule = rule
        isEditing = true
        refreshApplications()
    }

    var hasPermission: Bool {
        permission.isGranted
    }

    var canContinue: Bool {
        switch step {
        case .application:
            return rule.application != nil
        case .keyword, .options:
            return rule.isComplete
        }
    }

    var selectableApplications: [WatchedApplication] {
        guard let selected = rule.application,
              !runningApplications.contains(where: {
                  $0.bundleIdentifier == selected.bundleIdentifier
              }) else {
            return runningApplications
        }

        return [selected] + runningApplications
    }

    func refreshApplications() {
        runningApplications = applicationCatalog.runningApplications()
    }

    func goToNextStep() {
        guard canContinue, let nextStep = step.next else {
            return
        }

        step = nextStep
    }

    func goToPreviousStep() {
        guard let previousStep = step.previous else {
            return
        }

        step = previousStep
    }

    func selectApplication(bundleIdentifier: String?) {
        guard let application = selectableApplications.first(where: {
            $0.bundleIdentifier == bundleIdentifier
        }) else {
            return
        }

        select(application)
    }

    func selectApplication(at url: URL) {
        guard let application = applicationCatalog.application(at: url) else {
            return
        }

        select(application)
    }

    func listButtons() {
        guard let application = rule.application, !isListingButtons else {
            return
        }

        isListingButtons = true
        buttonLabelLister.listLabels(in: application) { [weak self] labels in
            guard let self else {
                return
            }

            isListingButtons = false

            if rule.application == application {
                buttonLabels = labels
            }
        }
    }

    func clearButtonList() {
        buttonLabels = nil
    }

    private func select(_ application: WatchedApplication) {
        guard rule.application != application else {
            return
        }

        rule.application = application
        clearButtonList()
    }
}
