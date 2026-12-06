import SwiftUI

/// The right-click menu of a device window: the same commands as the menu bar, grouped
/// compactly with sizes in a submenu.
struct MirrorMenuItems: View {
    let context: MirrorContext?
    let settings: AppSettings

    var body: some View {
        CaptureMenuItems(context: context, settings: settings)
        Divider()
        SoundToggle(settings: settings)
        FrameMenu(settings: settings)
        Menu(L10n.Menu.size) { SizeMenuItems(context: context) }
        Divider()
        KeepOnTopToggle(context: context)
        FullScreenButton(context: context)
    }
}
