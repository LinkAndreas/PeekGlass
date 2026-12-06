/// The tabs of the Settings window, one topic each; the raw value remembers the last one shown.
enum SettingsTab: String {
    /// How PeekGlass behaves.
    case general
    /// How the device looks on the Mac.
    case appearance
    /// How screenshots and recordings look.
    case captures
    /// Where screenshots and recordings go.
    case saving
}
