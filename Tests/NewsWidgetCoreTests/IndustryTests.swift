import XCTest
@testable import NewsWidgetCore

final class IndustryTests: XCTestCase {
    func testAllIndustriesHaveDisplayMetadata() {
        for industry in Industry.allCases {
            XCTAssertFalse(industry.displayName.isEmpty, "\(industry) missing displayName")
            XCTAssertFalse(industry.systemIcon.isEmpty, "\(industry) missing systemIcon")
        }
    }

    func testReportRoundTripCoding() throws {
        let report = DailyNewsReport.placeholder(for: .finance)
        let data = try JSONEncoder().encode(report)
        let decoded = try JSONDecoder().decode(DailyNewsReport.self, from: data)
        XCTAssertEqual(decoded.industry, .finance)
        XCTAssertEqual(decoded.topStories.count, report.topStories.count)
    }

    func testRegistryFallsBackToGeneral() {
        let registry = RSSFeedRegistry()
        XCTAssertFalse(registry.feeds(for: .general).isEmpty)
    }

    func testRegistryOverride() {
        let registry = RSSFeedRegistry()
        let custom = [RSSFeed(name: "Custom", url: URL(string: "https://example.com/feed")!)]
        registry.register(custom, for: .technology)
        XCTAssertEqual(registry.feeds(for: .technology), custom)
        registry.reset(.technology)
        XCTAssertNotEqual(registry.feeds(for: .technology), custom)
    }
}
