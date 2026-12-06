import Foundation

/// Where screenshots and recordings are saved.
public protocol CaptureDestinations: Sendable {
    var screenshots: URL { get }
    var recordings: URL { get }
    /// The folder's name as the user knows it, e.g. "Pictures".
    func displayName(of folder: URL) -> String
    /// `chosen` if it is still a folder that exists (a drive can be unplugged, a folder
    /// deleted), else `standard`.
    func usableFolder(_ chosen: URL?, standard: URL) -> URL
    func fileExists(_ url: URL) -> Bool
}
