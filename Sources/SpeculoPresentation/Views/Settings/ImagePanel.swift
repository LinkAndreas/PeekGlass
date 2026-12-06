import AppKit
import UniformTypeIdentifiers

/// Asks for a picture to use as a background.
@MainActor
enum ImagePanel {
    static func choose(from current: URL? = nil) -> URL? {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.image]
        panel.canChooseDirectories = false
        panel.directoryURL = current?.deletingLastPathComponent()
            ?? FileManager.default.urls(for: .picturesDirectory, in: .userDomainMask).first
        panel.prompt = "Choose"
        panel.message = "Choose a picture for the background of screenshots and recordings."
        return panel.runModal() == .OK ? panel.url : nil
    }
}
