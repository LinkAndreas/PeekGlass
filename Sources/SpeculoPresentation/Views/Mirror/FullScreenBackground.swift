import SwiftUI
import SpeculoDomain

/// Behind the device in full screen: black, or the background chosen in Settings.
struct FullScreenBackground: View {
    let background: CaptureBackground

    var body: some View {
        if background == .none {
            Color.black
        } else {
            BackgroundFill(background: background)
        }
    }
}
