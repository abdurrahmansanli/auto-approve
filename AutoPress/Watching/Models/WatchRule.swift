import Foundation

struct WatchRule: Codable, Equatable, Identifiable {

    let id: UUID
    var application: WatchedApplication?
    var keyword = ""
    var matchesWholeLabel = false
    var pressMode = PressMode.oncePerAppearance
    var isEnabled = true

    var isComplete: Bool {
        application != nil && !trimmedKeyword.isEmpty
    }

    var applicationName: String {
        application?.name ?? ""
    }

    var trimmedKeyword: String {
        keyword.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    init() {
        id = UUID()
    }

    /// Rules saved by version 1.0 have no `id` or `isEnabled`.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        application = try container.decodeIfPresent(
            WatchedApplication.self,
            forKey: .application
        )
        keyword = try container.decode(String.self, forKey: .keyword)
        matchesWholeLabel = try container.decode(Bool.self, forKey: .matchesWholeLabel)
        pressMode = try container.decode(PressMode.self, forKey: .pressMode)
        isEnabled = try container.decodeIfPresent(Bool.self, forKey: .isEnabled) ?? false
    }
}
