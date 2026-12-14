// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "AIPresentation",
    platforms: [.iOS(.v27)],
    products: [
        .library(name: "AIPresentation", targets: ["AIPresentation"]),
    ],
    dependencies: [
        .package(path: "../AICore"),
        .package(path: "../AIDesign"),
        .package(path: "../AIDomain"),
    ],
    targets: [
        .target(
            name: "AIPresentation",
            dependencies: [
                .product(name: "AICore", package: "AICore"),
                .product(name: "AIDesign", package: "AIDesign"),
                .product(name: "AIDomain", package: "AIDomain"),
            ],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
        .testTarget(
            name: "AIPresentationTests",
            dependencies: ["AIPresentation"],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
    ]
)
