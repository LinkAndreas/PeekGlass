import PeekGlassDomain

/// The kinds of background, chosen first so only that kind's options are shown.
enum BackgroundKind: CaseIterable, Identifiable {
    case none, color, gradient, picture

    var id: Self { self }

    init(_ background: CaptureBackground) {
        switch background {
        case .none: self = .none
        case .color: self = .color
        case .gradient: self = .gradient
        case .image: self = .picture
        }
    }

    func title(none: BackgroundNone) -> String {
        switch self {
        case .none: none.title
        case .color: L10n.Background.color
        case .gradient: L10n.Background.gradient
        case .picture: L10n.Background.picture
        }
    }
}
