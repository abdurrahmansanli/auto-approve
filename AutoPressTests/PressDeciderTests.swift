import XCTest

final class PressDeciderTests: XCTestCase {

    private let button = FoundButton(element: 1, labels: ["Add"], isEnabled: true)

    func testDoesNotPressTheSameAppearanceTwice() {
        var decider = PressDecider<Int>()
        decider.markPressed(1)

        XCTAssertNil(next(&decider, [button]))
    }

    func testPressesAgainAfterButtonDisappears() {
        var decider = PressDecider<Int>()
        decider.markPressed(1)

        XCTAssertNil(next(&decider, []))
        XCTAssertEqual(next(&decider, [button])?.element, 1)
    }

    func testIncompleteScanDoesNotCountAsDisappearing() {
        var decider = PressDecider<Int>()
        decider.markPressed(1)

        XCTAssertNil(next(&decider, [], isCompleteScan: false))
        XCTAssertNil(next(&decider, [button]))
    }

    func testEverySecondModePressesAgain() {
        var decider = PressDecider<Int>()
        decider.markPressed(1)

        XCTAssertEqual(next(&decider, [button], mode: .everySecond)?.element, 1)
    }

    func testSkipsDisabledButton() {
        var decider = PressDecider<Int>()
        let disabledButton = FoundButton(element: 2, labels: ["Add"], isEnabled: false)

        XCTAssertEqual(next(&decider, [disabledButton, button])?.element, 1)
    }

    private func next(
        _ decider: inout PressDecider<Int>,
        _ matches: [FoundButton<Int>],
        mode: PressMode = .oncePerAppearance,
        isCompleteScan: Bool = true
    ) -> FoundButton<Int>? {
        decider.nextButton(among: matches, mode: mode, isCompleteScan: isCompleteScan)
    }
}
