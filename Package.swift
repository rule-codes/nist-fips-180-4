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
        .library(name: "FIPS 180-4", targets: ["FIPS 180-4"]),
        .library(name: "FIPS 180-4 Digest", targets: ["FIPS 180-4 Digest"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
        .package(url: "https://github.com/rule-codes/nist-fips", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/byte",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/benchmark", branch: "main"),
        .package(url: "https://github.com/rule-codes/apple-darwin", branch: "main"),
        .package(url: "https://github.com/rule-codes/linux-kernel", branch: "main"),
    ],
    targets: [
        .target(
            name: "FIPS 180-4 Digest",
            dependencies: [
                .product(name: "NIST FIPS", package: "nist-fips"),
                .product(name: "Byte", package: "byte"),
            ]
        ),
        .target(
            name: "FIPS 180-4",
            dependencies: [
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions"),
                .target(name: "FIPS 180-4 Digest"),
                .product(name: "Byte", package: "byte"),
            ]
        ),
        .testTarget(
            name: "FIPS 180-4 Tests",
            dependencies: [
                .target(name: "FIPS 180-4"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Benchmark", package: "benchmark"),
                .product(name: "Apple Darwin", package: "apple-darwin", condition: .when(platforms: [.macOS])),
                .product(name: "Apple Darwin Memory", package: "apple-darwin", condition: .when(platforms: [.macOS])),
                .product(name: "Linux Kernel", package: "linux-kernel", condition: .when(platforms: [.linux])),
                .product(
                    name: "Linux Kernel Memory Standard",
                    package: "linux-kernel",
                    condition: .when(platforms: [.linux])
                ),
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
