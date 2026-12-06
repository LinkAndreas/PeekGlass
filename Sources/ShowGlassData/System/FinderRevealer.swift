import AppKit
import ShowGlassDomain

/// Shows files in Finder.
public struct FinderRevealer: FileRevealing {
    public init() {}

    public func reveal(_ url: URL) {
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }
}
