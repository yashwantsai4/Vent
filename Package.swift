// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Vent",
    platforms: [
        .iOS(.v17)
    ],
    dependencies: [
        .package(url: "https://github.com/MacPaw/OpenAI.git", from: "0.2.0")
    ],
    targets: [
        .target(
            name: "Vent",
            dependencies: ["OpenAI"]
        )
    ]
)


