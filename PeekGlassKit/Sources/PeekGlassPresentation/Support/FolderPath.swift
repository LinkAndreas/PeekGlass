import Foundation
import PeekGlassShared

/// Folder paths as people know them: inside the home folder they start with “~”.
enum FolderPath {
    static func display(_ url: URL) -> String {
        let path = url.standardizedFileURL.path
        let home = HomeFolders.home.standardizedFileURL.path
        guard path == home || path.hasPrefix(home + "/") else { return path }
        return "~" + path.dropFirst(home.count)
    }
}
