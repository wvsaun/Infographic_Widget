import SwiftUI
import WidgetKit
import NewsWidgetCore

@available(iOS 17.0, *)
public struct NewsWidget: Widget {
    public static let kind = "NewsWidget"

    public init() {}

    public var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: Self.kind,
            intent: IndustrySelectionIntent.self,
            provider: NewsTimelineProvider()
        ) { entry in
            NewsWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Industry News")
        .description("A quick daily report of news in your selected industry.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

@available(iOS 17.0, *)
public struct NewsWidgetBundle: WidgetBundle {
    public init() {}

    public var body: some Widget {
        NewsWidget()
    }
}
