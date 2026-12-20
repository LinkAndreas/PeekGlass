import AppKit
import PeekGlassDomain

/// The picture demo mode shows on the device: a screenshot of your own, or a generated scene
/// (see `DemoScene`) at the chosen model's exact resolution, so the matching frame is drawn
/// around it.
public struct DemoScreen: @unchecked Sendable {
    public let image: CGImage
    /// The name the pretend device reports, e.g. "iPhone 17 Pro".
    public let deviceName: String

    /// `screenshot` wins when it can be read; its pixel size picks the device frame.
    /// Otherwise `model` names a device from the catalog (iPhone 17 Pro if unknown), and the
    /// generated `scene` is drawn at its resolution.
    public init(model: String?, screenshot: URL?, scene: DemoScene = .lock) {
        if let screenshot, let image = Self.load(screenshot) {
            self.image = image
            let resolved = DeviceCatalog.resolve(CGSize(width: image.width, height: image.height))
            deviceName = resolved.model?.name ?? (resolved.kind == .tablet ? "iPad" : "iPhone")
            return
        }
        let chosen = DeviceCatalog.models.first { $0.name.caseInsensitiveCompare(model ?? "") == .orderedSame }
            ?? DeviceCatalog.models.first { $0.name == "iPhone 17 Pro" }!
        let pixels = chosen.displays[0].pixels
        image = Self.draw(scene, width: scene.isLandscape ? pixels.long : pixels.short,
                          height: scene.isLandscape ? pixels.short : pixels.long)
        deviceName = chosen.name
    }

    private static func load(_ url: URL) -> CGImage? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        return CGImageSourceCreateImageAtIndex(source, 0, nil)
    }

    static func draw(_ scene: DemoScene, width: Int, height: Int) -> CGImage {
        let canvas = DemoCanvas(width: width, height: height)
        switch scene {
        case .lock: DemoLockScreen.draw(on: canvas, date: demoDate)
        case .home: DemoHomeScreen.draw(on: canvas, date: demoDate)
        case .video: DemoVideoScreen.draw(on: canvas)
        }
        return canvas.makeImage()
    }

    /// Fixed, so every screenshot shows the same day: Monday, September 14, 2026.
    private static let demoDate = DateComponents(calendar: .init(identifier: .gregorian), year: 2026, month: 9, day: 14, hour: 9, minute: 41).date!
}
