// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

let package = Package(
    name: "PuzzleData",
    platforms: [.iOS(.v26)],
    products: [.library(name: "PuzzleData", targets: ["PuzzleData"])],
    dependencies: [
        .package(path: "../../Logging"),
        .package(path: "../Domain"),
        .package(path: "../../../Vendor/AgentHarness"),
        .package(path: "../../../Vendor/ChatGPTSignIn"),
        .package(url: "https://github.com/alrzi/AsyncExtensions.git", exact: "1.2.0"),
        .package(url: "https://github.com/groue/GRDB.swift.git", exact: "7.12.0"),
        .package(path: "../../../../../RemotePackages/KeyValueStorage"),
        .package(url: "https://github.com/alrzi/NetworkService.git", exact: "2.0.0"),
        .package(url: "https://github.com/SimplyDanny/SwiftLintPlugins", exact: "0.65.1"),
    ],
    targets: [
        .executableTarget(
            name: "CatalogGenerator",
            path: "Tools/CatalogGenerator",
        ),
        .plugin(
            name: "GenerateCatalog",
            capability: .buildTool(),
            dependencies: ["CatalogGenerator"],
        ),
        .target(
            name: "BackgroundDownloads",
            swiftSettings: swiftSettings,
            plugins: [.plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")],
        ),
        .target(
            name: "PuzzleData",
            dependencies: [
                "BackgroundDownloads",
                .product(name: "AsyncExtensions", package: "AsyncExtensions"),
                .product(name: "LoggingAPI", package: "Logging"),
                .product(name: "Domain", package: "Domain"),
                .product(name: "AgentHarnessAPI", package: "AgentHarness"),
                .product(name: "AgentHarness", package: "AgentHarness"),
                .product(name: "AgentHarnessOpenAI", package: "AgentHarness"),
                .product(name: "ChatGPTSignIn", package: "ChatGPTSignIn"),
                .product(name: "ChatGPTSignInAPI", package: "ChatGPTSignIn"),
                .product(name: "GRDB", package: "GRDB.swift"),
                .product(name: "KeyValueStorage", package: "KeyValueStorage"),
                .product(name: "NetworkService", package: "NetworkService"),
                .product(name: "NetworkServiceDomain", package: "NetworkService"),
            ],
            exclude: ["Resources/catalog.json"],
            resources: [.process("Resources")],
            swiftSettings: swiftSettings,
            plugins: [
                .plugin(name: "GenerateCatalog"),
                .plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins"),
            ],
        ),
        .testTarget(
            name: "PuzzleDataTests",
            dependencies: [
                "PuzzleData",
                "BackgroundDownloads",
                .product(name: "LoggingAPI", package: "Logging"),
                .product(name: "Domain", package: "Domain"),
                .product(name: "AgentHarnessAPI", package: "AgentHarness"),
                .product(name: "GRDB", package: "GRDB.swift"),
                .product(name: "KeyValueStorage", package: "KeyValueStorage"),
            ],
            swiftSettings: swiftSettings,
            plugins: [.plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")],
        ),
    ],
)
