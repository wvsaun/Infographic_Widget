import Foundation

/// Anything that can produce a `DailyNewsReport` for an industry.
///
/// Conform your own type if you want to back the widget with a paid
/// news API, a server you control, or cached on-device data.
public protocol NewsService: Sendable {
    func dailyReport(for industry: Industry, limit: Int) async throws -> DailyNewsReport
}

/// Default `NewsService` implementation that fans out to the RSS feeds
/// registered in `RSSFeedRegistry` for an industry, deduplicates, and
/// returns the most recent stories.
public final class RSSNewsService: NewsService {
    public enum ServiceError: Error {
        case noFeedsConfigured(Industry)
        case allFeedsFailed(industry: Industry, underlying: [Error])
    }

    private let registry: RSSFeedRegistry
    private let session: URLSession
    private let recencyWindow: TimeInterval

    /// - Parameters:
    ///   - registry: where industry → feed lookups come from.
    ///   - session: URL session used for fetches (override for tests).
    ///   - recencyWindow: stories older than this are dropped unless no
    ///     recent stories are available. Default: 24 hours.
    public init(
        registry: RSSFeedRegistry = .shared,
        session: URLSession = .shared,
        recencyWindow: TimeInterval = 60 * 60 * 24
    ) {
        self.registry = registry
        self.session = session
        self.recencyWindow = recencyWindow
    }

    public func dailyReport(for industry: Industry, limit: Int = 5) async throws -> DailyNewsReport {
        let feeds = registry.feeds(for: industry)
        guard !feeds.isEmpty else {
            throw ServiceError.noFeedsConfigured(industry)
        }

        let results = await withTaskGroup(
            of: Result<[NewsArticle], Error>.self,
            returning: [Result<[NewsArticle], Error>].self
        ) { group in
            for feed in feeds {
                group.addTask { [session] in
                    do {
                        let (data, _) = try await session.data(from: feed.url)
                        let parser = RSSParser(sourceName: feed.name)
                        return .success(try parser.parse(data: data))
                    } catch {
                        return .failure(error)
                    }
                }
            }
            var collected: [Result<[NewsArticle], Error>] = []
            for await result in group {
                collected.append(result)
            }
            return collected
        }

        var articles: [NewsArticle] = []
        var errors: [Error] = []
        for result in results {
            switch result {
            case .success(let items): articles.append(contentsOf: items)
            case .failure(let error): errors.append(error)
            }
        }

        guard !articles.isEmpty else {
            throw ServiceError.allFeedsFailed(industry: industry, underlying: errors)
        }

        let deduped = Self.dedupe(articles)
        let now = Date()
        let cutoff = now.addingTimeInterval(-recencyWindow)
        let recent = deduped.filter { $0.publishedAt >= cutoff }
        let pool = (recent.isEmpty ? deduped : recent).sorted { $0.publishedAt > $1.publishedAt }
        let top = Array(pool.prefix(max(limit, 1)))

        return DailyNewsReport(
            industry: industry,
            generatedAt: now,
            headline: top.first,
            topStories: top
        )
    }

    private static func dedupe(_ articles: [NewsArticle]) -> [NewsArticle] {
        var seen = Set<String>()
        var out: [NewsArticle] = []
        out.reserveCapacity(articles.count)
        for article in articles {
            let key = article.link?.absoluteString ?? article.id
            if seen.insert(key).inserted {
                out.append(article)
            }
        }
        return out
    }
}
