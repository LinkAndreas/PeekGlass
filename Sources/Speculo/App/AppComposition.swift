/// The composition root: the one place that chooses concrete implementations and wires the
/// object graph. Everything else receives its dependencies; nothing reaches for a global.
@MainActor
final class AppComposition {
    let settings: AppSettings
    let devices: DeviceManager
    let recordings: RecordingRegistry

    init() {
        settings = AppSettings(store: UserDefaultsPreferencesStore())
        devices = DeviceManager(discovery: AVDeviceDiscovery(), authorization: AVCaptureAuthorization())
        recordings = RecordingRegistry()
    }

    /// Each mirror window gets its own session, with its own capture pipeline.
    func makeMirrorSession() -> MirrorSession {
        MirrorSession(dependencies: MirrorSession.Dependencies(
            capture: AVDeviceCapture(),
            screenshots: ScreenshotService(exporter: PNGImageExporter(), clipboard: PasteboardImageClipboard()),
            movieWriters: AssetMovieWriterFactory(),
            recordings: recordings,
            feedback: SystemSoundFeedback(),
            revealer: FinderRevealer(),
            destinations: StandardCaptureDestinations(),
            naming: CaptureFileNaming()
        ))
    }
}
