import SwiftUI

/// The left column of the Device and Captures tabs: a live preview that stays beside the
/// controls that change it, named underneath.
struct PreviewColumn<Preview: View>: View {
    /// What the preview shows, e.g. “Titanium · Black”.
    let caption: String
    /// The pointer is over a choice that isn't made yet.
    let isPreviewing: Bool
    @ViewBuilder let preview: () -> Preview

    static var size: CGSize { CGSize(width: 236, height: 330) }

    var body: some View {
        VStack(spacing: 10) {
            preview()
                .frame(width: Self.size.width, height: Self.size.height)
            PreviewCaption(text: caption, isPreviewing: isPreviewing)
        }
        .padding(.top, 20)
        .padding(.leading, 28)
    }
}
