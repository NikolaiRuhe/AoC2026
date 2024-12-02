// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "AoC2026",
    platforms: [.macOS(.v26)],
    dependencies: [
        .package(url: "https://github.com/NikolaiRuhe/AoCUtilities", branch: "main"),
    ],
    targets: [
        .testTarget(
            name: "AoC2026",
            dependencies: ["AoCUtilities"],
            resources: [.copy("Input")],
            swiftSettings: [
                .swiftLanguageMode(.v6),
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
    ],
)
