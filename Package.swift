// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "BYOS",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "BYOS", targets: ["BYOS"])
    ],
    targets: [
        .executableTarget(
            name: "BYOS",
            path: "Sources/BYOS",
            resources: [
                .process("Resources")
            ]
        )
    ]
)
