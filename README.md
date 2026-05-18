# NewsWidget

A publishable Swift Package for Xcode that ships a WidgetKit widget showing a
quick daily report of news for the user's selected industry. News is sourced
from RSS feeds (no API key required), and the industry is chosen from the
widget's edit screen via an AppIntent.

Requires iOS 17+ / Swift 5.9+ / Xcode 15+.

## Products

- `NewsWidgetCore` — plain Swift (no WidgetKit dependency): `Industry`,
  `NewsArticle`, `DailyNewsReport`, `RSSParser`, `RSSFeedRegistry`,
  `NewsService` protocol and the default `RSSNewsService`. Use this on its
  own if you want the news in an app, not a widget.
- `NewsWidget` — the WidgetKit widget, AppIntent industry picker, timeline
  provider and SwiftUI views. Depends on `NewsWidgetCore`.

## Installation

Add the package in Xcode (`File ▸ Add Package Dependencies…`) using the
repo URL, or in another package's `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/wvsaun/infographic_widget.git", from: "0.1.0")
]
```

Then link `NewsWidget` to your widget extension target and `NewsWidgetCore`
to your app target (if needed).

## Using the widget

In your widget extension, register the bundle:

```swift
import SwiftUI
import WidgetKit
import NewsWidget

@main
struct MyWidgets: WidgetBundle {
    var body: some Widget {
        NewsWidget()
    }
}
```

That's all that's needed — the widget supports small, medium, and large
families and offers industry selection out of the box.

## Customising the feeds

The default `RSSFeedRegistry` ships with feeds for 16 industries. Override
any of them at app launch:

```swift
import NewsWidgetCore

RSSFeedRegistry.shared.register(
    [
        RSSFeed(name: "Internal Newsroom",
                url: URL(string: "https://intranet.example.com/news.rss")!)
    ],
    for: .technology
)
```

## Using your own news source

Conform to `NewsService` and inject it into the timeline provider:

```swift
struct MyAPIService: NewsService {
    func dailyReport(for industry: Industry, limit: Int) async throws -> DailyNewsReport {
        // call your backend, return a report
    }
}

let provider = NewsTimelineProvider(service: MyAPIService())
```

You can construct a custom `NewsWidget`-shaped widget around that provider
if you want to bypass RSS entirely.

## Publishing

This package is publishable as-is:

1. Tag a release: `git tag 0.1.0 && git push --tags`
2. SwiftPM consumers resolve via the repo URL.

There is no `.xcodeproj` — Xcode opens `Package.swift` directly.

## Testing

```bash
swift test
```

The test target exercises the RSS/Atom parser, HTML/entity stripping,
date parsing, and the feed registry override behaviour. WidgetKit code
is iOS-only and not exercised by `swift test` on macOS hosts; build it
through an Xcode iOS scheme.
