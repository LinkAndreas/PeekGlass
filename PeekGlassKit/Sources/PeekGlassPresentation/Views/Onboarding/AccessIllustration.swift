import SwiftUI

/// Camera and microphone, in the app icon's colors: what macOS will ask about.
struct AccessIllustration: View {
    var body: some View {
        HStack(spacing: 20) {
            AccessSymbol(systemImage: "video.fill")
            AccessSymbol(systemImage: "mic.fill")
        }
        .accessibilityHidden(true)
    }
}
