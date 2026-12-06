import AppKit

/// Background pictures, loaded from disk once and kept, so redrawing a view (full screen
/// shows one behind the device) doesn't read the file again. A picture that can't be read
/// is `nil`.
@MainActor
enum BackgroundImages {
    private static let cache = NSCache<NSURL, NSImage>()
    private static var missing: Set<URL> = []

    static func image(at url: URL) -> NSImage? {
        if let image = cache.object(forKey: url as NSURL) { return image }
        guard !missing.contains(url) else { return nil }
        guard let image = NSImage(contentsOf: url) else {
            missing.insert(url)
            return nil
        }
        cache.setObject(image, forKey: url as NSURL)
        return image
    }

    /// Reads `url` again next time, e.g. after it is chosen anew.
    static func forget(_ url: URL) {
        cache.removeObject(forKey: url as NSURL)
        missing.remove(url)
    }
}
