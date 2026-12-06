import AppKit
import SwiftUI

/// A folder choice: the standard folder unless another one is chosen. A chosen folder can be
/// reset from the menu or with the reset button beside it.
struct FolderSetting: View {
    let title: String
    @Binding var folder: URL?
    /// The folder used when none is chosen.
    let standardURL: URL

    var body: some View {
        LabeledContent {
            HStack(spacing: 6) {
                if folder != nil {
                    Button(L10n.Folder.resetTo(name(of: standardURL)), systemImage: "arrow.uturn.backward") {
                        folder = nil
                    }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.borderless)
                    .help(L10n.Folder.resetTo(name(of: standardURL)))
                }
                Menu {
                    Button(L10n.Folder.choose, action: choose)
                    Button(L10n.Notice.showInFinder) { NSWorkspace.shared.activateFileViewerSelecting([shown]) }
                    Divider()
                    Button(L10n.Folder.resetTo(name(of: standardURL))) { folder = nil }
                        .disabled(folder == nil)
                } label: {
                    Label(name(of: shown), systemImage: "folder")
                }
                .fixedSize()
                .help(shown.path)
            }
        } label: {
            Text(title)
            if isMissing {
                Text(L10n.Folder.unavailable(name(of: folder!), name(of: standardURL)))
            }
        }
    }

    private var shown: URL { folder ?? standardURL }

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
        panel.directoryURL = shown
        panel.prompt = L10n.Common.choose
        guard panel.runModal() == .OK, let url = panel.url else { return }
        folder = url.standardizedFileURL == standardURL.standardizedFileURL ? nil : url
    }
}
