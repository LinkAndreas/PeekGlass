import Foundation
import SpeculoDomain

/// How preferences are stored: a data model separate from the domain's `Preferences`, so the
/// stored format can stay stable (or be migrated) while the domain evolves.
struct PreferencesRecord: Codable {
    var frame: String?
    var customFrameColor: [Double]?
    var flipLandscape: Bool?
    var playAudio: Bool?
    var fullScreenBackground: BackgroundRecord?
    var openWindowsAutomatically: Bool?
    var keepNewWindowsOnTop: Bool?
    var includeFrameInCaptures: Bool?
    var quitWhenLastWindowCloses: Bool?
    var bringToFrontOnConnect: Bool?
    var screenshotFolder: String?
    var recordingFolder: String?
    var copyScreenshotWhenSaving: Bool?
    var playScreenshotSound: Bool?
    var captureStyle: CaptureStyleRecord?
    /// Stored under its first name, from when the only choice was a clean status bar.
    var cleanStatusBar: Bool?
    /// The time, as stored before `statusBar` existed.
    var statusBarTime: String?
    var statusBar: StatusBarRecord?

    /// Each value is read on its own, so one that can't be read (an older or newer format)
    /// falls back to its default instead of discarding every preference.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        frame = container.lenient(String.self, forKey: .frame)
        customFrameColor = container.lenient([Double].self, forKey: .customFrameColor)
        flipLandscape = container.lenient(Bool.self, forKey: .flipLandscape)
        playAudio = container.lenient(Bool.self, forKey: .playAudio)
        fullScreenBackground = container.lenient(BackgroundRecord.self, forKey: .fullScreenBackground)
        openWindowsAutomatically = container.lenient(Bool.self, forKey: .openWindowsAutomatically)
        keepNewWindowsOnTop = container.lenient(Bool.self, forKey: .keepNewWindowsOnTop)
        includeFrameInCaptures = container.lenient(Bool.self, forKey: .includeFrameInCaptures)
        quitWhenLastWindowCloses = container.lenient(Bool.self, forKey: .quitWhenLastWindowCloses)
        bringToFrontOnConnect = container.lenient(Bool.self, forKey: .bringToFrontOnConnect)
        screenshotFolder = container.lenient(String.self, forKey: .screenshotFolder)
        recordingFolder = container.lenient(String.self, forKey: .recordingFolder)
        copyScreenshotWhenSaving = container.lenient(Bool.self, forKey: .copyScreenshotWhenSaving)
        playScreenshotSound = container.lenient(Bool.self, forKey: .playScreenshotSound)
        captureStyle = container.lenient(CaptureStyleRecord.self, forKey: .captureStyle)
        cleanStatusBar = container.lenient(Bool.self, forKey: .cleanStatusBar)
        statusBarTime = container.lenient(String.self, forKey: .statusBarTime)
        statusBar = container.lenient(StatusBarRecord.self, forKey: .statusBar)
    }

    private enum CodingKeys: String, CodingKey {
        case frame
        case customFrameColor
        case flipLandscape
        case playAudio
        case fullScreenBackground
        case openWindowsAutomatically
        case keepNewWindowsOnTop
        case includeFrameInCaptures
        case quitWhenLastWindowCloses
        case bringToFrontOnConnect
        case screenshotFolder
        case recordingFolder
        case copyScreenshotWhenSaving
        case playScreenshotSound
        case captureStyle
        case cleanStatusBar
        case statusBarTime
        case statusBar
    }

    init(_ preferences: Preferences) {
        frame = Self.frameKeys[preferences.frame]
        let custom = preferences.customFrameColor
        customFrameColor = [custom.red, custom.green, custom.blue]
        flipLandscape = preferences.flipLandscape
        playAudio = preferences.playAudio
        fullScreenBackground = BackgroundRecord(preferences.fullScreenBackground)
        openWindowsAutomatically = preferences.openWindowsAutomatically
        keepNewWindowsOnTop = preferences.keepNewWindowsOnTop
        includeFrameInCaptures = preferences.includeFrameInCaptures
        quitWhenLastWindowCloses = preferences.quitWhenLastWindowCloses
        bringToFrontOnConnect = preferences.bringToFrontOnConnect
        screenshotFolder = preferences.screenshotFolder?.path
        recordingFolder = preferences.recordingFolder?.path
        copyScreenshotWhenSaving = preferences.copyScreenshotWhenSaving
        playScreenshotSound = preferences.playScreenshotSound
        captureStyle = CaptureStyleRecord(preferences.captureStyle)
        cleanStatusBar = preferences.overridesStatusBar
        statusBar = StatusBarRecord(preferences.statusBar)
    }

    /// Missing or unknown values fall back to the defaults.
    var preferences: Preferences {
        var preferences = Preferences()
        if let frame, let style = Self.frameKeys.first(where: { $0.value == frame })?.key { preferences.frame = style }
        if let customFrameColor, customFrameColor.count == 3 {
            preferences.customFrameColor = RGBA(red: customFrameColor[0], green: customFrameColor[1], blue: customFrameColor[2])
        }
        if let flipLandscape { preferences.flipLandscape = flipLandscape }
        if let playAudio { preferences.playAudio = playAudio }
        if let fullScreenBackground { preferences.fullScreenBackground = fullScreenBackground.background }
        if let openWindowsAutomatically { preferences.openWindowsAutomatically = openWindowsAutomatically }
        if let keepNewWindowsOnTop { preferences.keepNewWindowsOnTop = keepNewWindowsOnTop }
        if let includeFrameInCaptures { preferences.includeFrameInCaptures = includeFrameInCaptures }
        if let quitWhenLastWindowCloses { preferences.quitWhenLastWindowCloses = quitWhenLastWindowCloses }
        if let bringToFrontOnConnect { preferences.bringToFrontOnConnect = bringToFrontOnConnect }
        preferences.screenshotFolder = Self.folder(screenshotFolder)
        preferences.recordingFolder = Self.folder(recordingFolder)
        if let copyScreenshotWhenSaving { preferences.copyScreenshotWhenSaving = copyScreenshotWhenSaving }
        if let playScreenshotSound { preferences.playScreenshotSound = playScreenshotSound }
        if let captureStyle { preferences.captureStyle = captureStyle.style }
        if let cleanStatusBar { preferences.overridesStatusBar = cleanStatusBar }
        if let statusBar {
            preferences.statusBar = statusBar.statusBar
        } else if let statusBarTime, !statusBarTime.isEmpty {
            preferences.statusBar.time = statusBarTime
        }
        return preferences
    }

    /// Stored names; never change them, or saved choices are lost.
    private static let frameKeys: [FrameStyle: String] = [
        .dark: "dark", .light: "light", .titanium: "titanium", .gold: "gold", .blue: "blue",
        .orange: "orange", .sage: "sage", .lavender: "lavender", .custom: "custom", .none: "none"
    ]

    private static func folder(_ path: String?) -> URL? {
        guard let path, !path.isEmpty else { return nil }
        return URL(fileURLWithPath: path, isDirectory: true)
    }
}

extension KeyedDecodingContainer {
    /// The value for `key`, or `nil` when it is missing or can't be decoded.
    func lenient<T: Decodable>(_ type: T.Type, forKey key: Key) -> T? {
        (try? decodeIfPresent(type, forKey: key)) ?? nil
    }
}
