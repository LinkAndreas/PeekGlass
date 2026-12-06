import PeekGlassDomain

extension FrameStyle {
    var title: String {
        switch self {
        case .dark: L10n.Frame.black
        case .light: L10n.Frame.silver
        case .titanium: L10n.Frame.titanium
        case .gold: L10n.Frame.gold
        case .blue: L10n.Frame.blue
        case .orange: L10n.Frame.orange
        case .sage: L10n.Frame.sage
        case .lavender: L10n.Frame.lavender
        case .custom: L10n.Frame.custom
        case .none: L10n.Frame.none
        }
    }
}
