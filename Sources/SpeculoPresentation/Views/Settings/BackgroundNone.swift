/// What "no background" looks like where a background is chosen.
enum BackgroundNone {
    case transparent, black

    var title: String {
        switch self {
        case .transparent: "None"
        case .black: "Black"
        }
    }
}
