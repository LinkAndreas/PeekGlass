import Foundation

/// Everything the user can choose. Deliberately small.
public struct Preferences: Equatable, Sendable {
    public init(frame: FrameStyle = .dark, flipLandscape: Bool = false, playAudio: Bool = true,
                openWindowsAutomatically: Bool = true, bringToFrontOnConnect: Bool = true,
                keepNewWindowsOnTop: Bool = false, quitWhenLastWindowCloses: Bool = true,
                includeFrameInCaptures: Bool = true,
                screenshotFolder: URL? = nil, recordingFolder: URL? = nil,
                copyScreenshotWhenSaving: Bool = true, playScreenshotSound: Bool = true) {
        self.frame = frame
        self.flipLandscape = flipLandscape
        self.playAudio = playAudio
        self.openWindowsAutomatically = openWindowsAutomatically
        self.bringToFrontOnConnect = bringToFrontOnConnect
        self.keepNewWindowsOnTop = keepNewWindowsOnTop
        self.quitWhenLastWindowCloses = quitWhenLastWindowCloses
        self.includeFrameInCaptures = includeFrameInCaptures
        self.screenshotFolder = screenshotFolder
        self.recordingFolder = recordingFolder
        self.copyScreenshotWhenSaving = copyScreenshotWhenSaving
        self.playScreenshotSound = playScreenshotSound
    }

    // MARK: Mirroring

    public var frame: FrameStyle
    /// iOS doesn't report which way the device is turned in landscape.
    public var flipLandscape: Bool
    public var playAudio: Bool

    // MARK: Windows

    /// Every device that connects gets its own window. Off: only a window waiting for a
    /// device takes one; others are opened from the Window menu.
    public var openWindowsAutomatically: Bool
    /// Speculo comes to the front when a device's window opens for it.
    public var bringToFrontOnConnect: Bool
    public var keepNewWindowsOnTop: Bool
    public var quitWhenLastWindowCloses: Bool

    // MARK: Capture

    /// Off: screenshots and recordings show the bare screen even when the window has a frame.
    public var includeFrameInCaptures: Bool

    /// Where screenshots are saved; `nil` means the standard place (the Desktop).
    public var screenshotFolder: URL?
    /// Where recordings are saved; `nil` means the standard place (Movies).
    public var recordingFolder: URL?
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
    public var bezelColor: RGBA { frame.color ?? .black }
}
