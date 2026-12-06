/// Live picture and sound from one device.
@MainActor
protocol DeviceCapturing: CapturePreviewSource {
    var frames: FrameStream { get }
    /// Connects to the device and starts the picture and sound. `onFailure` gets a readable reason.
    func start(deviceID: String, onFailure: @escaping @MainActor (String) -> Void)
    /// Re-creates the device input. Outputs, and so a running recording, stay attached.
    func restartInput()
    func stop()
    func setAudioPlayback(_ enabled: Bool)
    /// Calls `handler` after the system interrupted the capture or it failed at runtime.
    func onInterruption(_ handler: @escaping @MainActor () -> Void)
}
