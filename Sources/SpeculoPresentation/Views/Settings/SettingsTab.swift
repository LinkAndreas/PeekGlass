/// The tabs of the Settings window, one topic each; the raw value remembers the last one shown.
enum SettingsTab: String {
    /// How Speculo behaves.
    case general
    /// How the device looks on the Mac.
    case appearance
    /// How screenshots and recordings look.
    case captures
    /// The status bar captures show.
    case statusBar
    /// Where screenshots and recordings go.
    case saving
}
