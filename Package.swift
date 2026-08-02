// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "YouTubeLiveNotifications",
    platforms: [.macOS(.v15)],
    products: [
        .library(name: "YTNCore", targets: ["YTNCore"]),
        .executable(name: "YouTubeLiveNotifications", targets: ["YTN"]),
    ],
    targets: [
        .target(name: "YTNCore"),
        .target(name: "YTNNotifications", dependencies: ["YTNCore"]),
        .executableTarget(name: "YTN", dependencies: ["YTNCore", "YTNNotifications"]),
        .executableTarget(
            name: "YTNCoreTests",
            dependencies: ["YTNCore", "YTNNotifications"],
            path: "Tests/YTNCoreTests"
        ),
    ]
)
