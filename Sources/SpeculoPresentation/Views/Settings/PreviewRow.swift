import SwiftUI

/// A visual centered in its own row, with space above and below, for pictures at the top of a
/// section such as a preview or a picker of swatches.
struct PreviewRow<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
    }
}
