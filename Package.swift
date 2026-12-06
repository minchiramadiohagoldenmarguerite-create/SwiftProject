// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ItemsApp",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "ItemsApp", targets: ["ItemsApp"])
    ],
    targets: [
        .target(name: "ItemsApp"),
        .testTarget(name: "ItemsAppTests", dependencies: ["ItemsApp"])
    ]
)
