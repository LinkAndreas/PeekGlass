import SwiftUI

/// The camera, in the app icon's colors: what macOS will ask about.
struct AccessIllustration: View {
    var body: some View {
        AccessSymbol(systemImage: "video.fill")
            .accessibilityHidden(true)
    }
}
