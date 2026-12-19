// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "wedie",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "wedie", targets: ["wedie"]),
        .executable(name: "wedieagain", targets: ["wedieagain"]),
        .executable(name: "wedie-launcher", targets: ["wedie-launcher"])
    ],
    targets: [
        .target(name: "wedieMode", path: "Sources/wedieMode"),
        .target(name: "wedieModeUI", dependencies: ["wedieMode"], path: "Sources/wedieModeUI"),
        .executableTarget(name: "wedie", dependencies: ["wedieMode", "wedieModeUI"]),
        .executableTarget(name: "wedieagain", dependencies: ["wedieMode", "wedieModeUI"]),
        .executableTarget(name: "wedie-launcher", dependencies: ["wedieMode"], path: "Sources/wedie-launcher"),
        .testTarget(
            name: "wedieTests",
            dependencies: ["wedieMode", "wedieModeUI", "wedieagain"],
            path: "Tests/wedieTests"
        )
    ]
)
