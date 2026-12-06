// swift-tools-version: 6.0
import PackageDescription

// AVFoundation delegate callbacks are still un-annotated; Swift 5 mode keeps this pragmatic.
let settings: [SwiftSetting] = [.swiftLanguageMode(.v5)]

// One target per clean-architecture layer, so the compiler enforces the dependency rule:
// Domain depends on nothing; Data and Presentation depend inward; only App sees everything.
let package = Package(
    name: "Speculo",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "SpeculoDomain", swiftSettings: settings),
        .target(name: "SpeculoShared", dependencies: ["SpeculoDomain"], swiftSettings: settings),
        .target(name: "SpeculoData", dependencies: ["SpeculoDomain", "SpeculoShared"], swiftSettings: settings),
        .target(name: "SpeculoPresentation", dependencies: ["SpeculoDomain", "SpeculoShared"], swiftSettings: settings),
        .executableTarget(
            name: "Speculo",
            dependencies: ["SpeculoDomain", "SpeculoData", "SpeculoPresentation"],
            swiftSettings: settings
        ),
        .testTarget(name: "SpeculoTests", dependencies: ["SpeculoDomain", "SpeculoData"], swiftSettings: settings),
    ]
)
