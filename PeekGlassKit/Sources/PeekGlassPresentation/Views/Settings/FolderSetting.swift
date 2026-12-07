import AppKit
import SwiftUI

/// A save folder as one row: the folder's name and where it is, a button to change it, one to
/// show it in Finder, and, once another folder is chosen, a link back to the standard one.
/// A chosen folder that is gone gets a warning right under it.
struct FolderSetting: View {
    @Binding var folder: URL?
    /// The folder used when none is chosen.
    let standardURL: URL

    var body: some View {
        HStack(spacing: 12) {
            SettingsIcon(systemImage: "folder.fill", color: .blue)
            VStack(alignment: .leading, spacing: 2) {
                Text(name(of: shown)).fontWeight(.medium)
                Text(FolderPath.display(shown))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .help(shown.path)
            if folder != nil {
                Button(L10n.Folder.resetTo(name(of: standardURL))) { folder = nil }
                    .buttonStyle(.link)
            }
            Button(L10n.Notice.showInFinder, systemImage: "magnifyingglass") {
                NSWorkspace.shared.activateFileViewerSelecting([shown])
            }
            .labelStyle(.iconOnly)
            .help(L10n.Notice.showInFinder)
            Button(L10n.Folder.change, action: choose)
        }
        if isMissing, let folder {
            StatusRow(title: name(of: folder), message: L10n.Folder.unavailable(name(of: folder), name(of: standardURL)))
        }
    }

    private var shown: URL { isMissing ? standardURL : folder ?? standardURL }

    /// The chosen folder is gone, for example on a drive that was unplugged.
    private var isMissing: Bool {
        guard let folder else { return false }
        var isFolder: ObjCBool = false
        return !FileManager.default.fileExists(atPath: folder.path, isDirectory: &isFolder) || !isFolder.boolValue
    }

    private func name(of url: URL) -> String {
        FileManager.default.displayName(atPath: url.path)
    }

    private func choose() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.canCreateDirectories = true
        panel.directoryURL = folder ?? standardURL
        panel.prompt = L10n.Common.choose
        guard panel.runModal() == .OK, let url = panel.url else { return }
        folder = url.standardizedFileURL == standardURL.standardizedFileURL ? nil : url
    }
}
