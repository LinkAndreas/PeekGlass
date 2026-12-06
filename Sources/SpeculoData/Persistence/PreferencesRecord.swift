import SpeculoDomain

/// How preferences are stored: a data model separate from the domain's `Preferences`, so the
/// stored format can stay stable (or be migrated) while the domain evolves.
struct PreferencesRecord: Codable {
    var frame: String?
    var flipLandscape: Bool?
    var playAudio: Bool?

    init(_ preferences: Preferences) {
        frame = Self.frameKeys[preferences.frame]
        flipLandscape = preferences.flipLandscape
        playAudio = preferences.playAudio
    }

    /// Missing or unknown values fall back to the defaults.
    var preferences: Preferences {
        var preferences = Preferences()
        if let frame, let style = Self.frameKeys.first(where: { $0.value == frame })?.key { preferences.frame = style }
        if let flipLandscape { preferences.flipLandscape = flipLandscape }
        if let playAudio { preferences.playAudio = playAudio }
        return preferences
    }

    /// Stored names; never change them, or saved choices are lost.
    private static let frameKeys: [FrameStyle: String] = [.dark: "dark", .light: "light", .none: "none"]
}
