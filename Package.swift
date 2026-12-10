// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "wedie",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "wedie", targets: ["wedie"])
    ],
    targets: [
        .executableTarget(name: "wedie"),
        .testTarget(name: "wedieTests", dependencies: ["wedie"])
    ]
)
