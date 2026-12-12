import Foundation
import PeekGlassDomain
import PeekGlassShared

/// Demo mode never asks for the Desktop, nor stores an answer: captures go to Pictures and
/// Movies, as they do for someone who declined.
@MainActor
public final class DemoDesktopAccess: DesktopAccess {
    public let desktop = HomeFolders.desktop
    public let grantedFolder: URL? = nil
    public let wasAsked = true

    public init() {}

    public func record(answer: URL?) {}
}
