import SwiftUI
import ShowGlassDomain

/// Behind a status message on the device screen: the icon's deep burgundy,
/// or a dark veil over the last picture when the screen is only locked.
struct StatusBackground: View {
    let dimmed: Bool

    var body: some View {
        if dimmed {
            Color.black.opacity(0.6)
        } else {
            LinearGradient(colors: [Brand.screenTop, Brand.screenBottom], startPoint: .top, endPoint: .bottom)
        }
    }
}
