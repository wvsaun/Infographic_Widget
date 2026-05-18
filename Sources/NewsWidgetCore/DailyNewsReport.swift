import Foundation

/// A snapshot of the news for a single industry, ready to render in a widget.
public struct DailyNewsReport: Codable, Sendable, Hashable {
    public let industry: Industry
    public let generatedAt: Date
    public let headline: NewsArticle?
    public let topStories: [NewsArticle]

    public init(
        industry: Industry,
        generatedAt: Date,
        headline: NewsArticle?,
        topStories: [NewsArticle]
    ) {
        self.industry = industry
        self.generatedAt = generatedAt
        self.headline = headline
        self.topStories = topStories
    }

    /// A static report used for widget previews and offline fallbacks.
    public static func placeholder(for industry: Industry) -> DailyNewsReport {
        let now = Date()
        let stories = (0..<5).map { idx in
            NewsArticle(
                id: "placeholder-\(industry.rawValue)-\(idx)",
                title: "Top \(industry.displayName.lowercased()) story #\(idx + 1)",
                summary: "Today's headline summary will appear here.",
                link: nil,
                source: "Preview",
                publishedAt: now
            )
        }
        return DailyNewsReport(
            industry: industry,
            generatedAt: now,
            headline: stories.first,
            topStories: stories
        )
    }
}
