import Foundation

/// Everything the user can choose. Deliberately small.
struct Preferences: Codable, Equatable, Sendable {
    var frame: FrameStyle = .dark
    /// iOS doesn't report which way the device is turned in landscape.
    var flipLandscape = false
    var playAudio = true

    var showBezel: Bool { frame != .none }
    var bezelColor: RGBA { frame.color ?? .black }
}
