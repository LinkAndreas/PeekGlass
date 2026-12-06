import SpeculoDomain

extension FrameStyle {
    var title: String {
        switch self {
        case .dark: "Dark"
        case .light: "Light"
        case .none: "None"
        }
    }
}
