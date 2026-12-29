// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

let package = Package(
    name: "TrainingSetup",
    defaultLocalization: "en",
    platforms: [.iOS(.v26)],
    products: [.library(name: "TrainingSetup", targets: ["TrainingSetup"])],
    dependencies: [
        .package(path: "../../Core/Domain"),
        .package(path: "../../CommonUI"),
        .package(url: "https://github.com/SimplyDanny/SwiftLintPlugins", exact: "0.65.1"),
    ],
    targets: [
        .target(
            name: "TrainingSetup",
            dependencies: [
                .product(name: "Domain", package: "Domain"),
                .product(name: "BoardUI", package: "CommonUI"),
            ],
            resources: [.process("Resources")],
            swiftSettings: swiftSettings,
            plugins: [.plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")],
        ),
        .testTarget(
            name: "TrainingSetupTests",
            dependencies: [
                "TrainingSetup",
                .product(name: "Domain", package: "Domain"),
            ],
            swiftSettings: swiftSettings,
            plugins: [.plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")],
        ),
    ],
)
