// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "AoC2026",
    platforms: [.macOS(.v26)],
    targets: [
        .testTarget(
            name: "AoC2026",
            resources: [.copy("Input")],
            swiftSettings: [
                .swiftLanguageMode(.v6),
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
    ],
)
