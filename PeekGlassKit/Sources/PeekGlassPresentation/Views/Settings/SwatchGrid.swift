import SwiftUI

/// Swatches in rows of nine, 10 pt apart, so none of them touch.
struct SwatchGrid<Content: View>: View {
    @ViewBuilder let content: () -> Content

    private let columns = Array(repeating: GridItem(.fixed(30), spacing: 4), count: 9)

    var body: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 4) {
            content()
        }
        .transition(.opacity)
    }
}
