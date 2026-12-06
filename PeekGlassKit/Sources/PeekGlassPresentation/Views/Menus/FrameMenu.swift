import SwiftUI
import PeekGlassDomain

/// The frame around every device, as a submenu.
struct FrameMenu: View {
    let settings: AppSettings

    var body: some View {
        @Bindable var settings = settings
        Picker(L10n.Menu.frame, selection: $settings.prefs.frame) {
            ForEach(FrameStyle.allCases) { style in
                Text(style.title).tag(style)
            }
        }
    }
}
