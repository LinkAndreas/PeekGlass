// swift-tools-version: 6.0
import PackageDescription

// AVFoundation delegate callbacks are still un-annotated; Swift 5 mode keeps this pragmatic.
let settings: [SwiftSetting] = [.swiftLanguageMode(.v5)]

// One target per clean-architecture layer, so the compiler enforces the dependency rule:
// Domain depends on nothing; Data and Presentation depend inward. The app target in
// PeekGlass.xcodeproj is the composition root and the only code that sees every layer.
let package = Package(
    name: "PeekGlassKit",
    platforms: [.macOS("27.0")],
    products: [
        .library(name: "PeekGlassDomain", targets: ["PeekGlassDomain"]),
        .library(name: "PeekGlassData", targets: ["PeekGlassData"]),
        .library(name: "PeekGlassPresentation", targets: ["PeekGlassPresentation"]),
    ],
    targets: [
        .target(name: "PeekGlassDomain", swiftSettings: settings),
        .target(name: "PeekGlassShared", dependencies: ["PeekGlassDomain"], swiftSettings: settings),
        .target(name: "PeekGlassData", dependencies: ["PeekGlassDomain", "PeekGlassShared"], swiftSettings: settings),
        .target(name: "PeekGlassPresentation", dependencies: ["PeekGlassDomain", "PeekGlassShared"], swiftSettings: settings),
        .testTarget(name: "PeekGlassTests", dependencies: ["PeekGlassDomain", "PeekGlassData"], swiftSettings: settings),
    ]
)
