import SwiftUI

/// The app icon's warm surface, with a soft rose light from the top.
struct OnboardingBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Brand.surfaceTop, Brand.surfaceBottom], startPoint: .top, endPoint: .bottom)
            RadialGradient(colors: [Brand.rose.opacity(0.2), .clear],
                           center: .top, startRadius: 0, endRadius: 420)
        }
        .ignoresSafeArea()
    }
}
