import Foundation

/// Everything the user can choose. Deliberately small.
public struct Preferences: Equatable, Sendable {
    public init(frame: FrameStyle = .dark, customFrameColor: RGBA = Preferences.defaultCustomFrameColor,
                flipLandscape: Bool = false, playAudio: Bool = true,
                fullScreenBackground: CaptureBackground = .none,
                fullScreenBackgroundColor: RGBA = Preferences.defaultBackgroundColor,
                openWindowsAutomatically: Bool = true, bringToFrontOnConnect: Bool = true,
                keepNewWindowsOnTop: Bool = false, quitWhenLastWindowCloses: Bool = true,
                includeFrameInCaptures: Bool = true, captureStyle: CaptureStyle = CaptureStyle(),
                captureBackgroundColor: RGBA = Preferences.defaultBackgroundColor,
                screenshotFolder: URL? = nil, recordingFolder: URL? = nil,
                recordingFormat: RecordingFormat = .mp4,
                copyScreenshotWhenSaving: Bool = true, playScreenshotSound: Bool = true) {
        self.frame = frame
        self.customFrameColor = customFrameColor
        self.flipLandscape = flipLandscape
        self.playAudio = playAudio
        self.fullScreenBackground = fullScreenBackground
        self.fullScreenBackgroundColor = fullScreenBackgroundColor
        self.openWindowsAutomatically = openWindowsAutomatically
        self.bringToFrontOnConnect = bringToFrontOnConnect
        self.keepNewWindowsOnTop = keepNewWindowsOnTop
        self.quitWhenLastWindowCloses = quitWhenLastWindowCloses
        self.includeFrameInCaptures = includeFrameInCaptures
        self.captureStyle = captureStyle
        self.captureBackgroundColor = captureBackgroundColor
        self.screenshotFolder = screenshotFolder
        self.recordingFolder = recordingFolder
        self.recordingFormat = recordingFormat
        self.copyScreenshotWhenSaving = copyScreenshotWhenSaving
        self.playScreenshotSound = playScreenshotSound
    }

    // MARK: Mirroring

    public var frame: FrameStyle
    /// The frame color when `frame` is `.custom`.
    public var customFrameColor: RGBA
    public static let defaultCustomFrameColor = RGBA(hex: 0x6B4E9B)
    /// iOS doesn't report which way the device is turned in landscape.
    public var flipLandscape: Bool
    public var playAudio: Bool
    /// Around the device in full screen; `.none` is black.
    public var fullScreenBackground: CaptureBackground
    /// The color last picked for the full-screen background, kept while another is chosen.
    public var fullScreenBackgroundColor: RGBA
    public static let defaultBackgroundColor = RGBA(hex: 0x1C1C1E)

    // MARK: Windows

    /// Every device that connects gets its own window. Off: only a window waiting for a
    /// device takes one; others are opened from the Window menu.
    public var openWindowsAutomatically: Bool
    /// PeekGlass comes to the front when a device's window opens for it.
    public var bringToFrontOnConnect: Bool
    public var keepNewWindowsOnTop: Bool
    public var quitWhenLastWindowCloses: Bool

    // MARK: Capture

    /// Off: screenshots and recordings show the bare screen even when the window has a frame.
    public var includeFrameInCaptures: Bool
    /// Background, padding, shadow and canvas shape of screenshots and recordings.
    public var captureStyle: CaptureStyle
    /// The color last picked for the capture background, kept while another is chosen.
    public var captureBackgroundColor: RGBA

    /// Where screenshots are saved; `nil` means the standard place (Pictures).
    public var screenshotFolder: URL?
    /// Where recordings are saved; `nil` means the standard place (Movies).
    public var recordingFolder: URL?
    public var recordingFormat: RecordingFormat
    /// A saved screenshot is put on the clipboard too.
    public var copyScreenshotWhenSaving: Bool
    public var playScreenshotSound: Bool

    public var showBezel: Bool { frame != .none }

    /// The preferences screenshots and recordings are rendered with.
    public var forCapture: Preferences {
        var capture = self
        if !includeFrameInCaptures { capture.frame = .none }
        return capture
    }

    /// Captures keep transparent areas (corners, padding) only without a background.
    public var capturesHaveTransparency: Bool {
        let capture = forCapture
        return capture.captureStyle.isPlain && capture.showBezel
    }
    /// Recordings keep the transparent areas only in a format that can hold them; otherwise
    /// those areas are black.
    public var recordingsHaveTransparency: Bool {
        capturesHaveTransparency && recordingFormat.keepsTransparency
    }
    public var bezelColor: RGBA { frameColor ?? .black }
    /// The frame's color, or `nil` without a frame.
    public var frameColor: RGBA? { frame == .custom ? customFrameColor : frame.color }
}
