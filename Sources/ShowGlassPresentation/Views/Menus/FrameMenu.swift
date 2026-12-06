import SwiftUI
import ShowGlassDomain

/// The frame around every device, as a submenu.
struct FrameMenu: View {
    let settings: AppSettings

    var body: some View {
        @Bindable var settings = settings
        Picker("Frame", selection: $settings.prefs.frame) {
            ForEach(FrameStyle.allCases) { style in
                Text(style.title).tag(style)
            }
        }
    }
}
