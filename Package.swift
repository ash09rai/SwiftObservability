// swift-tools-version: 5.10
#if canImport(PackageDescription)
import PackageDescription

let package = Package(
    name: "GartnerObservability",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "GartnerObservability",
            targets: ["GartnerObservability"]
        )
    ],
    targets: [
        .target(
            name: "GartnerObservability",
            path: ".",
            exclude: [
                "Package.swift",
                "README.md",
                "requirement.md",
                "rules.md"
            ]
        )
    ]
)
#endif
