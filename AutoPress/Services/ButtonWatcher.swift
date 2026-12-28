import ApplicationServices
import Combine
import os

/// Checks one rule's app every second on a background queue and presses the matching button.
final class ButtonWatcher {

    let events = PassthroughSubject<WatchEvent, Never>()

    private let queue = DispatchQueue(label: "dev.asanli.autopress.watcher", qos: .utility)
    private let isActive = OSAllocatedUnfairLock(initialState: false)
    private let scanner = AccessibilityScanner()
    private let permission = AccessibilityPermission()
    private let applicationScanner = ApplicationScanner()

    private var timer: DispatchSourceTimer?
    private var pressDecider = PressDecider<AXUIElement>()

    deinit {
        timer?.cancel()
    }

    func start(rule: WatchRule) {
        isActive.withLock { $0 = true }
        queue.async { [weak self] in
            self?.startTimer(rule: rule)
        }
    }

    func stop() {
        isActive.withLock { $0 = false }
        queue.async { [weak self] in
            self?.cancelTimer()
        }
    }

    private func startTimer(rule: WatchRule) {
        cancelTimer()
        pressDecider = PressDecider()

        let timer = DispatchSource.makeTimerSource(queue: queue)
        timer.schedule(deadline: .now(), repeating: 1, leeway: .milliseconds(100))
        timer.setEventHandler { [weak self] in
            self?.checkApplication(rule: rule)
        }
        timer.resume()
        self.timer = timer
    }

    private func cancelTimer() {
        timer?.cancel()
        timer = nil
    }

    private func checkApplication(rule: WatchRule) {
        guard let application = rule.application else {
            return
        }

        guard permission.isGranted else {
            events.send(.permissionMissing)
            return
        }

        let runningScan = applicationScanner.scan(application)
        let scan = runningScan ?? ButtonScan()
        let matcher = KeywordMatcher(
            keyword: rule.keyword,
            matchesWholeLabel: rule.matchesWholeLabel
        )
        let button = pressDecider.nextButton(
            among: matcher.matches(in: scan.buttons),
            mode: rule.pressMode,
            isCompleteScan: scan.isComplete
        )

        guard isActive.withLock({ $0 }) else {
            return
        }

        guard let button else {
            let idleEvent: WatchEvent = scan.isComplete ? .searching : .scanIncomplete
            events.send(runningScan == nil ? .applicationNotRunning : idleEvent)
            return
        }

        press(button, mode: rule.pressMode)
    }

    private func press(_ button: FoundButton<AXUIElement>, mode: PressMode) {
        let label = button.labels.first ?? ""

        guard scanner.press(button.element) else {
            events.send(.pressFailed(label: label))
            return
        }

        pressDecider.markPressed(button.element)

        if mode == .onceThenStop {
            isActive.withLock { $0 = false }
            cancelTimer()
        }

        events.send(.pressed(label: label))
    }
}
