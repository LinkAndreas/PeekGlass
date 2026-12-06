import AppKit

/// Plays "Tink", following "Play user interface sound effects" in System Settings.
struct SystemSoundFeedback: CaptureFeedback {
    func play() {
        let enabled = UserDefaults.standard.object(forKey: "com.apple.sound.uiaudio.enabled") as? Bool ?? true
        if enabled { NSSound(named: "Tink")?.play() }
    }
}
