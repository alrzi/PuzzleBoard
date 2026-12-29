// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

let package = Package(
    name: "TrainingHome",
    defaultLocalization: "en",
    platforms: [.iOS(.v26)],
    products: [.library(name: "TrainingHome", targets: ["TrainingHome"])],
    dependencies: [
        .package(path: "../../Core/Domain"),
        .package(path: "../../Logging"),
        .package(path: "../../CommonUI"),
        .package(url: "https://github.com/SimplyDanny/SwiftLintPlugins", exact: "0.65.1"),
    ],
    targets: [
        .target(
            name: "TrainingHome",
            dependencies: [
                .product(name: "LoggingAPI", package: "Logging"),
                .product(name: "Domain", package: "Domain"),
                .product(name: "BoardUI", package: "CommonUI"),
            ],
            resources: [.process("Resources")],
            swiftSettings: swiftSettings,
            plugins: [.plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")],
        ),
        .testTarget(
            name: "TrainingHomeTests",
            dependencies: [
                .product(name: "LoggingAPI", package: "Logging"),
                "TrainingHome",
                .product(name: "Domain", package: "Domain"),
                .product(name: "BoardUI", package: "CommonUI"),
            ],
            swiftSettings: swiftSettings,
            plugins: [.plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")],
        ),
    ],
)
