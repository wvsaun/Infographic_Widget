import AppIntents
import NewsWidgetCore

/// The configuration intent shown when the user long-presses the widget
/// to pick which industry's news to display.
@available(iOS 17.0, *)
public struct IndustrySelectionIntent: WidgetConfigurationIntent {
    public static var title: LocalizedStringResource = "Select Industry"
    public static var description = IntentDescription("Choose the industry you want daily news for.")

    @Parameter(title: "Industry", default: IndustryAppEntity.technology)
    public var industry: IndustryAppEntity

    public init() {}

    public init(industry: IndustryAppEntity) {
        self.industry = industry
    }
}

@available(iOS 17.0, *)
public struct IndustryAppEntity: AppEntity {
    public static var typeDisplayRepresentation: TypeDisplayRepresentation = "Industry"
    public static var defaultQuery = IndustryQuery()

    public var id: String
    public var displayName: String

    public var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(displayName)")
    }

    public init(id: String, displayName: String) {
        self.id = id
        self.displayName = displayName
    }

    public init(_ industry: Industry) {
        self.id = industry.rawValue
        self.displayName = industry.displayName
    }

    public var industry: Industry {
        Industry(rawValue: id) ?? .general
    }

    public static let technology = IndustryAppEntity(.technology)
}

@available(iOS 17.0, *)
public struct IndustryQuery: EntityQuery {
    public init() {}

    public func entities(for identifiers: [IndustryAppEntity.ID]) async throws -> [IndustryAppEntity] {
        identifiers.compactMap { id in
            Industry(rawValue: id).map(IndustryAppEntity.init)
        }
    }

    public func suggestedEntities() async throws -> [IndustryAppEntity] {
        Industry.allCases.map(IndustryAppEntity.init)
    }

    public func defaultResult() async -> IndustryAppEntity? {
        IndustryAppEntity(.technology)
    }
}
