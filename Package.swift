// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "VoyagerFollow",
    platforms: [.macOS("27.3")],
    targets: [
        .target(name: "WindowPlacement"),
        .executableTarget(
            name: "VoyagerFollow",
            dependencies: ["WindowPlacement"],
            path: "Sources",
            exclude: ["WindowPlacement"]
        ),
        // Keep the checks runnable with Command Line Tools alone, without XCTest.
        .executableTarget(name: "PlacementTests", dependencies: ["WindowPlacement"], path: "Tests"),
    ]
)
