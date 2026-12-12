import Foundation

/// The user's own folders. Inside the App Sandbox, `FileManager` points them into the app's
/// container; these are the real ones in the home folder, which the user recognises in Finder
/// and which the Pictures and Movies entitlements (and the user, for the Desktop) open up.
public enum HomeFolders {
    public static var desktop: URL { url(.desktopDirectory) }
    public static var pictures: URL { url(.picturesDirectory) }
    public static var movies: URL { url(.moviesDirectory) }

    /// The real home folder, not the app's container.
    public static var home: URL {
        guard let entry = getpwuid(getuid()), let home = entry.pointee.pw_dir else {
            return FileManager.default.homeDirectoryForCurrentUser
        }
        return URL(fileURLWithPath: String(cString: home), isDirectory: true)
    }

    public static func url(_ directory: FileManager.SearchPathDirectory) -> URL {
        let container = FileManager.default.urls(for: directory, in: .userDomainMask)[0]
        guard getpwuid(getuid())?.pointee.pw_dir != nil else { return container }
        return home.appendingPathComponent(container.lastPathComponent, isDirectory: true)
    }
}
