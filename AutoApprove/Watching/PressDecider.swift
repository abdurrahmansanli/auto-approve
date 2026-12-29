/// Remembers which buttons were already pressed so each appearance is pressed only once.
struct PressDecider<Element: Hashable> {

    private var pressedElements: Set<Element> = []

    mutating func nextButton(
        among matches: [FoundButton<Element>],
        mode: PressMode,
        isCompleteScan: Bool
    ) -> FoundButton<Element>? {
        if isCompleteScan {
            pressedElements.formIntersection(matches.map(\.element))
        }

        return matches.first { button in
            button.isEnabled
                && (mode == .everySecond || !pressedElements.contains(button.element))
        }
    }

    mutating func markPressed(_ element: Element) {
        pressedElements.insert(element)
    }
}
