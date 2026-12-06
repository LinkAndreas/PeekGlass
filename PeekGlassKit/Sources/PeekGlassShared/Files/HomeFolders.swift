import Foundation

/// The user's own folders. Inside the App Sandbox, `FileManager` points them into the app's
/// container; these are the real ones in the home folder, which the user recognises in Finder
/// and which the Pictures and Movies entitlements open up.
public enum HomeFolders {
    public static var pictures: URL { url(.picturesDirectory) }
    public static var movies: URL { url(.moviesDirectory) }

    public static func url(_ directory: FileManager.SearchPathDirectory) -> URL {
        let container = FileManager.default.urls(for: directory, in: .userDomainMask)[0]
        guard let entry = getpwuid(getuid()), let home = entry.pointee.pw_dir else { return container }
        return URL(fileURLWithPath: String(cString: home), isDirectory: true)
            .appendingPathComponent(container.lastPathComponent, isDirectory: true)
    }
}
