// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "AIData",
    platforms: [.iOS(.v27)],
    products: [
        .library(name: "AIData", targets: ["AIData"]),
    ],
    dependencies: [
        .package(path: "../AICore"),
        .package(path: "../AIDomain"),
    ],
    targets: [
        .target(
            name: "AIData",
            dependencies: [
                .product(name: "AICore", package: "AICore"),
                .product(name: "AIDomain", package: "AIDomain"),
            ],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
        .testTarget(
            name: "AIDataTests",
            dependencies: ["AIData"],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
    ]
)
