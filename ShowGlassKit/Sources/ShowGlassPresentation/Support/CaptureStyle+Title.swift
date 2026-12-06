import ShowGlassDomain

extension CaptureAspect {
    var title: String {
        switch self {
        case .auto: "Fit Device"
        case .square: "Square (1:1)"
        case .portrait: "Portrait (4:5)"
        case .landscape: "Landscape (16:9)"
        case .story: "Story (9:16)"
        }
    }
}

extension BackgroundPreset {
    var title: String { rawValue.capitalized }
}

extension SolidPreset {
    var title: String { rawValue.capitalized }
}
