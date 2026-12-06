import Foundation

/// Records the device as the window shows it, with its sound.
@MainActor
public protocol ScreenRecording {
    func start(to url: URL, pictureSize: CGSize, preferences: Preferences) throws
    /// `completion` gets the finished file, or nil if nothing could be written.
    func stop(_ completion: @escaping @MainActor (URL?) -> Void)
}
