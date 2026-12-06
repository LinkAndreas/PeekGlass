import Foundation
import SpeculoDomain

/// How preferences are stored: a data model separate from the domain's `Preferences`, so the
/// stored format can stay stable (or be migrated) while the domain evolves.
struct PreferencesRecord: Codable {
    var frame: String?
    var flipLandscape: Bool?
    var playAudio: Bool?
    var openWindowsAutomatically: Bool?
    var keepNewWindowsOnTop: Bool?
    var includeFrameInCaptures: Bool?
    var quitWhenLastWindowCloses: Bool?
    var bringToFrontOnConnect: Bool?
    var screenshotFolder: String?
    var recordingFolder: String?
    var copyScreenshotWhenSaving: Bool?
    var playScreenshotSound: Bool?

    init(_ preferences: Preferences) {
        frame = Self.frameKeys[preferences.frame]
        flipLandscape = preferences.flipLandscape
        playAudio = preferences.playAudio
        openWindowsAutomatically = preferences.openWindowsAutomatically
        keepNewWindowsOnTop = preferences.keepNewWindowsOnTop
        includeFrameInCaptures = preferences.includeFrameInCaptures
        quitWhenLastWindowCloses = preferences.quitWhenLastWindowCloses
        bringToFrontOnConnect = preferences.bringToFrontOnConnect
        screenshotFolder = preferences.screenshotFolder?.path
        recordingFolder = preferences.recordingFolder?.path
        copyScreenshotWhenSaving = preferences.copyScreenshotWhenSaving
        playScreenshotSound = preferences.playScreenshotSound
    }

    /// Missing or unknown values fall back to the defaults.
    var preferences: Preferences {
        var preferences = Preferences()
        if let frame, let style = Self.frameKeys.first(where: { $0.value == frame })?.key { preferences.frame = style }
        if let flipLandscape { preferences.flipLandscape = flipLandscape }
        if let playAudio { preferences.playAudio = playAudio }
        if let openWindowsAutomatically { preferences.openWindowsAutomatically = openWindowsAutomatically }
        if let keepNewWindowsOnTop { preferences.keepNewWindowsOnTop = keepNewWindowsOnTop }
        if let includeFrameInCaptures { preferences.includeFrameInCaptures = includeFrameInCaptures }
        if let quitWhenLastWindowCloses { preferences.quitWhenLastWindowCloses = quitWhenLastWindowCloses }
        if let bringToFrontOnConnect { preferences.bringToFrontOnConnect = bringToFrontOnConnect }
        preferences.screenshotFolder = Self.folder(screenshotFolder)
        preferences.recordingFolder = Self.folder(recordingFolder)
        if let copyScreenshotWhenSaving { preferences.copyScreenshotWhenSaving = copyScreenshotWhenSaving }
        if let playScreenshotSound { preferences.playScreenshotSound = playScreenshotSound }
        return preferences
    }

    /// Stored names; never change them, or saved choices are lost.
    private static let frameKeys: [FrameStyle: String] = [.dark: "dark", .light: "light", .none: "none"]

    private static func folder(_ path: String?) -> URL? {
        guard let path, !path.isEmpty else { return nil }
        return URL(fileURLWithPath: path, isDirectory: true)
    }
}
