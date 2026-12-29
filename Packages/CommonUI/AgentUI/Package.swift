// swift-tools-version: 6.2
import CompilerPluginSupport
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

let plugins: [Target.PluginUsage] = [
    .plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins"),
]

let package = Package(
    name: "AgentUI",
    defaultLocalization: "en",
    platforms: [.iOS(.v26), .macOS(.v26)],
    products: [
        .library(name: "AgentUI", targets: ["AgentUI"]),
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-syntax", exact: "602.0.0"),
        .package(url: "https://github.com/SimplyDanny/SwiftLintPlugins", exact: "0.65.1"),
    ],
    targets: [
        .plugin(
            name: "LintMacros",
            capability: .buildTool(),
            dependencies: [.product(name: "SwiftLintBinary", package: "SwiftLintPlugins")],
        ),
        // Только зависимости SwiftSyntax позволяют Xcode использовать готовые модули.
        .macro(
            name: "AgentUIMacros",
            dependencies: [
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
            ],
            swiftSettings: swiftSettings,
        ),
        .target(
            name: "AgentUI",
            dependencies: ["AgentUIMacros"],
            resources: [.process("Resources")],
            swiftSettings: swiftSettings,
            plugins: plugins + [.plugin(name: "LintMacros")],
        ),
        .testTarget(
            name: "AgentUITests",
            dependencies: ["AgentUI"],
            swiftSettings: swiftSettings,
            linkerSettings: [.linkedFramework("AppIntents")],
            plugins: plugins,
        ),
    ],
)
