import PeekGlassDomain

extension CaptureAspect {
    var title: String {
        switch self {
        case .auto: L10n.Aspect.fit
        case .square: L10n.Aspect.square
        case .portrait: L10n.Aspect.portrait
        case .landscape: L10n.Aspect.landscape
        case .story: L10n.Aspect.story
        }
    }

    /// A name short enough for a small tile: “Fit” or the ratio itself.
    var shortTitle: String {
        switch self {
        case .auto: L10n.Aspect.fitShort
        case .square: "1:1"
        case .portrait: "4:5"
        case .landscape: "16:9"
        case .story: "9:16"
        }
    }
}

extension BackgroundPreset {
    var title: String {
        switch self {
        case .snow: L10n.Colors.snow
        case .peach: L10n.Colors.peach
        case .rose: L10n.Colors.rose
        case .berry: L10n.Colors.berry
        case .sunset: L10n.Colors.sunset
        case .citrus: L10n.Colors.citrus
        case .mint: L10n.Colors.mint
        case .forest: L10n.Colors.forest
        case .sky: L10n.Colors.sky
        case .ocean: L10n.Colors.ocean
        case .aurora: L10n.Colors.aurora
        case .lavender: L10n.Colors.lavender
        case .plum: L10n.Colors.plum
        case .dusk: L10n.Colors.dusk
        case .midnight: L10n.Colors.midnight
        case .graphite: L10n.Colors.graphite
        }
    }
}

extension SolidPreset {
    var title: String {
        switch self {
        case .white: L10n.Colors.white
        case .cloud: L10n.Colors.cloud
        case .silver: L10n.Colors.silver
        case .gray: L10n.Colors.gray
        case .slate: L10n.Colors.slate
        case .graphite: L10n.Colors.graphite
        case .charcoal: L10n.Colors.charcoal
        case .black: L10n.Colors.black
        case .red: L10n.Colors.red
        case .orange: L10n.Colors.orange
        case .yellow: L10n.Colors.yellow
        case .green: L10n.Colors.green
        case .teal: L10n.Colors.teal
        case .blue: L10n.Colors.blue
        case .indigo: L10n.Colors.indigo
        case .pink: L10n.Colors.pink
        }
    }
}
