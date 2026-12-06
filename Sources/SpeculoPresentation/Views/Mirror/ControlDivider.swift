import SwiftUI

/// Separates groups of buttons inside a control capsule.
struct ControlDivider: View {
    var body: some View {
        Rectangle()
            .fill(.white.opacity(0.18))
            .frame(width: 1, height: 18)
            .padding(.horizontal, 4)
    }
}
