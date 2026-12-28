import ApplicationServices
import Foundation

/// Reads and presses the buttons in another app's windows. Calls block, so keep them off main.
struct AccessibilityScanner {

    private enum Limit {

        static let scanDuration: TimeInterval = 5
        static let messagingTimeout: Float = 1
        static let labelDepth = 3
    }

    private struct ElementDetails {

        let role: String
        let title: String?
        let description: String?
        let help: String?
        let identifier: String?
        let textValue: String?
        let isEnabled: Bool
        let children: [AXUIElement]
    }

    private static let pressableRoles: Set<String> = [
        kAXButtonRole, kAXMenuButtonRole, kAXCheckBoxRole, kAXRadioButtonRole,
        kAXDisclosureTriangleRole, "AXLink"
    ]

    private static let pageRole = "AXWebArea"

    private static let attributeNames = [
        kAXRoleAttribute, kAXTitleAttribute, kAXDescriptionAttribute, kAXHelpAttribute,
        kAXIdentifierAttribute, kAXValueAttribute, kAXEnabledAttribute, kAXChildrenAttribute
    ]

    /// Chromium apps expose their page only after being asked. Electron has its own switch for
    /// that. Other Chromium apps have only the one that screen readers use, which can have side
    /// effects, so it is the fallback. Returns false when the app did not answer.
    func enablePageAccessibility(processIdentifier: pid_t) -> Bool {
        let application = applicationElement(processIdentifier)
        let electronError = AXUIElementSetAttributeValue(
            application,
            "AXManualAccessibility" as CFString,
            kCFBooleanTrue
        )

        guard electronError != .success else {
            return true
        }

        guard electronError != .cannotComplete else {
            return false
        }

        let screenReaderError = AXUIElementSetAttributeValue(
            application,
            "AXEnhancedUserInterface" as CFString,
            kCFBooleanTrue
        )
        return screenReaderError != .cannotComplete
    }

    func scan(processIdentifier: pid_t) -> ButtonScan {
        var scan = ButtonScan()
        var windowsValue: CFTypeRef?
        let windowsError = AXUIElementCopyAttributeValue(
            applicationElement(processIdentifier),
            kAXWindowsAttribute as CFString,
            &windowsValue
        )

        guard windowsError == .success, let windows = windowsValue as? [AXUIElement] else {
            scan.isComplete = windowsError == .noValue || windowsError == .attributeUnsupported
            return scan
        }

        let deadline = Date().addingTimeInterval(Limit.scanDuration)
        var visitedElements = Set<AXUIElement>()
        var currentLevel = windows.map { (element: $0, isInPage: false) }

        while !currentLevel.isEmpty {
            var nextLevel: [(element: AXUIElement, isInPage: Bool)] = []

            for (element, isInPage) in currentLevel
            where visitedElements.insert(element).inserted {
                guard Date() < deadline else {
                    scan.isComplete = false
                    return scan
                }

                guard let details = details(of: element) else {
                    continue
                }

                if Self.pressableRoles.contains(details.role) {
                    let labels = labels(for: details)

                    if !labels.isEmpty {
                        scan.buttons.append(FoundButton(
                            element: element,
                            labels: labels,
                            isEnabled: details.isEnabled
                        ))
                        scan.hasPageButtons = scan.hasPageButtons || isInPage
                    }
                }

                let isPageContent = isInPage || details.role == Self.pageRole
                nextLevel.append(contentsOf: details.children.map { ($0, isPageContent) })
            }

            currentLevel = nextLevel
        }

        return scan
    }

    func press(_ element: AXUIElement) -> Bool {
        let error = AXUIElementPerformAction(element, kAXPressAction as CFString)
        // A press that opens a modal dialog is delivered but often reported as not completed.
        return error == .success || error == .cannotComplete
    }

    private func applicationElement(_ processIdentifier: pid_t) -> AXUIElement {
        let element = AXUIElementCreateApplication(processIdentifier)
        AXUIElementSetMessagingTimeout(element, Limit.messagingTimeout)
        return element
    }

    private func details(of element: AXUIElement) -> ElementDetails? {
        AXUIElementSetMessagingTimeout(element, Limit.messagingTimeout)
        var copiedValues: CFArray?
        let error = AXUIElementCopyMultipleAttributeValues(
            element,
            Self.attributeNames as CFArray,
            AXCopyMultipleAttributeOptions(),
            &copiedValues
        )

        guard error == .success,
              let values = copiedValues as? [Any],
              values.count == Self.attributeNames.count else {
            return nil
        }

        let valuesByName = Dictionary(
            zip(Self.attributeNames, values),
            uniquingKeysWith: { first, _ in first }
        )

        return ElementDetails(
            role: valuesByName[kAXRoleAttribute] as? String ?? "",
            title: valuesByName[kAXTitleAttribute] as? String,
            description: valuesByName[kAXDescriptionAttribute] as? String,
            help: valuesByName[kAXHelpAttribute] as? String,
            identifier: valuesByName[kAXIdentifierAttribute] as? String,
            textValue: valuesByName[kAXValueAttribute] as? String,
            isEnabled: valuesByName[kAXEnabledAttribute] as? Bool ?? true,
            children: valuesByName[kAXChildrenAttribute] as? [AXUIElement] ?? []
        )
    }

    /// Tooltips and identifiers are used only when the button has no visible or spoken label.
    private func labels(for details: ElementDetails) -> [String] {
        let ownLabels = nonEmpty([details.title, details.description])

        guard ownLabels.isEmpty else {
            return ownLabels
        }

        let innerText = text(inside: details.children, remainingDepth: Limit.labelDepth)
            .joined(separator: " ")

        guard innerText.isEmpty else {
            return [innerText]
        }

        return Array(nonEmpty([details.help, details.identifier]).prefix(1))
    }

    private func text(inside elements: [AXUIElement], remainingDepth: Int) -> [String] {
        guard remainingDepth > 0 else {
            return []
        }

        return elements.flatMap { element -> [String] in
            guard let details = details(of: element) else {
                return []
            }

            let ownText = nonEmpty([details.textValue, details.title, details.description])

            guard let firstText = ownText.first else {
                return text(inside: details.children, remainingDepth: remainingDepth - 1)
            }

            return [firstText]
        }
    }

    private func nonEmpty(_ candidates: [String?]) -> [String] {
        candidates.compactMap { candidate in
            let trimmed = candidate?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return trimmed.isEmpty ? nil : trimmed
        }
    }
}
