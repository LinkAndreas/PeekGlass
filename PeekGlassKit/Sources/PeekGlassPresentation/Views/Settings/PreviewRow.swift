import SwiftUI

/// A visual centered in its own row, with space above and below, for pictures at the top of a
/// section such as a preview or a picker of swatches. A caption, if given, sits at the bottom of
/// the same row and names the choice, so the two read as one setting.
struct PreviewRow<Content: View, Caption: View>: View {
    @ViewBuilder let content: () -> Content
    @ViewBuilder var caption: () -> Caption

    var body: some View {
        VStack(spacing: 18) {
            content()
                .frame(maxWidth: .infinity)
            caption()
        }
        .padding(.top, 12)
        .padding(.bottom, Caption.self == EmptyView.self ? 12 : 2)
    }
}

extension PreviewRow where Caption == EmptyView {
    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
        self.caption = { EmptyView() }
    }
}
