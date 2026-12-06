import AVFoundation
import SwiftUI

/// The live device: bezel, screen, cutout, status, recording badge and hover controls.
struct DeviceView: View {
    let mirror: MirrorSession
    let window: WindowController
    let settings: AppSettings

    @State private var hovering = false
    @State private var flashOpacity = 0.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let prefs = settings.prefs
        GeometryReader { proxy in
            let full = CGRect(origin: .zero, size: proxy.size)
            let margin = window.isFullScreen
                ? min(full.width, full.height) * 0.06
                : WindowController.shadowMargin(in: full.size)
            let layout = DeviceLayout(screenPixels: mirror.videoSize, flip: prefs.flipLandscape)
            let g = layout.geometry(in: full.insetBy(dx: margin, dy: margin), bezel: prefs.showBezel)
            let shadow = Shadow(margin: margin)

            ZStack(alignment: .topLeading) {
                if window.isFullScreen {
                    BackdropView(prefs: prefs)
                }

                if prefs.showBezel {
                    BezelLayer(geometry: g, color: prefs.bezelColor, shadow: shadow)
                }

                // Black behind the video, so anti-aliased screen corners never pick up the bezel color.
                Path(g.screenPath)
                    .fill(.black)
                    .shadow(color: .black.opacity(prefs.showBezel ? 0 : shadow.opacity),
                            radius: shadow.radius, y: shadow.offset)

                CapturePreview(session: mirror.session, cornerRadius: g.screenRadius)
                    .frame(width: g.screen.width, height: g.screen.height)
                    .position(x: g.screen.midX, y: g.screen.midY)

                if let cutout = g.cutoutPath {
                    Path(cutout).fill(.black).clipShape(Path(g.screenPath))
                }

                ZStack {
                    StatusOverlay(state: mirror.state, deviceName: mirror.device?.name) { mirror.retry() }
                    Color.white.opacity(flashOpacity).allowsHitTesting(false)
                    if mirror.isRecording, let start = mirror.recordingStartedAt {
                        RecordingBadge(start: start)
                            .frame(maxHeight: .infinity, alignment: .top)
                            .padding(.top, g.screen.height * (layout.isLandscape ? 0.04 : 0.075))
                    }
                    if let notice = mirror.notice {
                        SavedBadge(notice: notice) { mirror.revealNotice() }
                            .frame(maxHeight: .infinity, alignment: .top)
                            .padding(.top, g.screen.height * (layout.isLandscape ? 0.14 : 0.13))
                            .transition(.opacity)
                    }
                    if hovering {
                        HoverControls(mirror: mirror, window: window, settings: settings)
                            .frame(maxHeight: .infinity, alignment: .bottom)
                            .padding(.bottom, g.screen.height * 0.05)
                            .transition(.opacity)
                    }
                }
                .frame(width: g.screen.width, height: g.screen.height)
                .clipShape(RoundedRectangle(cornerRadius: g.screenRadius, style: .continuous))
                .position(x: g.screen.midX, y: g.screen.midY)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .gesture(DragGesture(minimumDistance: 1).onChanged { _ in window.beginDrag() })
        .onHover { inside in withAnimation(.easeOut(duration: 0.15)) { hovering = inside } }
        .animation(.easeOut(duration: 0.2), value: mirror.notice)
        .onChange(of: mirror.flashCount) {
            // The saved badge already confirms the capture.
            guard !reduceMotion else { return }
            flashOpacity = 0.8
            withAnimation(.easeOut(duration: 0.35)) { flashOpacity = 0 }
        }
        .contextMenu {
            MirrorMenuItems(context: MirrorContext(session: mirror, window: window), settings: settings)
        }
    }
}

/// Soft drop shadow that fits inside the window's transparent margin.
private struct Shadow {
    let radius: CGFloat
    let offset: CGFloat
    let opacity = 0.45

    init(margin: CGFloat) {
        radius = margin * 0.4
        offset = margin * 0.2
    }
}

private struct BezelLayer: View {
    let geometry: DeviceGeometry
    let color: RGBA
    let shadow: Shadow

    var body: some View {
        ZStack(alignment: .topLeading) {
            Path(geometry.outerPath)
                .fill(color.color)
                .shadow(color: .black.opacity(shadow.opacity), radius: shadow.radius, y: shadow.offset)
            Path(geometry.edgePath).stroke(color.edge.color, lineWidth: geometry.edgeWidth)
            if let button = geometry.homeButton {
                Circle()
                    .fill(color.shade.color)
                    .overlay(Circle().stroke(color.edge.color, lineWidth: max(1, geometry.edgeWidth * 0.6)))
                    .frame(width: button.width, height: button.height)
                    .position(x: button.midX, y: button.midY)
            }
        }
    }
}

struct BackdropView: View {
    let prefs: Preferences

    var body: some View {
        switch prefs.backdrop {
        case .transparent:
            Color.black
        case .solid:
            prefs.backdropColor1.color
        case .gradient:
            LinearGradient(colors: [prefs.backdropColor1.color, prefs.backdropColor2.color],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }
}

private struct StatusOverlay: View {
    let state: MirrorSession.State
    let deviceName: String?
    let retry: () -> Void

    var body: some View {
        switch state {
        case .live:
            Color.clear
        case .idle:
            message(icon: "cable.connector", text: "Waiting for device…\nConnect it with a cable.")
        case .connecting:
            message(icon: nil, text: "Unlock \(deviceName ?? "your iPhone") and tap “Trust” if asked.")
        case .asleep:
            message(icon: "moon.zzz.fill", text: "Display is off or locked", dim: true)
        case .disconnected:
            message(icon: "cable.connector.slash", text: "Disconnected\nReconnect the cable to resume.")
        case .failed(let error):
            message(icon: "exclamationmark.triangle.fill", text: "Couldn’t start mirroring\n\(error)", showRetry: true)
        }
    }

    private func message(icon: String?, text: String, dim: Bool = false, showRetry: Bool = false) -> some View {
        VStack(spacing: 12) {
            if let icon {
                Image(systemName: icon).font(.largeTitle)
            } else {
                ProgressView().controlSize(.large)
            }
            Text(text).multilineTextAlignment(.center).font(.callout)
            if showRetry {
                Button("Try Again", action: retry)
            }
        }
        .foregroundStyle(.white.opacity(0.85))
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black.opacity(dim ? 0.55 : 1))
        .allowsHitTesting(showRetry)
        .accessibilityElement(children: .combine)
    }
}

private struct RecordingBadge: View {
    let start: Date

    var body: some View {
        TimelineView(.periodic(from: start, by: 1)) { context in
            let seconds = Int(context.date.timeIntervalSince(start))
            HStack(spacing: 6) {
                Circle().fill(.red).frame(width: 8, height: 8)
                Text(String(format: "%d:%02d", seconds / 60, seconds % 60)).monospacedDigit()
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(.black.opacity(0.6), in: Capsule())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Recording, \(seconds / 60) minutes \(seconds % 60) seconds")
        }
        .allowsHitTesting(false)
    }
}

/// "Saved to Desktop" confirmation; clicking it shows the file in Finder.
private struct SavedBadge: View {
    let notice: SavedNotice
    let reveal: () -> Void

    var body: some View {
        Button(action: reveal) {
            HStack(spacing: 6) {
                Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                Text(notice.text)
                if notice.url != nil {
                    Text("Show").underline()
                }
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(.black.opacity(0.7), in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(notice.url == nil)
        .help(notice.url == nil ? "" : "Show in Finder")
        .accessibilityLabel(notice.url == nil ? notice.text : "\(notice.text). Show in Finder")
    }
}

private struct HoverControls: View {
    let mirror: MirrorSession
    let window: WindowController
    let settings: AppSettings

    var body: some View {
        HStack(spacing: 4) {
            control("xmark", label: "Close", help: "Close (⌘W)") { window.close() }
            control("minus", label: "Minimize", help: "Minimize (⌘M)") { window.minimize() }
            Divider().frame(height: 16)

            control(mirror.isRecording ? "stop.circle.fill" : "record.circle",
                    label: mirror.isRecording ? "Stop Recording" : "Start Recording",
                    help: mirror.isRecording ? "Stop Recording (⌘R)" : "Start Recording (⌘R)",
                    tint: mirror.isRecording ? .red : nil) {
                mirror.toggleRecording(prefs: settings.prefs)
            }
            .disabled(!mirror.canCapture && !mirror.isRecording)

            control("camera", label: "Save Screenshot", help: "Save Screenshot (⌘S)") { mirror.saveScreenshot(prefs: settings.prefs) }
                .disabled(!mirror.canCapture)

            control(settings.prefs.playAudio ? "speaker.wave.2" : "speaker.slash",
                    label: settings.prefs.playAudio ? "Mute Device Audio" : "Play Device Audio",
                    help: "Play Audio (⇧⌘M)") {
                settings.prefs.playAudio.toggle()
            }

            control(window.isPinned ? "pin.fill" : "pin",
                    label: window.isPinned ? "Stop Keeping on Top" : "Keep on Top",
                    help: "Keep on Top (⌥⌘T)") { window.togglePin() }

            control(window.isFullScreen ? "arrow.down.right.and.arrow.up.left" : "arrow.up.left.and.arrow.down.right",
                    label: window.isFullScreen ? "Exit Full Screen" : "Enter Full Screen",
                    help: "Full Screen (⌃⌘F)") { window.toggleFullScreen() }

            SettingsLink {
                Image(systemName: "gearshape").frame(width: 28, height: 28).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Settings (⌘,)")
            .accessibilityLabel("Settings")
        }
        .font(.system(size: 14, weight: .medium))
        .foregroundStyle(.primary)
        .padding(.horizontal, 6)
        .padding(.vertical, 4)
        .background(.regularMaterial, in: Capsule())
        .environment(\.colorScheme, .dark)
    }

    private func control(_ symbol: String, label: String, help: String, tint: Color? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .foregroundStyle(tint ?? .primary)
                .frame(width: 28, height: 28)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(help)
        .accessibilityLabel(label)
    }
}

/// AVCaptureVideoPreviewLayer in a layer-hosting NSView, rounded via the layer because
/// SwiftUI clip shapes don't reliably clip AppKit-backed content.
struct CapturePreview: NSViewRepresentable {
    let session: AVCaptureSession
    let cornerRadius: CGFloat

    func makeNSView(context: Context) -> PreviewNSView { PreviewNSView(session: session) }

    func updateNSView(_ view: PreviewNSView, context: Context) {
        view.previewLayer.cornerRadius = cornerRadius
    }
}

final class PreviewNSView: NSView {
    let previewLayer: AVCaptureVideoPreviewLayer

    init(session: AVCaptureSession) {
        previewLayer = AVCaptureVideoPreviewLayer(session: session)
        super.init(frame: .zero)
        layer = CALayer()
        wantsLayer = true
        previewLayer.videoGravity = .resizeAspect
        previewLayer.backgroundColor = NSColor.black.cgColor
        previewLayer.masksToBounds = true
        previewLayer.cornerCurve = .continuous
        layer?.addSublayer(previewLayer)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    /// Transparent to the mouse: dragging, hover and the context menu are handled by SwiftUI.
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
    override var mouseDownCanMoveWindow: Bool { true }

    override func layout() {
        super.layout()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        previewLayer.frame = bounds
        CATransaction.commit()
    }
}
