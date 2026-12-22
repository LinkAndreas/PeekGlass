import Foundation
import PeekGlassDomain

/// How preferences are stored: a data model separate from the domain's `Preferences`, so the
/// stored format can stay stable (or be migrated) while the domain evolves.
struct PreferencesRecord: Codable {
    var frame: String?
    var customFrameColor: [Double]?
    var flipLandscape: Bool?
    var playAudio: Bool?
    var fullScreenBackground: BackgroundRecord?
    var fullScreenBackgroundColor: [Double]?
    var captureBackgroundColor: [Double]?
    var openWindowsAutomatically: Bool?
    var keepNewWindowsOnTop: Bool?
    var includeFrameInCaptures: Bool?
    var quitWhenLastWindowCloses: Bool?
    var bringToFrontOnConnect: Bool?
    var screenshotFolder: String?
    var recordingFolder: String?
    var screenshotFolderBookmark: Data?
    var recordingFolderBookmark: Data?
    var recordingFormat: String?
    var copyScreenshotWhenSaving: Bool?
    var playScreenshotSound: Bool?
    var captureStyle: CaptureStyleRecord?

    /// Each value is read on its own, so one that can't be read (an older or newer format)
    /// falls back to its default instead of discarding every preference.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        frame = container.lenient(String.self, forKey: .frame)
        customFrameColor = container.lenient([Double].self, forKey: .customFrameColor)
        flipLandscape = container.lenient(Bool.self, forKey: .flipLandscape)
        playAudio = container.lenient(Bool.self, forKey: .playAudio)
        fullScreenBackground = container.lenient(BackgroundRecord.self, forKey: .fullScreenBackground)
        fullScreenBackgroundColor = container.lenient([Double].self, forKey: .fullScreenBackgroundColor)
        captureBackgroundColor = container.lenient([Double].self, forKey: .captureBackgroundColor)
        openWindowsAutomatically = container.lenient(Bool.self, forKey: .openWindowsAutomatically)
        keepNewWindowsOnTop = container.lenient(Bool.self, forKey: .keepNewWindowsOnTop)
        includeFrameInCaptures = container.lenient(Bool.self, forKey: .includeFrameInCaptures)
        quitWhenLastWindowCloses = container.lenient(Bool.self, forKey: .quitWhenLastWindowCloses)
        bringToFrontOnConnect = container.lenient(Bool.self, forKey: .bringToFrontOnConnect)
        screenshotFolder = container.lenient(String.self, forKey: .screenshotFolder)
        recordingFolder = container.lenient(String.self, forKey: .recordingFolder)
        screenshotFolderBookmark = container.lenient(Data.self, forKey: .screenshotFolderBookmark)
        recordingFolderBookmark = container.lenient(Data.self, forKey: .recordingFolderBookmark)
        recordingFormat = container.lenient(String.self, forKey: .recordingFormat)
        copyScreenshotWhenSaving = container.lenient(Bool.self, forKey: .copyScreenshotWhenSaving)
        playScreenshotSound = container.lenient(Bool.self, forKey: .playScreenshotSound)
        captureStyle = container.lenient(CaptureStyleRecord.self, forKey: .captureStyle)
    }

    private enum CodingKeys: String, CodingKey {
        case frame
        case customFrameColor
        case flipLandscape
        case playAudio
        case fullScreenBackground
        case fullScreenBackgroundColor
        case captureBackgroundColor
        case openWindowsAutomatically
        case keepNewWindowsOnTop
        case includeFrameInCaptures
        case quitWhenLastWindowCloses
        case bringToFrontOnConnect
        case screenshotFolder
        case recordingFolder
        case screenshotFolderBookmark
        case recordingFolderBookmark
        case recordingFormat
        case copyScreenshotWhenSaving
        case playScreenshotSound
        case captureStyle
    }

    init(_ preferences: Preferences) {
        frame = Self.frameKeys[preferences.frame]
        let custom = preferences.customFrameColor
        customFrameColor = [custom.red, custom.green, custom.blue]
        flipLandscape = preferences.flipLandscape
        playAudio = preferences.playAudio
        fullScreenBackground = BackgroundRecord(preferences.fullScreenBackground)
        fullScreenBackgroundColor = Self.components(preferences.fullScreenBackgroundColor)
        captureBackgroundColor = Self.components(preferences.captureBackgroundColor)
        openWindowsAutomatically = preferences.openWindowsAutomatically
        keepNewWindowsOnTop = preferences.keepNewWindowsOnTop
        includeFrameInCaptures = preferences.includeFrameInCaptures
        quitWhenLastWindowCloses = preferences.quitWhenLastWindowCloses
        bringToFrontOnConnect = preferences.bringToFrontOnConnect
        screenshotFolder = preferences.screenshotFolder?.path
        recordingFolder = preferences.recordingFolder?.path
        screenshotFolderBookmark = SecurityScopedBookmarks.data(for: preferences.screenshotFolder)
        recordingFolderBookmark = SecurityScopedBookmarks.data(for: preferences.recordingFolder)
        recordingFormat = Self.formatKeys[preferences.recordingFormat]
        copyScreenshotWhenSaving = preferences.copyScreenshotWhenSaving
        playScreenshotSound = preferences.playScreenshotSound
        captureStyle = CaptureStyleRecord(preferences.captureStyle)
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
        if let color = Self.color(fullScreenBackgroundColor) { preferences.fullScreenBackgroundColor = color }
        if let color = Self.color(captureBackgroundColor) { preferences.captureBackgroundColor = color }
        if let openWindowsAutomatically { preferences.openWindowsAutomatically = openWindowsAutomatically }
        if let keepNewWindowsOnTop { preferences.keepNewWindowsOnTop = keepNewWindowsOnTop }
        if let includeFrameInCaptures { preferences.includeFrameInCaptures = includeFrameInCaptures }
        if let quitWhenLastWindowCloses { preferences.quitWhenLastWindowCloses = quitWhenLastWindowCloses }
        if let bringToFrontOnConnect { preferences.bringToFrontOnConnect = bringToFrontOnConnect }
        preferences.screenshotFolder = Self.folder(screenshotFolderBookmark, path: screenshotFolder)
        preferences.recordingFolder = Self.folder(recordingFolderBookmark, path: recordingFolder)
        if let recordingFormat, let format = Self.formatKeys.first(where: { $0.value == recordingFormat })?.key {
            preferences.recordingFormat = format
        }
        if let copyScreenshotWhenSaving { preferences.copyScreenshotWhenSaving = copyScreenshotWhenSaving }
        if let playScreenshotSound { preferences.playScreenshotSound = playScreenshotSound }
        if let captureStyle { preferences.captureStyle = captureStyle.style }
        return preferences
    }

    /// Stored names; never change them, or saved choices are lost.
    private static let frameKeys: [FrameStyle: String] = [
        .dark: "dark", .light: "light", .titanium: "titanium", .gold: "gold", .blue: "blue",
        .orange: "orange", .sage: "sage", .lavender: "lavender", .custom: "custom", .none: "none"
    ]

    /// Stored names; never change them, or saved choices are lost.
    private static let formatKeys: [RecordingFormat: String] = [.mp4: "mp4", .mp4H264: "mp4-h264", .mov: "mov"]

    private static func components(_ color: RGBA) -> [Double] {
        [color.red, color.green, color.blue]
    }

    private static func color(_ components: [Double]?) -> RGBA? {
        guard let components, components.count == 3 else { return nil }
        return RGBA(red: components[0], green: components[1], blue: components[2])
    }

    /// The bookmark reopens the folder in the App Sandbox; the path is the fallback when it
    /// can't be resolved, so the choice still shows (as unavailable) in Settings.
    private static func folder(_ bookmark: Data?, path: String?) -> URL? {
        if let url = SecurityScopedBookmarks.resolve(bookmark) { return url }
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
