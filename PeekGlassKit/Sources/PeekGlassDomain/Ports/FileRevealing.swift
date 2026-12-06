import Foundation

/// Shows a saved file to the user.
@MainActor
public protocol FileRevealing {
    func reveal(_ url: URL)
}
