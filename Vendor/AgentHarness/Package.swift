// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

let package = Package(
    name: "AgentHarness",
    platforms: [.iOS(.v26), .macOS(.v26)],
    products: [
        .library(name: "AgentHarnessAPI", targets: ["AgentHarnessAPI"]),
        .library(name: "AgentHarness", targets: ["AgentHarness"]),
        .library(name: "AgentHarnessOpenAIAPI", targets: ["AgentHarnessOpenAIAPI"]),
        .library(name: "AgentHarnessOpenAI", targets: ["AgentHarnessOpenAI"]),
    ],
    dependencies: [
        .package(url: "https://github.com/SimplyDanny/SwiftLintPlugins", exact: "0.65.1"),
    ],
    targets: [
        .target(
            name: "AgentHarnessAPI",
            swiftSettings: swiftSettings,
            plugins: [.plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")],
        ),
        .target(
            name: "AgentHarness",
            dependencies: ["AgentHarnessAPI"],
            swiftSettings: swiftSettings,
            plugins: [.plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")],
        ),
        .target(
            name: "AgentHarnessOpenAIAPI",
            swiftSettings: swiftSettings,
            plugins: [.plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")],
        ),
        .target(
            name: "AgentHarnessOpenAI",
            dependencies: ["AgentHarnessAPI", "AgentHarnessOpenAIAPI"],
            swiftSettings: swiftSettings,
            plugins: [.plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")],
        ),
        .testTarget(
            name: "AgentHarnessTests",
            dependencies: ["AgentHarness", "AgentHarnessAPI", "AgentHarnessOpenAI", "AgentHarnessOpenAIAPI"],
            swiftSettings: swiftSettings,
            plugins: [.plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")],
        ),
    ],
)
