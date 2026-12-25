// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "google-robots-meta-tag",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Google Robots Meta Tag", targets: ["Google Robots Meta Tag"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/google-publications", branch: "main")
    ],
    targets: [
        .target(
            name: "Google Robots Meta Tag",
            dependencies: [.product(name: "Google", package: "google-publications")]
        ),
        .testTarget(
            name: "Google Robots Meta Tag Tests",
            dependencies: [
                .target(name: "Google Robots Meta Tag")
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
