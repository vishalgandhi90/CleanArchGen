// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CleanArchGen",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "cleanarchgen", targets: ["CleanArchGen"]),
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser.git", from: "1.3.0"),
    ],
    targets: [
        .executableTarget(
            name: "CleanArchGen",
            dependencies: [
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
            ]
        ),
        .testTarget(name: "CleanArchGenTests", dependencies: ["CleanArchGen"]),
    ]
)
