// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

let package = Package(
    name: "ChatGPTSignIn",
    platforms: [.iOS(.v26), .macOS(.v26)],
    products: [
        .library(name: "ChatGPTSignInAPI", targets: ["ChatGPTSignInAPI"]),
        .library(name: "ChatGPTSignIn", targets: ["ChatGPTSignIn"]),
    ],
    dependencies: [
        .package(url: "https://github.com/SimplyDanny/SwiftLintPlugins", exact: "0.65.1"),
    ],
    targets: [
        .target(
            name: "ChatGPTSignInAPI",
            swiftSettings: swiftSettings,
            plugins: [.plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")],
        ),
        .target(
            name: "ChatGPTSignIn",
            dependencies: ["ChatGPTSignInAPI"],
            swiftSettings: swiftSettings,
            plugins: [.plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")],
        ),
        .testTarget(
            name: "ChatGPTSignInTests",
            dependencies: ["ChatGPTSignIn", "ChatGPTSignInAPI"],
            swiftSettings: swiftSettings,
            plugins: [.plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")],
        ),
    ],
)
