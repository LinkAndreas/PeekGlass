import SwiftUI
import ShowGlassDomain

/// The brand mark, title and one sentence: the top of every Devices screen.
struct StepHeader: View {
    let pose: BrandMark.Pose
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 18) {
            BrandMark(pose: pose)
                .padding(.bottom, 6)
            Text(title)
                .font(.system(.title2, design: .rounded, weight: .bold))
                .multilineTextAlignment(.center)
            Text(message)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
    }
}
