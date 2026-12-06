import AppKit
import PeekGlassDomain

/// Plays a camera shutter, following "Play user interface sound
/// effects" in System Settings. Falls back to "Tink" where that sound isn't found.
public struct SystemSoundFeedback: CaptureFeedback {
    public init() {}

    public func play() {
        let enabled = UserDefaults.standard.object(forKey: "com.apple.sound.uiaudio.enabled") as? Bool ?? true
        guard enabled, let sound = Self.sound else { return }
        // Restart it, so quick screenshots each make their sound.
        sound.stop()
        sound.play()
    }

    @MainActor private static let sound: NSSound? = {
        let shutter = URL(fileURLWithPath: "/System/Library/Components/CoreAudio.component/Contents/SharedSupport/SystemSounds/system/Shutter.aif")
        return NSSound(contentsOf: shutter, byReference: true) ?? NSSound(named: "Tink")
    }()
}
