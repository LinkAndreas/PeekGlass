import SwiftUI

/// "No frame": a neutral circle with a diagonal stroke.
struct NoFrameSymbol: View {
    var body: some View {
        ZStack {
            Color(nsColor: .windowBackgroundColor)
            Rectangle()
                .fill(.red)
                .frame(width: 1.5)
                .rotationEffect(.degrees(45))
        }
    }
}
