// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "BTAwake",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "BTAwake",
            targets: ["BTAwake"]
        )
    ],
    targets: [
        .executableTarget(
            name: "BTAwake",
            dependencies: [],
            resources: [
                .process("1-second-of-silence.mp3")
            ]
        )
    ]
)
