// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MacDirectoryStat",
    platforms: [
        .macOS(.v14)
    ],
    targets: [
        .executableTarget(
            name: "MacDirectoryStat",
            path: "Sources/MacDirectoryStat"
        )
    ]
)
