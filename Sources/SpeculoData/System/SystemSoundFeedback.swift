import AppKit
import SpeculoDomain

/// Plays "Tink", following "Play user interface sound effects" in System Settings.
public struct SystemSoundFeedback: CaptureFeedback {
    public init() {}

    public func play() {
        let enabled = UserDefaults.standard.object(forKey: "com.apple.sound.uiaudio.enabled") as? Bool ?? true
        if enabled { NSSound(named: "Tink")?.play() }
    }
}
