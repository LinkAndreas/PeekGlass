// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PhoneMirror",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "PhoneMirror",
            path: "Sources/PhoneMirror",
            // AVFoundation delegate callbacks are still un-annotated; Swift 5 mode keeps this pragmatic.
            swiftSettings: [.swiftLanguageMode(.v5)]
        )
    ]
)
