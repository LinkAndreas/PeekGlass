import AppKit
import SwiftUI

/// A folder choice: the standard folder unless another one is chosen.
struct FolderSetting: View {
    let title: String
    @Binding var folder: URL?
    let standard: FileManager.SearchPathDirectory

    var body: some View {
        LabeledContent(title) {
            Menu {
                Button("Choose…", action: choose)
                if folder != nil {
                    Divider()
                    Button("Use \(name(of: standardURL))") { folder = nil }
                }
            } label: {
                Label(name(of: shown), systemImage: "folder")
            }
            .fixedSize()
        }
        .help(shown.path)
    }

    private var standardURL: URL { FileManager.default.urls(for: standard, in: .userDomainMask)[0] }
    private var shown: URL { folder ?? standardURL }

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
        folder = url == standardURL ? nil : url
    }
}
