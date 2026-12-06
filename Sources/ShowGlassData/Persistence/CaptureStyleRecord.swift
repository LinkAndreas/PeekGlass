import Foundation
import ShowGlassDomain

/// The stored shape of `CaptureStyle`. Names are stable; unknown values fall back to defaults.
struct CaptureStyleRecord: Codable {
    var background: BackgroundRecord?
    var padding: Double?
    var shadow: Bool?
    var aspect: String?

    init(_ style: CaptureStyle) {
        background = BackgroundRecord(style.background)
        padding = style.padding
        shadow = style.shadow
        aspect = style.aspect.rawValue
    }

    var style: CaptureStyle {
        var style = CaptureStyle()
        if let background { style.background = background.background }
        if let padding {
            style.padding = min(max(padding, CaptureStyle.paddingRange.lowerBound), CaptureStyle.paddingRange.upperBound)
        }
        if let shadow { style.shadow = shadow }
        if let aspect = aspect.flatMap(CaptureAspect.init(rawValue:)) { style.aspect = aspect }
        return style
    }
}
