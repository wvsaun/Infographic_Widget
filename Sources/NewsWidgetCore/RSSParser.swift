import Foundation

/// Minimal RSS 2.0 + Atom 1.0 parser that emits `NewsArticle`s.
///
/// Not thread-safe — create a fresh parser per parse call.
public final class RSSParser: NSObject, XMLParserDelegate {
    public enum ParseError: Error {
        case invalidXML
        case underlying(Error)
    }

    private let sourceName: String
    private var items: [NewsArticle] = []

    private var currentElement: String = ""
    private var inItem = false
    private var currentTitle = ""
    private var currentLink = ""
    private var currentDescription = ""
    private var currentPubDate = ""
    private var currentGUID = ""

    public init(sourceName: String) {
        self.sourceName = sourceName
    }

    public func parse(data: Data) throws -> [NewsArticle] {
        items = []
        let parser = XMLParser(data: data)
        parser.delegate = self
        guard parser.parse() else {
            if let error = parser.parserError {
                throw ParseError.underlying(error)
            }
            throw ParseError.invalidXML
        }
        return items
    }

    // MARK: - XMLParserDelegate

    public func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes attributeDict: [String: String] = [:]
    ) {
        currentElement = elementName
        if elementName == "item" || elementName == "entry" {
            inItem = true
            currentTitle = ""
            currentLink = ""
            currentDescription = ""
            currentPubDate = ""
            currentGUID = ""
            return
        }
        // Atom feeds use <link href="..."/>
        if inItem, elementName == "link", let href = attributeDict["href"], !href.isEmpty {
            currentLink = href
        }
    }

    public func parser(_ parser: XMLParser, foundCharacters string: String) {
        guard inItem else { return }
        switch currentElement {
        case "title":
            currentTitle += string
        case "link":
            currentLink += string
        case "description", "summary", "content":
            currentDescription += string
        case "pubDate", "published", "updated":
            currentPubDate += string
        case "guid", "id":
            currentGUID += string
        default:
            break
        }
    }

    public func parser(_ parser: XMLParser, foundCDATA CDATABlock: Data) {
        guard inItem, let text = String(data: CDATABlock, encoding: .utf8) else { return }
        switch currentElement {
        case "title":
            currentTitle += text
        case "description", "summary", "content":
            currentDescription += text
        default:
            break
        }
    }

    public func parser(
        _ parser: XMLParser,
        didEndElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?
    ) {
        guard elementName == "item" || elementName == "entry" else { return }
        inItem = false

        let title = currentTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }

        let link = URL(string: currentLink.trimmingCharacters(in: .whitespacesAndNewlines))
        let date = Self.parseDate(currentPubDate) ?? Date()
        let id = currentGUID.isEmpty ? (link?.absoluteString ?? UUID().uuidString) : currentGUID
        let summaryRaw = Self.stripHTML(currentDescription).trimmingCharacters(in: .whitespacesAndNewlines)

        items.append(
            NewsArticle(
                id: id,
                title: title,
                summary: summaryRaw.isEmpty ? nil : summaryRaw,
                link: link,
                source: sourceName,
                publishedAt: date
            )
        )
    }

    // MARK: - Helpers

    private static let dateFormatters: [DateFormatter] = {
        let formats = [
            "EEE, dd MMM yyyy HH:mm:ss zzz",
            "EEE, dd MMM yyyy HH:mm:ss Z",
            "EEE, d MMM yyyy HH:mm:ss Z",
            "yyyy-MM-dd'T'HH:mm:ssZ",
            "yyyy-MM-dd'T'HH:mm:ss.SSSZ",
            "yyyy-MM-dd'T'HH:mm:ssXXXXX"
        ]
        return formats.map { fmt in
            let df = DateFormatter()
            df.locale = Locale(identifier: "en_US_POSIX")
            df.dateFormat = fmt
            return df
        }
    }()

    static func parseDate(_ raw: String) -> Date? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        for formatter in dateFormatters {
            if let date = formatter.date(from: trimmed) {
                return date
            }
        }
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime]
        if let date = iso.date(from: trimmed) {
            return date
        }
        iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return iso.date(from: trimmed)
    }

    static func stripHTML(_ input: String) -> String {
        var result = input
        if let regex = try? NSRegularExpression(pattern: "<[^>]+>", options: []) {
            let range = NSRange(location: 0, length: result.utf16.count)
            result = regex.stringByReplacingMatches(in: result, options: [], range: range, withTemplate: "")
        }
        let entities: [(String, String)] = [
            ("&nbsp;", " "),
            ("&amp;", "&"),
            ("&quot;", "\""),
            ("&#39;", "'"),
            ("&apos;", "'"),
            ("&lt;", "<"),
            ("&gt;", ">")
        ]
        for (key, value) in entities {
            result = result.replacingOccurrences(of: key, with: value)
        }
        return result
    }
}
