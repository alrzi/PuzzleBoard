// swift-tools-version: 6.2
import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

let package = Package(
    name: "BoardUI",
    defaultLocalization: "en",
    platforms: [.iOS(.v26)],
    products: [.library(name: "BoardUI", targets: ["BoardUI"])],
    dependencies: [
        .package(path: "../Core/Domain"),
        .package(path: "../../Vendor/VoiceDictation"),
        .package(url: "https://github.com/SimplyDanny/SwiftLintPlugins", exact: "0.65.1"),
    ],
    targets: [
        .target(
            name: "BoardUI",
            dependencies: [
                .product(name: "Domain", package: "Domain"),
                .product(name: "VoiceDictation", package: "VoiceDictation"),
            ],
            resources: [
                .process("Resources/Localizable.xcstrings"),
                .process("Resources/Pieces.xcassets"),
                .copy("Resources/ChessPieces-LICENSE.txt"),
            ],
            swiftSettings: swiftSettings,
            plugins: [.plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")],
        ),
    ],
)
