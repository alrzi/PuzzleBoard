// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

let package = Package(
    name: "PuzzlePractice",
    defaultLocalization: "en",
    platforms: [.iOS(.v26)],
    products: [.library(name: "PuzzlePractice", targets: ["PuzzlePractice"])],
    dependencies: [
        .package(path: "../../Core/Domain"),
        .package(path: "../../Logging"),
        .package(path: "../../CommonUI"),
        .package(url: "https://github.com/SimplyDanny/SwiftLintPlugins", exact: "0.65.1"),
    ],
    targets: [
        .target(
            name: "PuzzlePractice",
            dependencies: [
                .product(name: "Domain", package: "Domain"),
                .product(name: "LoggingAPI", package: "Logging"),
                .product(name: "BoardUI", package: "CommonUI"),
            ],
            resources: [.process("Resources")],
            swiftSettings: swiftSettings,
            plugins: [.plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")],
        ),
        .testTarget(
            name: "PuzzlePracticeTests",
            dependencies: [
                "PuzzlePractice",
                .product(name: "Domain", package: "Domain"),
                .product(name: "LoggingAPI", package: "Logging"),
            ],
            swiftSettings: swiftSettings,
            plugins: [.plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")],
        ),
    ],
)
