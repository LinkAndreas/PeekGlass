import Foundation
import SpeculoDomain

/// Screenshots and recordings both land on the Desktop, where the system puts its own captures.
public struct StandardCaptureDestinations: CaptureDestinations {
    public init() {}

    public var screenshots: URL { FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask)[0] }
    public var recordings: URL { FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask)[0] }

    public func displayName(of folder: URL) -> String {
        FileManager.default.displayName(atPath: folder.path)
    }
}
