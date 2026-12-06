import SpeculoDomain

extension CaptureAspect {
    var title: String {
        switch self {
        case .auto: "Automatic"
        case .square: "Square (1:1)"
        case .portrait: "Portrait (4:5)"
        case .landscape: "Widescreen (16:9)"
        case .story: "Story (9:16)"
        }
    }
}

extension BackgroundPreset {
    var title: String { rawValue.capitalized }
}
