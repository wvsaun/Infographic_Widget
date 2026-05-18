import WidgetKit
import NewsWidgetCore

@available(iOS 17.0, *)
public struct NewsTimelineProvider: AppIntentTimelineProvider {
    public typealias Entry = NewsEntry
    public typealias Intent = IndustrySelectionIntent

    private let service: NewsService
    private let refreshInterval: TimeInterval

    /// - Parameters:
    ///   - service: news fetcher. Defaults to `RSSNewsService()`.
    ///   - refreshInterval: how often WidgetKit is asked to rebuild the
    ///     timeline. Default: 30 minutes.
    public init(
        service: NewsService = RSSNewsService(),
        refreshInterval: TimeInterval = 60 * 30
    ) {
        self.service = service
        self.refreshInterval = refreshInterval
    }

    public func placeholder(in context: Context) -> NewsEntry {
        NewsEntry(date: Date(), report: .placeholder(for: .technology))
    }

    public func snapshot(
        for configuration: IndustrySelectionIntent,
        in context: Context
    ) async -> NewsEntry {
        let industry = configuration.industry.industry
        if context.isPreview {
            return NewsEntry(date: Date(), report: .placeholder(for: industry))
        }
        let report = (try? await service.dailyReport(for: industry, limit: 5))
            ?? .placeholder(for: industry)
        return NewsEntry(date: Date(), report: report)
    }

    public func timeline(
        for configuration: IndustrySelectionIntent,
        in context: Context
    ) async -> Timeline<NewsEntry> {
        let industry = configuration.industry.industry
        let report = (try? await service.dailyReport(for: industry, limit: 5))
            ?? .placeholder(for: industry)
        let now = Date()
        let entry = NewsEntry(date: now, report: report)
        let next = now.addingTimeInterval(refreshInterval)
        return Timeline(entries: [entry], policy: .after(next))
    }
}
