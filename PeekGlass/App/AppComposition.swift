import Foundation
import PeekGlassDomain
import PeekGlassData
import PeekGlassPresentation

/// The composition root: the one place that chooses concrete implementations and wires the
/// object graph. Everything else receives its dependencies; nothing reaches for a global.
@MainActor
final class AppComposition {
    let settings: AppSettings
    let devices: DevicesViewModel
    let recordings: RecordingRegistry
    /// Set in demo mode: a pretend device instead of real ones, for screenshots and recordings.
    private let demo: DemoScreen?

    init(arguments: UserDefaults = .standard) {
        demo = Self.demoScreen(from: arguments)
        settings = AppSettings(store: UserDefaultsPreferencesStore())
        if let demo {
            devices = DevicesViewModel(discovery: DemoDeviceDiscovery(screen: demo), authorization: DemoCaptureAuthorization())
        } else {
            devices = DevicesViewModel(discovery: AVDeviceDiscovery(), authorization: AVCaptureAuthorization())
        }
        recordings = RecordingRegistry()
    }

    /// Each mirror window gets its own view model, with its own capture pipeline.
    func makeMirrorViewModel() -> MirrorViewModel {
        if let demo {
            let capture = DemoDeviceCapture(screen: demo)
            return makeMirrorViewModel(
                capture: capture, preview: capture,
                screenshots: FrameScreenshotter(capture: capture, exporter: PNGImageExporter(),
                                                clipboard: PasteboardImageClipboard()),
                recorder: FrameScreenRecorder(capture: capture, writers: AssetMovieWriterFactory())
            )
        }
        let capture = AVDeviceCapture()
        return makeMirrorViewModel(
            capture: capture, preview: capture,
            screenshots: FrameScreenshotter(capture: capture, exporter: PNGImageExporter(),
                                            clipboard: PasteboardImageClipboard()),
            recorder: FrameScreenRecorder(capture: capture, writers: AssetMovieWriterFactory())
        )
    }

    private func makeMirrorViewModel(capture: DeviceCapturing, preview: CapturePreviewSource,
                                     screenshots: Screenshotting, recorder: ScreenRecording) -> MirrorViewModel {
        MirrorViewModel(dependencies: MirrorViewModel.Dependencies(
            capture: capture,
            preview: preview,
            screenshots: screenshots,
            recorder: recorder,
            recordings: recordings,
            feedback: SystemSoundFeedback(),
            revealer: FinderRevealer(),
            destinations: StandardCaptureDestinations(),
            naming: CaptureFileNaming()
        ))
    }

    /// Demo mode is switched on with launch arguments, e.g. from the "PeekGlass Demo" scheme:
    /// `-PeekGlassDemo "iPhone 17 Pro"` picks a device from the catalog (`YES` for the default),
    /// and `-PeekGlassDemoScreen <path>` shows a screenshot of your own instead of the generated
    /// screen. In the App Sandbox the screenshot must be in Pictures or Movies.
    private static func demoScreen(from arguments: UserDefaults) -> DemoScreen? {
        guard let model = arguments.string(forKey: "PeekGlassDemo") else { return nil }
        let screenshot = arguments.string(forKey: "PeekGlassDemoScreen").map {
            URL(fileURLWithPath: ($0 as NSString).expandingTildeInPath)
        }
        return DemoScreen(model: model, screenshot: screenshot)
    }
}

/// The capture adapters can host their own live preview. Declaring that here keeps the Data
/// layer unaware of the Presentation port it satisfies.
extension AVDeviceCapture: @retroactive CapturePreviewSource {}
extension DemoDeviceCapture: @retroactive CapturePreviewSource {}
