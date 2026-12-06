import AppKit
import SwiftUI

/// A folder choice: the standard folder unless another one is chosen. A chosen folder can be
/// reset from the menu or with the reset button beside it.
struct FolderSetting: View {
    let title: String
    @Binding var folder: URL?
    let standard: FileManager.SearchPathDirectory

    var body: some View {
        LabeledContent {
            HStack(spacing: 6) {
                if folder != nil {
                    Button("Reset to \(name(of: standardURL))", systemImage: "arrow.uturn.backward") {
                        folder = nil
                    }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.borderless)
                    .help("Reset to \(name(of: standardURL))")
                }
                Menu {
                    Button("Choose Folder…", action: choose)
                    Button("Show in Finder") { NSWorkspace.shared.activateFileViewerSelecting([shown]) }
                    Divider()
                    Button("Reset to \(name(of: standardURL))") { folder = nil }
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
                Text("\(name(of: folder!)) isn’t available, so captures go to \(name(of: standardURL)).")
            }
        }
    }

    private var standardURL: URL { FileManager.default.urls(for: standard, in: .userDomainMask)[0] }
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
        panel.prompt = "Choose"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        folder = url.standardizedFileURL == standardURL.standardizedFileURL ? nil : url
    }
}
