import PeekGlassDomain

extension CaptureBackground {
    /// The background's name, as the Settings previews give it.
    func title(none: BackgroundNone) -> String {
        switch self {
        case .none: none.title
        case .gradient(let preset): preset.title
        case .color(let rgba): SolidPreset(rgba)?.title ?? L10n.Background.customColor
        case .image(let url): url.lastPathComponent
        }
    }
}
