import Foundation

/// Live picture and sound from one device.
@MainActor
public protocol DeviceCapturing: AnyObject {
    /// When the last picture arrived: tells whether the device's display is on.
    var lastFrameDate: Date { get }
    /// Calls `handler` when the picture's size changes: the device rotated or unfolded.
    func onPictureSizeChange(_ handler: @escaping @MainActor (CGSize) -> Void)
    /// Calls `handler` after the system interrupted the capture or it failed at runtime.
    func onInterruption(_ handler: @escaping @MainActor () -> Void)
    /// Connects to the device and starts the picture and sound. `onFailure` gets a readable reason.
    func start(deviceID: String, onFailure: @escaping @MainActor (String) -> Void)
    /// Re-creates the device input. A running recording carries on.
    func restartInput()
    func stop()
    func setAudioPlayback(_ enabled: Bool)
}
