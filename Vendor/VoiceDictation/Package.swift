// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "VoiceDictation",
    platforms: [.iOS(.v26)],
    products: [.library(name: "VoiceDictation", targets: ["VoiceDictation"])],
    dependencies: [.package(path: "../../Packages/DevicePermissions")],
    targets: [
        .target(
            name: "VoiceDictation",
            dependencies: [.product(name: "DevicePermissionsAPI", package: "DevicePermissions")],
            swiftSettings: [
                .defaultIsolation(MainActor.self),
                .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            ],
        ),
        .testTarget(
            name: "VoiceDictationTests",
            dependencies: [
                "VoiceDictation",
                .product(name: "DevicePermissionsAPI", package: "DevicePermissions"),
            ],
            swiftSettings: [.defaultIsolation(MainActor.self)],
        ),
    ],
)
