import AppKit
import CoreImage
import SwiftUI
import UniformTypeIdentifiers

/// Frames any screenshot (dropped, pasted or chosen) with the current bezel and backdrop.
struct FramerView: View {
    @Environment(AppSettings.self) private var settings
    @State private var source: CIImage?
    @State private var sourceName = "Screenshot"
    @State private var renderer = FrameRenderer()
    @State private var previewRenderer = FrameRenderer()
    @State private var preview: CGImage?
    @State private var sourceVersion = 0
    @State private var isTargeted = false
    @State private var errorTitle = ""
    @State private var errorMessage: String?

    private static let renderQueue = DispatchQueue(label: "PhoneMirror.framer", qos: .userInitiated)

    private struct RenderKey: Equatable {
        let version: Int
        let prefs: Preferences
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                if let preview {
                    Image(decorative: preview, scale: 1)
                        .resizable()
                        .scaledToFit()
                        .padding(24)
                } else {
                    VStack(spacing: 10) {
                        Image(systemName: "photo.on.rectangle.angled").font(.system(size: 44, weight: .light))
                        Text("Drop a screenshot here").font(.headline)
                        Text("or paste one with ⌘V").foregroundStyle(.secondary)
                    }
                    .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(isTargeted ? Color.accentColor.opacity(0.12) : Color.secondary.opacity(0.06))
            .dropDestination(for: URL.self) { urls, _ in
                guard let url = urls.first else { return false }
                return load(url)
            } isTargeted: { isTargeted = $0 }

            Divider()

            HStack {
                Button("Choose…", action: choose)
                Button("Paste", action: paste)
                Spacer()
                SettingsLink { Text("Frame Style…") }
                Button("Copy", action: copy)
                    .disabled(source == nil)
                Button("Export…", action: export)
                    .keyboardShortcut("e")
                    .disabled(source == nil)
            }
            .padding(12)
        }
        .frame(minWidth: 520, minHeight: 520)
        .onPasteCommand(of: [.image, .fileURL]) { _ in paste() }
        .task(id: RenderKey(version: sourceVersion, prefs: settings.prefs)) {
            let image = await renderPreview(prefs: settings.prefs)
            if !Task.isCancelled { preview = image }
        }
        .alert(errorTitle, isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
    }

    /// Screen-sized preview, rendered off the main thread so the window and Settings stay responsive.
    private func renderPreview(prefs: Preferences) async -> CGImage? {
        guard let source else { return nil }
        let renderer = previewRenderer
        return await withCheckedContinuation { continuation in
            Self.renderQueue.async {
                let layout = DeviceLayout(screenPixels: source.extent.size, flip: prefs.flipLandscape)
                let canvas = FrameRenderer.canvasSize(layout: layout, prefs: prefs, maxLongEdge: 2048)
                let image = renderer.render(screen: source, layout: layout, prefs: prefs, canvas: canvas)
                continuation.resume(returning: renderer.cgImage(image, size: canvas))
            }
        }
    }

    /// Full-resolution framed image, rendered only for Copy and Export.
    private func renderFull() -> (image: CIImage, canvas: CGSize)? {
        guard let source else { return nil }
        let prefs = settings.prefs
        let layout = DeviceLayout(screenPixels: source.extent.size, flip: prefs.flipLandscape)
        let canvas = FrameRenderer.canvasSize(layout: layout, prefs: prefs, maxLongEdge: 8192)
        return (renderer.render(screen: source, layout: layout, prefs: prefs, canvas: canvas), canvas)
    }

    private func setSource(_ image: CIImage, name: String) {
        source = image.transformed(by: CGAffineTransform(translationX: -image.extent.minX, y: -image.extent.minY))
        sourceName = name
        sourceVersion += 1
    }

    private func report(_ title: String, _ message: String) {
        errorTitle = title
        errorMessage = message
    }

    @discardableResult
    private func load(_ url: URL, reportFailure: Bool = true) -> Bool {
        guard let image = CIImage(contentsOf: url, options: [.applyOrientationProperty: true]) else {
            if reportFailure {
                report("Couldn’t Open Image", "“\(url.lastPathComponent)” isn’t an image Phone Mirror can read.")
            }
            return false
        }
        setSource(image, name: url.deletingPathExtension().lastPathComponent)
        return true
    }

    private func choose() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.image]
        if panel.runModal() == .OK, let url = panel.url { load(url) }
    }

    private func paste() {
        let pasteboard = NSPasteboard.general
        if let url = (pasteboard.readObjects(forClasses: [NSURL.self]) as? [URL])?.first,
           load(url, reportFailure: false) { return }
        if let image = NSImage(pasteboard: pasteboard),
           let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) {
            setSource(CIImage(cgImage: cgImage), name: "Pasted Screenshot")
        } else {
            report("Nothing to Paste", "The clipboard doesn’t contain an image.")
        }
    }

    private func copy() {
        guard let full = renderFull(), let image = renderer.cgImage(full.image, size: full.canvas) else {
            report("Couldn’t Copy Image", "The framed image could not be rendered.")
            return
        }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.writeObjects([NSImage(cgImage: image, size: .zero)])
    }

    private func export() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.png]
        panel.nameFieldStringValue = "\(sourceName) framed.png"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        guard let full = renderFull(), let data = renderer.pngData(full.image) else {
            report("Couldn’t Export Image", "The framed image could not be rendered.")
            return
        }
        do {
            try data.write(to: url)
        } catch {
            report("Couldn’t Export Image", error.localizedDescription)
        }
    }
}
