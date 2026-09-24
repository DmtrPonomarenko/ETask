// swift-tools-version: 6.3

import PackageDescription

let package = Package(
    name: "DomainLayer",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "DomainLayer",
            targets: ["DomainLayer"]
        ),
    ],
    dependencies: [
        .package(path: "../ServiceLayer")
    ],
    targets: [
        .target(
            name: "DomainLayer",
            dependencies: [
                .product(name: "ServiceLayer", package: "ServiceLayer")
            ]
        ),
        .testTarget(
            name: "DomainLayerTests",
            dependencies: [
                "DomainLayer",
                .product(name: "ServiceLayer", package: "ServiceLayer")
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)
