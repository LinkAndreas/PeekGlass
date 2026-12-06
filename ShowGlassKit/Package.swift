// swift-tools-version: 6.0
import PackageDescription

// AVFoundation delegate callbacks are still un-annotated; Swift 5 mode keeps this pragmatic.
let settings: [SwiftSetting] = [.swiftLanguageMode(.v5)]

// One target per clean-architecture layer, so the compiler enforces the dependency rule:
// Domain depends on nothing; Data and Presentation depend inward. The app target in
// ShowGlass.xcodeproj is the composition root and the only code that sees every layer.
let package = Package(
    name: "ShowGlassKit",
    platforms: [.macOS("27.0")],
    products: [
        .library(name: "ShowGlassDomain", targets: ["ShowGlassDomain"]),
        .library(name: "ShowGlassData", targets: ["ShowGlassData"]),
        .library(name: "ShowGlassPresentation", targets: ["ShowGlassPresentation"]),
    ],
    targets: [
        .target(name: "ShowGlassDomain", swiftSettings: settings),
        .target(name: "ShowGlassShared", dependencies: ["ShowGlassDomain"], swiftSettings: settings),
        .target(name: "ShowGlassData", dependencies: ["ShowGlassDomain", "ShowGlassShared"], swiftSettings: settings),
        .target(name: "ShowGlassPresentation", dependencies: ["ShowGlassDomain", "ShowGlassShared"], swiftSettings: settings),
        .testTarget(name: "ShowGlassTests", dependencies: ["ShowGlassDomain", "ShowGlassData"], swiftSettings: settings),
    ]
)
