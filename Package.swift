// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "nist-fips-180-4",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "NIST FIPS 180-4", targets: ["NIST FIPS 180-4"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/nist-fips-180", branch: "main")
    ],
    targets: [
        .target(
            name: "NIST FIPS 180-4",
            dependencies: [
                .product(name: "NIST FIPS 180", package: "nist-fips-180")
            ]
        ),
        .testTarget(
            name: "NIST FIPS 180-4 Tests",
            dependencies: [
                .target(name: "NIST FIPS 180-4")
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
