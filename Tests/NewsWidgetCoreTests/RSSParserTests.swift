import XCTest
@testable import NewsWidgetCore

final class RSSParserTests: XCTestCase {
    func testParsesRSS2() throws {
        let xml = """
        <?xml version="1.0"?>
        <rss version="2.0">
          <channel>
            <title>Test</title>
            <item>
              <title>Hello</title>
              <link>https://example.com/a</link>
              <description>An item</description>
              <pubDate>Mon, 18 May 2026 10:00:00 +0000</pubDate>
              <guid>abc</guid>
            </item>
          </channel>
        </rss>
        """
        let parser = RSSParser(sourceName: "Test")
        let items = try parser.parse(data: Data(xml.utf8))
        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items[0].title, "Hello")
        XCTAssertEqual(items[0].source, "Test")
        XCTAssertEqual(items[0].id, "abc")
        XCTAssertEqual(items[0].link?.absoluteString, "https://example.com/a")
    }

    func testParsesAtom() throws {
        let xml = """
        <?xml version="1.0"?>
        <feed xmlns="http://www.w3.org/2005/Atom">
          <title>Test</title>
          <entry>
            <title>Atom Story</title>
            <link href="https://example.com/x"/>
            <id>tag:1</id>
            <updated>2026-05-18T10:00:00Z</updated>
            <summary>summary</summary>
          </entry>
        </feed>
        """
        let parser = RSSParser(sourceName: "Atom")
        let items = try parser.parse(data: Data(xml.utf8))
        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items[0].title, "Atom Story")
        XCTAssertEqual(items[0].link?.absoluteString, "https://example.com/x")
        XCTAssertEqual(items[0].id, "tag:1")
    }

    func testStripsHTMLAndEntities() throws {
        let xml = """
        <?xml version="1.0"?>
        <rss version="2.0"><channel><item>
          <title>T</title>
          <description><![CDATA[<p>Hello <b>world</b>&nbsp;&amp;more</p>]]></description>
          <pubDate>Mon, 18 May 2026 10:00:00 +0000</pubDate>
        </item></channel></rss>
        """
        let parser = RSSParser(sourceName: "S")
        let items = try parser.parse(data: Data(xml.utf8))
        XCTAssertEqual(items.first?.summary, "Hello world &more")
    }

    func testSkipsItemsWithoutTitle() throws {
        let xml = """
        <?xml version="1.0"?>
        <rss version="2.0"><channel>
          <item><title></title><link>https://example.com/empty</link></item>
          <item><title>Keeps</title><link>https://example.com/k</link></item>
        </channel></rss>
        """
        let parser = RSSParser(sourceName: "S")
        let items = try parser.parse(data: Data(xml.utf8))
        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items.first?.title, "Keeps")
    }

    func testInvalidXMLThrows() {
        let parser = RSSParser(sourceName: "S")
        XCTAssertThrowsError(try parser.parse(data: Data("not xml".utf8)))
    }

    func testParseDateRFC822() {
        let date = RSSParser.parseDate("Mon, 18 May 2026 10:00:00 +0000")
        XCTAssertNotNil(date)
    }

    func testParseDateISO8601() {
        let date = RSSParser.parseDate("2026-05-18T10:00:00Z")
        XCTAssertNotNil(date)
    }
}
