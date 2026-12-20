/// What demo mode's generated screen shows, chosen with `-PeekGlassDemoScene`. Every scene is
/// drawn at the chosen model's exact resolution and uses no words that would need translating,
/// so screenshots look the same in every language apart from the localized date.
public enum DemoScene: String, Sendable, CaseIterable {
    /// The lock screen: the date, 9:41, widgets and a song playing.
    case lock
    /// The Home Screen: widgets, a page of app icons and the Dock.
    case home
    /// A video playing full screen in landscape, which shows the Dynamic Island or notch at the
    /// side of the window (see Settings › Device › Dynamic Island in landscape).
    case video

    /// The scene named by a launch argument, `lock` when it names none.
    public init(argument: String?) {
        self = argument.flatMap { DemoScene(rawValue: $0.lowercased()) } ?? .lock
    }

    /// Whether the scene is drawn on its side.
    var isLandscape: Bool { self == .video }
}
