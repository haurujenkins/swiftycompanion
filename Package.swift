// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SwiftyCompanion",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "swifty-companion", targets: ["CLI"]),
        .library(name: "SwiftyCompanionCore", targets: ["Core"]),
    ],
    targets: [
        .target(
            name: "Core",
            path: "Sources/Core"
        ),
        .executableTarget(
            name: "CLI",
            dependencies: ["Core"],
            path: "Sources/CLI"
        ),
        .testTarget(
            name: "CoreTests",
            dependencies: ["Core"],
            path: "Tests/CoreTests"
        ),
    ]
)
