import Foundation
import PeekGlassDomain

/// Screenshots and recordings both land on the Desktop, where the system puts its own captures.
public struct StandardCaptureDestinations: CaptureDestinations {
    public init() {}

    public var screenshots: URL { FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask)[0] }
    public var recordings: URL { FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask)[0] }

    public func displayName(of folder: URL) -> String {
        FileManager.default.displayName(atPath: folder.path)
    }

    public func usableFolder(_ chosen: URL?, standard: URL) -> URL {
        var isFolder: ObjCBool = false
        guard let chosen, FileManager.default.fileExists(atPath: chosen.path, isDirectory: &isFolder),
              isFolder.boolValue else { return standard }
        return chosen
    }

    public func fileExists(_ url: URL) -> Bool {
        FileManager.default.fileExists(atPath: url.path)
    }
}
