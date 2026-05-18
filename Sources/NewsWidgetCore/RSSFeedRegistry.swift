import Foundation

public struct RSSFeed: Sendable, Hashable {
    public let name: String
    public let url: URL

    public init(name: String, url: URL) {
        self.name = name
        self.url = url
    }
}

/// Maps industries to their RSS feeds.
///
/// Defaults can be overridden per-industry by calling
/// `RSSFeedRegistry.shared.register(_:for:)` at app launch.
public final class RSSFeedRegistry: @unchecked Sendable {
    public static let shared = RSSFeedRegistry()

    private let lock = NSLock()
    private var overrides: [Industry: [RSSFeed]] = [:]

    public init() {}

    public func feeds(for industry: Industry) -> [RSSFeed] {
        lock.lock(); defer { lock.unlock() }
        if let custom = overrides[industry], !custom.isEmpty {
            return custom
        }
        return Self.defaultFeeds[industry] ?? Self.defaultFeeds[.general] ?? []
    }

    public func register(_ feeds: [RSSFeed], for industry: Industry) {
        lock.lock(); defer { lock.unlock() }
        overrides[industry] = feeds
    }

    public func reset(_ industry: Industry) {
        lock.lock(); defer { lock.unlock() }
        overrides.removeValue(forKey: industry)
    }

    private static let defaultFeeds: [Industry: [RSSFeed]] = [
        .technology: [
            RSSFeed(name: "TechCrunch", url: URL(string: "https://techcrunch.com/feed/")!),
            RSSFeed(name: "Ars Technica", url: URL(string: "https://feeds.arstechnica.com/arstechnica/index")!),
            RSSFeed(name: "The Verge", url: URL(string: "https://www.theverge.com/rss/index.xml")!)
        ],
        .finance: [
            RSSFeed(name: "MarketWatch", url: URL(string: "https://feeds.content.dowjones.io/public/rss/mw_topstories")!),
            RSSFeed(name: "Investing.com", url: URL(string: "https://www.investing.com/rss/news.rss")!)
        ],
        .healthcare: [
            RSSFeed(name: "STAT News", url: URL(string: "https://www.statnews.com/feed/")!),
            RSSFeed(name: "MedPage Today", url: URL(string: "https://www.medpagetoday.com/rss/headlines.xml")!)
        ],
        .energy: [
            RSSFeed(name: "OilPrice", url: URL(string: "https://oilprice.com/rss/main")!),
            RSSFeed(name: "Renewable Energy World", url: URL(string: "https://www.renewableenergyworld.com/feed/")!)
        ],
        .realEstate: [
            RSSFeed(name: "Inman", url: URL(string: "https://www.inman.com/feed/")!),
            RSSFeed(name: "HousingWire", url: URL(string: "https://www.housingwire.com/feed/")!)
        ],
        .retail: [
            RSSFeed(name: "Retail Dive", url: URL(string: "https://www.retaildive.com/feeds/news/")!),
            RSSFeed(name: "RetailWire", url: URL(string: "https://retailwire.com/feed/")!)
        ],
        .manufacturing: [
            RSSFeed(name: "IndustryWeek", url: URL(string: "https://www.industryweek.com/rss.xml")!),
            RSSFeed(name: "Manufacturing.net", url: URL(string: "https://www.manufacturing.net/rss.xml")!)
        ],
        .automotive: [
            RSSFeed(name: "Electrek", url: URL(string: "https://electrek.co/feed/")!),
            RSSFeed(name: "Autoblog", url: URL(string: "https://www.autoblog.com/rss.xml")!)
        ],
        .media: [
            RSSFeed(name: "Variety", url: URL(string: "https://variety.com/feed/")!),
            RSSFeed(name: "Adweek", url: URL(string: "https://www.adweek.com/feed/")!)
        ],
        .sports: [
            RSSFeed(name: "ESPN", url: URL(string: "https://www.espn.com/espn/rss/news")!),
            RSSFeed(name: "BBC Sport", url: URL(string: "https://feeds.bbci.co.uk/sport/rss.xml")!)
        ],
        .politics: [
            RSSFeed(name: "Politico", url: URL(string: "https://www.politico.com/rss/politics08.xml")!),
            RSSFeed(name: "The Hill", url: URL(string: "https://thehill.com/news/feed/")!)
        ],
        .science: [
            RSSFeed(name: "ScienceDaily", url: URL(string: "https://www.sciencedaily.com/rss/all.xml")!),
            RSSFeed(name: "Phys.org", url: URL(string: "https://phys.org/rss-feed/")!)
        ],
        .education: [
            RSSFeed(name: "EdSurge", url: URL(string: "https://www.edsurge.com/articles_rss")!),
            RSSFeed(name: "Inside Higher Ed", url: URL(string: "https://www.insidehighered.com/rss.xml")!)
        ],
        .agriculture: [
            RSSFeed(name: "AgWeb", url: URL(string: "https://www.agweb.com/rss.xml")!),
            RSSFeed(name: "Successful Farming", url: URL(string: "https://www.agriculture.com/feeds/all-content")!)
        ],
        .travel: [
            RSSFeed(name: "Skift", url: URL(string: "https://skift.com/feed/")!),
            RSSFeed(name: "Travel Weekly", url: URL(string: "https://www.travelweekly.com/RSS/Articles/Latest")!)
        ],
        .general: [
            RSSFeed(name: "BBC", url: URL(string: "https://feeds.bbci.co.uk/news/rss.xml")!),
            RSSFeed(name: "NPR", url: URL(string: "https://feeds.npr.org/1001/rss.xml")!),
            RSSFeed(name: "Reuters World", url: URL(string: "https://feeds.reuters.com/Reuters/worldNews")!)
        ]
    ]
}
