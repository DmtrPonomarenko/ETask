// swift-tools-version: 6.3

import PackageDescription

let package = Package(
    name: "ServiceLayer",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "ServiceLayer",
            targets: ["ServiceLayer"]
        ),
    ],
    targets: [
        .target(
            name: "ServiceLayer",
            resources: [.process("Resources")]
        ),
    ],
    swiftLanguageModes: [.v6]
)
