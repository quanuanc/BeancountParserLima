// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "BeancountParserLima",
    platforms: [
        .iOS(.v15),
        .macOS(.v12),
    ],
    products: [
        .library(
            name: "BeancountParserLima",
            targets: ["BeancountParserLima"]
        ),
    ],
    targets: [
        // The high-level Swift API
        .target(
            name: "BeancountParserLima",
            dependencies: ["BeancountParserLimaBindings"],
            path: "Sources/BeancountParserLima"
        ),
        // UniFFI generated bindings + XCFramework
        .target(
            name: "BeancountParserLimaBindings",
            dependencies: ["BeancountParserLimaFFIFramework"],
            path: "Sources/BeancountParserLimaFFI",
            exclude: [
                "module.modulemap",
                "BeancountParserLimaFFI.h",
                "BeancountParserLimaFFI.modulemap",
            ]
        ),
        // The binary XCFramework
        .binaryTarget(
            name: "BeancountParserLimaFFIFramework",
            url: "https://github.com/quanuanc/BeancountParserLima/releases/download/v0.1.0/BeancountParserLimaFFI.xcframework.zip",
            checksum: "1c6b4b97d1beec353d4f778a2b881d1755979c481404e9061dd1ad1c635b9b05"
        ),
        // Tests
        .testTarget(
            name: "BeancountParserLimaTests",
            dependencies: ["BeancountParserLima"],
            path: "Tests/BeancountParserLimaTests"
        ),
    ]
)
