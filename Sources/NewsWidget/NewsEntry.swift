import WidgetKit
import NewsWidgetCore

public struct NewsEntry: TimelineEntry {
    public let date: Date
    public let report: DailyNewsReport

    public init(date: Date, report: DailyNewsReport) {
        self.date = date
        self.report = report
    }
}
