/// The device frame: a finish like the real devices', a custom color, or the bare screen.
public enum FrameStyle: CaseIterable, Identifiable, Sendable {
    case dark, light, titanium, gold, blue, orange, sage, lavender, custom, none
    public var id: Self { self }

    /// The finishes, in the order they are offered.
    public static let finishes: [FrameStyle] = [.dark, .light, .titanium, .gold, .blue, .orange, .sage, .lavender]

    /// The finish's color; `nil` for a custom color (see `Preferences.customFrameColor`) or no frame.
    public var color: RGBA? {
        switch self {
        case .dark: RGBA(hex: 0x2E2E30)
        case .light: RGBA(hex: 0xE4E2DD)
        case .titanium: RGBA(hex: 0xB9B3A8)
        case .gold: RGBA(hex: 0xE6D3AE)
        case .blue: RGBA(hex: 0x2F3D5A)
        case .orange: RGBA(hex: 0xE5733A)
        case .sage: RGBA(hex: 0xA7B59A)
        case .lavender: RGBA(hex: 0xC8BDDF)
        case .custom, .none: nil
        }
    }
}
