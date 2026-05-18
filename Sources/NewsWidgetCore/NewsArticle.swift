import Foundation

public struct NewsArticle: Codable, Sendable, Identifiable, Hashable {
    public let id: String
    public let title: String
    public let summary: String?
    public let link: URL?
    public let source: String
    public let publishedAt: Date

    public init(
        id: String,
        title: String,
        summary: String? = nil,
        link: URL? = nil,
        source: String,
        publishedAt: Date
    ) {
        self.id = id
        self.title = title
        self.summary = summary
        self.link = link
        self.source = source
        self.publishedAt = publishedAt
    }
}
