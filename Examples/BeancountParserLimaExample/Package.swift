// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "BeancountParserLimaExample",
    platforms: [
        .macOS(.v12),
    ],
    dependencies: [
        .package(path: "../.."),
    ],
    targets: [
        .executableTarget(
            name: "BeancountParserLimaExample",
            dependencies: ["BeancountParserLima"]
        ),
    ]
)
