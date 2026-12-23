// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "sitemap",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Sitemap", targets: ["Sitemap"]),
        .library(name: "Sitemap Language Alternates", targets: ["Sitemap Language Alternates"]),
    ],
    traits: [
        .trait(
            name: "BCP47",
            description: "Sitemap Language Alternates: a page's versions in other languages, by BCP 47 tag"
        )
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/w3c-xml", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8601-1", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-bcp-47", branch: "main"),
    ],
    targets: [
        .target(
            name: "Sitemap",
            dependencies: [
                .product(name: "W3C XML", package: "w3c-xml"),
                .product(name: "ISO 8601-1", package: "iso-8601-1"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
            ]
        ),
        .target(
            name: "Sitemap Language Alternates",
            dependencies: [
                .target(name: "Sitemap"),
                .product(name: "W3C XML", package: "w3c-xml", condition: .when(traits: ["BCP47"])),
                .product(name: "IETF BCP 47", package: "ietf-bcp-47", condition: .when(traits: ["BCP47"])),
            ]
        ),
        .testTarget(
            name: "Sitemap Tests",
            dependencies: [
                .target(name: "Sitemap")
            ]
        ),
        .testTarget(
            name: "Sitemap Language Alternates Tests",
            dependencies: [
                .target(name: "Sitemap Language Alternates")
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
