import ShowGlassDomain
import ShowGlassData
import ShowGlassPresentation

/// The composition root: the one place that chooses concrete implementations and wires the
/// object graph. Everything else receives its dependencies; nothing reaches for a global.
@MainActor
final class AppComposition {
    let settings: AppSettings
    let devices: DevicesViewModel
    let recordings: RecordingRegistry

    init() {
        settings = AppSettings(store: UserDefaultsPreferencesStore())
        devices = DevicesViewModel(discovery: AVDeviceDiscovery(), authorization: AVCaptureAuthorization())
        recordings = RecordingRegistry()
    }

    /// Each mirror window gets its own view model, with its own capture pipeline.
    func makeMirrorViewModel() -> MirrorViewModel {
        let capture = AVDeviceCapture()
        return MirrorViewModel(dependencies: MirrorViewModel.Dependencies(
            capture: capture,
            preview: capture,
            screenshots: FrameScreenshotter(
                capture: capture,
                exporter: PNGImageExporter(),
                clipboard: PasteboardImageClipboard()
            ),
            recorder: FrameScreenRecorder(capture: capture, writers: AssetMovieWriterFactory()),
            recordings: recordings,
            feedback: SystemSoundFeedback(),
            revealer: FinderRevealer(),
            destinations: StandardCaptureDestinations(),
            naming: CaptureFileNaming()
        ))
    }
}

/// The capture adapter can host its own live preview. Declaring that here keeps the Data layer
/// unaware of the Presentation port it satisfies.
extension AVDeviceCapture: @retroactive CapturePreviewSource {}
