// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "MousePinch",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(
            name: "mouse-pinch",
            targets: ["MousePinch"]
        )
    ],
    targets: [
        .executableTarget(
            name: "MousePinch"
        )
    ]
)