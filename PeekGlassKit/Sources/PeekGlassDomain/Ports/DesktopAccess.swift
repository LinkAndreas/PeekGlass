import Foundation

/// Saving to the Desktop, where screenshots and recordings go unless the user picks another
/// folder. The App Sandbox opens Pictures and Movies to the app but has no entitlement for the
/// Desktop, so the user grants it once, in an open panel pointed at it; until then, or if they
/// decline, captures go to Pictures and Movies.
@MainActor
public protocol DesktopAccess: AnyObject {
    /// The Desktop, where the panel opens.
    var desktop: URL { get }
    /// The Desktop, once the user has granted access to it.
    var grantedFolder: URL? { get }
    /// Whether the user has been asked, whatever they answered: they are asked only once.
    var wasAsked: Bool { get }
    /// Records the user's answer: the folder they allowed in the panel, or `nil` if they
    /// cancelled. Only the Desktop itself grants access.
    func record(answer: URL?)
}
