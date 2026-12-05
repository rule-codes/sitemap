// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "sitemaps-org-sitemap",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Sitemaps Sitemap", targets: ["Sitemaps Sitemap"]),
        .library(name: "Sitemaps Sitemap Language Alternates", targets: ["Sitemaps Sitemap Language Alternates"]),
    ],
    traits: [
        .trait(
            name: "BCP47",
            description: "Sitemaps Sitemap Language Alternates: a page's versions in other languages, by BCP 47 tag"
        )
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/w3c-xml", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8601", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-bcp-47", branch: "main"),
    ],
    targets: [
        .target(
            name: "Sitemaps Sitemap",
            dependencies: [
                .product(name: "W3C XML", package: "w3c-xml"),
                .product(name: "ISO 8601", package: "iso-8601"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
            ]
        ),
        .target(
            name: "Sitemaps Sitemap Language Alternates",
            dependencies: [
                .target(name: "Sitemaps Sitemap"),
                .product(name: "IETF BCP 47", package: "ietf-bcp-47"),
            ]
        ),
        .testTarget(
            name: "Sitemaps Sitemap Tests",
            dependencies: [
                .target(name: "Sitemaps Sitemap")
            ]
        ),
        .testTarget(
            name: "Sitemaps Sitemap Language Alternates Tests",
            dependencies: [
                .target(name: "Sitemaps Sitemap Language Alternates")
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
