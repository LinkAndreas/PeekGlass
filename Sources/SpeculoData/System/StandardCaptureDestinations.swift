import Foundation
import SpeculoDomain

/// Screenshots on the Desktop, recordings in Movies, like the system's own tools.
public struct StandardCaptureDestinations: CaptureDestinations {
    public init() {}

    public var screenshots: URL { FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask)[0] }
    public var recordings: URL { FileManager.default.urls(for: .moviesDirectory, in: .userDomainMask)[0] }

    public func displayName(of folder: URL) -> String {
        FileManager.default.displayName(atPath: folder.path)
    }
}
