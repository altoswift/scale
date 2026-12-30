// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "AltoScale",
    platforms: [.macOS(.v13), .iOS(.v16), .tvOS(.v16), .watchOS(.v9), .visionOS(.v1)],
    products: [.library(name: "AltoScale", targets: ["AltoScale"])],
    targets: [
        .target(name: "AltoScale"),
        .testTarget(
            name: "AltoScaleTests", dependencies: ["AltoScale"],
            resources: [.copy("Fixtures")]
        ),
    ]
)
