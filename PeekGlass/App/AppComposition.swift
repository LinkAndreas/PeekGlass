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
    /// The screenshot sound, shared by the mirror windows and Settings, which plays it on request.
    let shutter: CaptureFeedback = SystemSoundFeedback()
    /// Whether captures may go to the Desktop, shared by the mirror windows and Settings.
    let desktop: DesktopAccess
    /// Set in demo mode: a pretend device instead of real ones, for screenshots and recordings.
    private let demo: DemoScreen?
    var isDemo: Bool { demo != nil }
    /// Where the views keep their own small state (`@AppStorage`): the Settings tab, the last
    /// finish, whether the welcome page was seen. A demo gets a fresh, separate domain, so it
    /// starts the same every time and leaves the real app's state alone.
    let viewDefaults: UserDefaults

    init(arguments: UserDefaults = .standard) {
        demo = Self.demoScreen(from: arguments)
        viewDefaults = demo == nil ? arguments : Self.freshDemoDefaults()
        settings = AppSettings(store: demo == nil
            ? UserDefaultsPreferencesStore()
            : DemoPreferencesStore(json: arguments.string(forKey: "PeekGlassDemoPreferences")))
        if let demo {
            // `-PeekGlassDemoOnboarding YES` starts without access or a device: the welcome
            // window asks, and the device plugs itself in a moment after access is granted.
            // `-PeekGlassDemoUnplugged YES` starts with access but no device, as someone who has
            // set PeekGlass up does; the device plugs itself in after a while.
            let onboarding = arguments.bool(forKey: "PeekGlassDemoOnboarding")
            let unplugged = arguments.bool(forKey: "PeekGlassDemoUnplugged")
            let discovery = DemoDeviceDiscovery(screen: demo, connected: !onboarding && !unplugged)
            let authorization = DemoCaptureAuthorization(granted: !onboarding)
            if unplugged { discovery.plugIn(after: .seconds(8)) }
            authorization.onGranted = { discovery.plugIn(after: .seconds(4)) }
            devices = DevicesViewModel(discovery: discovery, authorization: authorization)
        } else {
            devices = DevicesViewModel(discovery: AVDeviceDiscovery(), authorization: AVCaptureAuthorization())
        }
        recordings = RecordingRegistry()
        desktop = demo == nil ? BookmarkedDesktopAccess() : DemoDesktopAccess()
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
            feedback: shutter,
            revealer: FinderRevealer(),
            destinations: StandardCaptureDestinations(),
            desktop: desktop,
            naming: CaptureFileNaming()
        ))
    }

    /// Demo mode is switched on with launch arguments, e.g. from the "PeekGlass Demo" scheme:
    /// `-PeekGlassDemo "iPhone 17 Pro"` picks a device from the catalog (`YES` for the default),
    /// `-PeekGlassDemoScene lock|home|video` picks the generated screen (see `DemoScene`), and
    /// `-PeekGlassDemoScreen <path>` shows a screenshot of your own instead. In the App Sandbox
    /// the screenshot must be in Pictures or Movies.
    /// A demo never touches the real preferences: it starts from the defaults, or from
    /// `-PeekGlassDemoPreferences <json>` in the stored format, and saves nothing. Wrap the JSON
    /// in a quoted plist string (`'"{\"frame\":\"titanium\"}"'`): bare JSON isn't a valid
    /// argument value, and macOS drops it.
    /// For screenshots of the app itself, `-PeekGlassDemoAppearance light|dark` fixes the
    /// appearance and `-PeekGlassDemoSettings YES` opens Settings, on the tab given with
    /// `-settings.tab general|appearance|captures|saving` (see AppDelegate), and
    /// `-PeekGlassDemoOnboarding YES` walks through the welcome window, and
    /// `-PeekGlassDemoUnplugged YES` opens it as a returning user, waiting for a device.
    /// Emptied at every launch; launch arguments such as `-settings.tab` still apply to it.
    private static func freshDemoDefaults() -> UserDefaults {
        let name = (Bundle.main.bundleIdentifier ?? "PeekGlass") + ".demo"
        UserDefaults.standard.removePersistentDomain(forName: name)
        return UserDefaults(suiteName: name) ?? .standard
    }

    private static func demoScreen(from arguments: UserDefaults) -> DemoScreen? {
        guard let model = arguments.string(forKey: "PeekGlassDemo") else { return nil }
        let screenshot = arguments.string(forKey: "PeekGlassDemoScreen").map {
            URL(fileURLWithPath: ($0 as NSString).expandingTildeInPath)
        }
        return DemoScreen(model: model, screenshot: screenshot,
                          scene: DemoScene(argument: arguments.string(forKey: "PeekGlassDemoScene")))
    }
}

/// The capture adapters can host their own live preview. Declaring that here keeps the Data
/// layer unaware of the Presentation port it satisfies.
extension AVDeviceCapture: @retroactive CapturePreviewSource {}
extension DemoDeviceCapture: @retroactive CapturePreviewSource {}
