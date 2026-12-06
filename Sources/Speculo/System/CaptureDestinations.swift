import Foundation

/// Where screenshots and recordings are saved.
protocol CaptureDestinations: Sendable {
    var screenshots: URL { get }
    var recordings: URL { get }
    /// The folder's name as Finder shows it, e.g. "Desktop".
    func displayName(of folder: URL) -> String
}

/// Screenshots on the Desktop, recordings in Movies, like the system's own tools.
struct StandardCaptureDestinations: CaptureDestinations {
    var screenshots: URL { FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask)[0] }
    var recordings: URL { FileManager.default.urls(for: .moviesDirectory, in: .userDomainMask)[0] }

    func displayName(of folder: URL) -> String {
        FileManager.default.displayName(atPath: folder.path)
    }
}
