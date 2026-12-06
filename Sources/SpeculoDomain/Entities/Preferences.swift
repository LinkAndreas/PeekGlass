import Foundation

/// Everything the user can choose. Deliberately small.
public struct Preferences: Equatable, Sendable {
    public init(frame: FrameStyle = .dark, flipLandscape: Bool = false, playAudio: Bool = true) {
        self.frame = frame
        self.flipLandscape = flipLandscape
        self.playAudio = playAudio
    }

    public var frame: FrameStyle = .dark
    /// iOS doesn't report which way the device is turned in landscape.
    public var flipLandscape = false
    public var playAudio = true

    public var showBezel: Bool { frame != .none }
    public var bezelColor: RGBA { frame.color ?? .black }
}
