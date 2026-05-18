import SwiftUI
import WidgetKit
import NewsWidgetCore

@available(iOS 17.0, *)
struct NewsWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: NewsEntry

    var body: some View {
        switch family {
        case .systemSmall:  SmallNewsView(entry: entry)
        case .systemMedium: MediumNewsView(entry: entry)
        case .systemLarge:  LargeNewsView(entry: entry)
        default:            SmallNewsView(entry: entry)
        }
    }
}

@available(iOS 17.0, *)
struct IndustryHeader: View {
    let industry: Industry
    var trailing: AnyView? = nil

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: industry.systemIcon)
            Text(industry.displayName)
                .lineLimit(1)
            Spacer(minLength: 4)
            trailing
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(.tint)
    }
}

@available(iOS 17.0, *)
struct SmallNewsView: View {
    let entry: NewsEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            IndustryHeader(industry: entry.report.industry)

            if let headline = entry.report.headline {
                Text(headline.title)
                    .font(.system(size: 13, weight: .semibold))
                    .lineLimit(4)
                Spacer(minLength: 0)
                Text(headline.source)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            } else {
                Text("No news available.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
            }
        }
        .widgetURL(entry.report.headline?.link)
    }
}

@available(iOS 17.0, *)
struct MediumNewsView: View {
    let entry: NewsEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            IndustryHeader(
                industry: entry.report.industry,
                trailing: AnyView(
                    Text(entry.date, style: .time)
                        .font(.caption2.weight(.regular))
                        .foregroundStyle(.secondary)
                )
            )

            if let headline = entry.report.headline {
                Text(headline.title)
                    .font(.system(size: 14, weight: .semibold))
                    .lineLimit(3)
            }

            Divider()

            ForEach(Array(entry.report.topStories.dropFirst().prefix(2))) { story in
                HStack(alignment: .top, spacing: 6) {
                    Text("•").foregroundStyle(.secondary)
                    Text(story.title)
                        .font(.caption)
                        .lineLimit(2)
                }
            }
            Spacer(minLength: 0)
        }
        .widgetURL(entry.report.headline?.link)
    }
}

@available(iOS 17.0, *)
struct LargeNewsView: View {
    let entry: NewsEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            IndustryHeader(
                industry: entry.report.industry,
                trailing: AnyView(
                    Text("Daily Report")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                )
            )

            if let headline = entry.report.headline {
                VStack(alignment: .leading, spacing: 4) {
                    Text(headline.title)
                        .font(.system(size: 15, weight: .semibold))
                        .lineLimit(3)
                    if let summary = headline.summary, !summary.isEmpty {
                        Text(summary)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                    Text(headline.source)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            Divider()

            ForEach(Array(entry.report.topStories.dropFirst().prefix(4))) { story in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "circle.fill")
                        .font(.system(size: 4))
                        .foregroundStyle(.tertiary)
                        .padding(.top, 6)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(story.title)
                            .font(.caption.weight(.medium))
                            .lineLimit(2)
                        Text(story.source)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Spacer(minLength: 0)
            Text("Updated \(entry.date, style: .time)")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .widgetURL(entry.report.headline?.link)
    }
}
