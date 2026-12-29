// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

let package = Package(
    name: "Appearance",
    defaultLocalization: "en",
    platforms: [.iOS(.v26)],
    products: [.library(name: "Appearance", targets: ["Appearance"])],
    dependencies: [
        .package(path: "../../Core/Domain"),
        .package(path: "../../CommonUI"),
        .package(url: "https://github.com/SimplyDanny/SwiftLintPlugins", exact: "0.65.1"),
    ],
    targets: [
        .target(
            name: "Appearance",
            dependencies: [
                .product(name: "Domain", package: "Domain"),
                .product(name: "BoardUI", package: "CommonUI"),
            ],
            resources: [.process("Resources")],
            swiftSettings: swiftSettings,
            plugins: [.plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")],
        ),
        .testTarget(
            name: "AppearanceTests",
            dependencies: [
                "Appearance",
                .product(name: "BoardUI", package: "CommonUI"),
                .product(name: "Domain", package: "Domain"),
            ],
            swiftSettings: swiftSettings,
            plugins: [.plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")],
        ),
    ],
)
