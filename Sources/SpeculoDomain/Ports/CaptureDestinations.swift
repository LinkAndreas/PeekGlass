import Foundation

/// Where screenshots and recordings are saved.
public protocol CaptureDestinations: Sendable {
    var screenshots: URL { get }
    var recordings: URL { get }
    /// The folder's name as the user knows it, e.g. "Desktop".
    func displayName(of folder: URL) -> String
}
