import SwiftUI
import SpeculoDomain
import SpeculoShared

/// The live device and nothing else. Controls appear only while the pointer is over it.
struct DeviceView: View {
    let mirror: MirrorViewModel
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
            let shadow = DeviceShadow(margin: margin)
            // Keeps the controls clear of the screen's rounded corner: the curve's deepest
            // point is 0.29 × the radius in from each edge, plus breathing room.
            let controlInset = g.screenRadius * 0.29 + 8

            ZStack(alignment: .topLeading) {
                if window.isFullScreen {
                    Color.black
                }

                if prefs.showBezel {
                    BezelLayer(geometry: g, color: prefs.bezelColor, shadow: shadow)
                }

                // Black behind the video, so anti-aliased screen corners never pick up the bezel color.
                Path(g.screenPath)
                    .fill(.black)
                    .shadow(color: .black.opacity(prefs.showBezel ? 0 : shadow.opacity),
                            radius: shadow.radius, y: shadow.offset)

                CapturePreview(source: mirror.preview, cornerRadius: g.screenRadius)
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
                        WindowButtons(window: window)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                            .padding(controlInset)
                            .transition(.opacity)
                        HoverControls(mirror: mirror, window: window, settings: settings)
                            .frame(maxHeight: .infinity, alignment: .bottom)
                            .padding(.bottom, g.screen.height * 0.05)
                            .transition(.opacity)
                    }
                }
                .frame(width: g.screen.width, height: g.screen.height)
                .clipShape(RoundedRectangle(cornerRadius: g.screenRadius, style: .continuous))
                .position(x: g.screen.midX, y: g.screen.midY)

                if !window.isFullScreen {
                    ResizeHandles(outline: prefs.showBezel ? g.outer : g.screen,
                                  cornerRadius: prefs.showBezel ? g.outerRadius : g.screenRadius,
                                  window: window)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .gesture(
            DragGesture(minimumDistance: 1)
                .onChanged { _ in window.move() }
                .onEnded { _ in window.endMove() }
        )
        .onTapGesture(count: 2) { window.toggleFullScreen() }
        .onHover { inside in withAnimation(.easeOut(duration: 0.18)) { hovering = inside } }
        .animation(.easeOut(duration: 0.2), value: mirror.notice)
        .onChange(of: mirror.flashCount) {
            // The saved badge already confirms the capture.
            guard !reduceMotion else { return }
            flashOpacity = 0.7
            withAnimation(.easeOut(duration: 0.3)) { flashOpacity = 0 }
        }
        .contextMenu {
            MirrorMenuItems(context: MirrorContext(session: mirror, window: window), settings: settings)
        }
    }
}

/// Soft drop shadow that fits inside the window's transparent margin.
struct DeviceShadow {
    let radius: CGFloat
    let offset: CGFloat
    let opacity = 0.45

    init(margin: CGFloat) {
        radius = margin * 0.4
        offset = margin * 0.2
    }
}
