import Foundation
import PeekGlassDomain
import PeekGlassShared

/// Screenshots go to Pictures and recordings to Movies: the App Sandbox can open those
/// without asking, unlike the Desktop, which the user can still choose in Settings.
public struct StandardCaptureDestinations: CaptureDestinations {
    public init() {}

    public var screenshots: URL { HomeFolders.pictures }
    public var recordings: URL { HomeFolders.movies }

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
