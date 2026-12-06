import PeekGlassDomain

extension FrameStyle {
    var title: String {
        switch self {
        case .dark: "Black"
        case .light: "Silver"
        case .titanium: "Titanium"
        case .gold: "Gold"
        case .blue: "Blue"
        case .orange: "Orange"
        case .sage: "Sage"
        case .lavender: "Lavender"
        case .custom: "Custom"
        case .none: "None"
        }
    }
}
