import AppKit

/// Shows a saved file to the user.
@MainActor
protocol FileRevealing {
    func reveal(_ url: URL)
}

struct FinderRevealer: FileRevealing {
    func reveal(_ url: URL) {
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }
}
