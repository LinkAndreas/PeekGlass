import SwiftUI
import ShowGlassDomain

/// Behind the device in full screen: black, or the background chosen in Settings. A picture
/// that can no longer be read is black too.
struct FullScreenBackground: View {
    let background: CaptureBackground

    var body: some View {
        if background == .none || isMissingPicture {
            Color.black
        } else {
            BackgroundFill(background: background)
        }
    }

    private var isMissingPicture: Bool {
        if case .image(let url) = background { BackgroundImages.image(at: url) == nil } else { false }
    }
}
