// swift-tools-version: 6.0
import PackageDescription

// AVFoundation delegate callbacks are still un-annotated; Swift 5 mode keeps this pragmatic.
let settings: [SwiftSetting] = [.swiftLanguageMode(.v5)]

// One target per clean-architecture layer, so the compiler enforces the dependency rule:
// Domain depends on nothing; Data and Presentation depend inward; only App sees everything.
let package = Package(
    name: "ShowGlass",
    platforms: [.macOS("27.0")],
    targets: [
        .target(name: "ShowGlassDomain", swiftSettings: settings),
        .target(name: "ShowGlassShared", dependencies: ["ShowGlassDomain"], swiftSettings: settings),
        .target(name: "ShowGlassData", dependencies: ["ShowGlassDomain", "ShowGlassShared"], swiftSettings: settings),
        .target(name: "ShowGlassPresentation", dependencies: ["ShowGlassDomain", "ShowGlassShared"], swiftSettings: settings),
        .executableTarget(
            name: "ShowGlass",
            dependencies: ["ShowGlassDomain", "ShowGlassData", "ShowGlassPresentation"],
            swiftSettings: settings
        ),
        .testTarget(name: "ShowGlassTests", dependencies: ["ShowGlassDomain", "ShowGlassData"], swiftSettings: settings),
    ]
)
