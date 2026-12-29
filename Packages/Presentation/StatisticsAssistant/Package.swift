// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

let package = Package(
    name: "StatisticsAssistant",
    defaultLocalization: "en",
    platforms: [.iOS(.v26)],
    products: [.library(name: "StatisticsAssistant", targets: ["StatisticsAssistant"])],
    dependencies: [
        .package(path: "../../Core/Domain"),
        .package(path: "../../Logging"),
        .package(path: "../../CommonUI"),
        .package(path: "../../CommonUI/AgentUI"),
        .package(path: "../../../Vendor/VoiceDictation"),
        .package(url: "https://github.com/SimplyDanny/SwiftLintPlugins", exact: "0.65.1"),
    ],
    targets: [
        .target(
            name: "ReportCharts",
            dependencies: [
                .product(name: "AgentUI", package: "AgentUI"),
                .product(name: "BoardUI", package: "CommonUI"),
                .product(name: "Domain", package: "Domain"),
            ],
            resources: [.process("Resources")],
        ),
        .target(
            name: "StatisticsAssistant",
            dependencies: [
                .product(name: "LoggingAPI", package: "Logging"),
                .product(name: "Domain", package: "Domain"),
                .product(name: "VoiceDictation", package: "VoiceDictation"),
                .product(name: "BoardUI", package: "CommonUI"),
                "ReportCharts",
                .product(name: "AgentUI", package: "AgentUI"),
            ],
            resources: [.process("Resources")],
            swiftSettings: swiftSettings,
            plugins: [.plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")],
        ),
        .testTarget(
            name: "StatisticsAssistantTests",
            dependencies: [
                .product(name: "LoggingAPI", package: "Logging"),
                "StatisticsAssistant",
                "ReportCharts",
                .product(name: "AgentUI", package: "AgentUI"),
                .product(name: "Domain", package: "Domain"),
                .product(name: "BoardUI", package: "CommonUI"),
                .product(name: "VoiceDictation", package: "VoiceDictation"),
            ],
            resources: [.process("Charts/Examples")],
            swiftSettings: swiftSettings,
            linkerSettings: [.linkedFramework("AppIntents")],
            plugins: [.plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")],
        ),
    ],
)
