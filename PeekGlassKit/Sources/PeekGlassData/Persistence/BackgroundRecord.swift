import Foundation
import PeekGlassDomain

/// The stored shape of a `CaptureBackground`. Names are stable; unknown values become `.none`.
struct BackgroundRecord: Codable {
    var kind: String?
    var preset: String?
    var color: [Double]?
    var image: String?
    var imageBookmark: Data?

    init(_ background: CaptureBackground) {
        switch background {
        case .none: kind = "none"
        case .gradient(let preset): kind = "gradient"; self.preset = preset.rawValue
        case .color(let rgba): kind = "color"; color = [rgba.red, rgba.green, rgba.blue]
        case .image(let url):
            kind = "image"
            image = url.path
            imageBookmark = SecurityScopedBookmarks.data(for: url)
        }
    }

    var background: CaptureBackground {
        switch kind {
        case "gradient":
            if let preset = preset.flatMap(BackgroundPreset.init(rawValue:)) { return .gradient(preset) }
        case "color":
            if let color, color.count == 3 { return .color(RGBA(red: color[0], green: color[1], blue: color[2])) }
        case "image":
            if let url = SecurityScopedBookmarks.resolve(imageBookmark) { return .image(url) }
            if let image, !image.isEmpty { return .image(URL(fileURLWithPath: image)) }
        default: break
        }
        return .none
    }
}
