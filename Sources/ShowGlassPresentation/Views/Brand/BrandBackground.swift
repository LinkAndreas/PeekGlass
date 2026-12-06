import SwiftUI
import ShowGlassDomain

/// The warm cream (or, in Dark Mode, deep burgundy) of the app icon's background.
struct BrandBackground: View {
    var body: some View {
        LinearGradient(colors: [Brand.surfaceTop, Brand.surfaceBottom], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
    }
}
