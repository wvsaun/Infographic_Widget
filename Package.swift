// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "NewsWidget",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "NewsWidgetCore",
            targets: ["NewsWidgetCore"]
        ),
        .library(
            name: "NewsWidget",
            targets: ["NewsWidget"]
        )
    ],
    targets: [
        .target(
            name: "NewsWidgetCore",
            path: "Sources/NewsWidgetCore"
        ),
        .target(
            name: "NewsWidget",
            dependencies: ["NewsWidgetCore"],
            path: "Sources/NewsWidget"
        ),
        .testTarget(
            name: "NewsWidgetCoreTests",
            dependencies: ["NewsWidgetCore"],
            path: "Tests/NewsWidgetCoreTests"
        )
    ]
)
