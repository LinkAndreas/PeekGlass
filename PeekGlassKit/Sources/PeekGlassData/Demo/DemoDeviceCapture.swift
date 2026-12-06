import AppKit
import CoreVideo
import PeekGlassDomain

/// Demo mode's capture: sends the demo screen as a steady stream of frames, so the window,
/// screenshots and recordings behave exactly as with a connected device.
@MainActor
public final class DemoDeviceCapture: DeviceCapturing {
    /// The latest picture and the feed for recordings, for the screenshot and recording adapters.
    let frames: FrameHub

    public var lastFrameDate: Date { frames.latestFrameDate }

    private let screen: DemoScreen
    private let queue = DispatchQueue(label: "PeekGlass.demo", qos: .userInteractive)
    private var timer: DispatchSourceTimer?

    public init(screen: DemoScreen) {
        self.screen = screen
        frames = FrameHub(queue: queue)
    }

    public func makePreviewLayer() -> CALayer {
        let layer = CALayer()
        layer.contents = screen.image
        layer.contentsGravity = .resizeAspect
        layer.backgroundColor = CGColor(gray: 0, alpha: 1)
        return layer
    }

    public func onPictureSizeChange(_ handler: @escaping @MainActor (CGSize) -> Void) {
        frames.onSizeChange = { size in
            Task { @MainActor in handler(size) }
        }
    }

    public func onInterruption(_ handler: @escaping @MainActor () -> Void) {}

    public func start(deviceID: String, onFailure: @escaping @MainActor (String) -> Void) {
        frames.reset()
        guard let buffer = Self.pixelBuffer(from: screen.image) else {
            onFailure(String(localized: "error.demo.screen", defaultValue: "The demo screen couldn’t be prepared.",
                             comment: "Demo mode only"))
            return
        }
        timer?.cancel()
        let frames = frames
        let timer = DispatchSource.makeTimerSource(queue: queue)
        // 30 frames a second, like a device whose screen is changing, so recordings play smoothly.
        timer.schedule(deadline: .now(), repeating: .milliseconds(33))
        timer.setEventHandler { frames.receive(buffer, at: FrameHub.hostTime) }
        timer.resume()
        self.timer = timer
    }

    public func restartInput() {}

    public func stop() {
        timer?.cancel()
        timer = nil
    }

    public func setAudioPlayback(_ enabled: Bool) {}

    private static func pixelBuffer(from image: CGImage) -> CVPixelBuffer? {
        var buffer: CVPixelBuffer?
        let attributes = [kCVPixelBufferCGImageCompatibilityKey: true,
                          kCVPixelBufferCGBitmapContextCompatibilityKey: true,
                          kCVPixelBufferIOSurfacePropertiesKey: [:]] as CFDictionary
        guard CVPixelBufferCreate(nil, image.width, image.height, kCVPixelFormatType_32BGRA, attributes, &buffer) == kCVReturnSuccess,
              let buffer else { return nil }
        CVPixelBufferLockBaseAddress(buffer, [])
        defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
        guard let context = CGContext(data: CVPixelBufferGetBaseAddress(buffer), width: image.width, height: image.height,
                                      bitsPerComponent: 8, bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
                                      space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)
        else { return nil }
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        return buffer
    }
}
