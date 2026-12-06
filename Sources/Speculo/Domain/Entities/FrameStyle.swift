/// The only look choice: a dark frame, a light frame, or the bare screen.
enum FrameStyle: CaseIterable, Identifiable, Sendable {
    case dark, light, none
    var id: Self { self }

    var color: RGBA? {
        switch self {
        case .dark: RGBA(hex: 0x2E2E30)
        case .light: RGBA(hex: 0xE4E2DD)
        case .none: nil
        }
    }
}
