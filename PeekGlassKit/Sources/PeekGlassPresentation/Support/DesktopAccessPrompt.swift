import AppKit
import PeekGlassDomain

/// Asks once for the Desktop, right before the first capture that would be saved there: an
/// open panel already showing the Desktop, so allowing it takes one click.
@MainActor
enum DesktopAccessPrompt {
    static func askIfNeeded(_ access: DesktopAccess) {
        guard access.grantedFolder == nil, !access.wasAsked else { return }
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.canCreateDirectories = false
        panel.allowsMultipleSelection = false
        panel.directoryURL = access.desktop
        panel.message = L10n.Desktop.message
        panel.prompt = L10n.Desktop.allow
        access.record(answer: panel.runModal() == .OK ? panel.url : nil)
    }
}
