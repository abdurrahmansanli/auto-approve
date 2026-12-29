import Foundation

enum EditorStep: Int, CaseIterable {

    case application
    case keyword
    case options

    var next: EditorStep? {
        EditorStep(rawValue: rawValue + 1)
    }

    var previous: EditorStep? {
        EditorStep(rawValue: rawValue - 1)
    }

    var title: String {
        switch self {
        case .application:
            return String(localized: "editor.step.application", defaultValue: "App")
        case .keyword:
            return String(localized: "editor.step.keyword", defaultValue: "Keyword")
        case .options:
            return String(localized: "editor.step.options", defaultValue: "Options")
        }
    }

    var question: String {
        switch self {
        case .application:
            return String(
                localized: "editor.question.application",
                defaultValue: "Which app should Auto Approve watch?"
            )
        case .keyword:
            return String(
                localized: "editor.question.keyword",
                defaultValue: "Which button should it press?"
            )
        case .options:
            return String(
                localized: "editor.question.options",
                defaultValue: "How should it press the button?"
            )
        }
    }
}
