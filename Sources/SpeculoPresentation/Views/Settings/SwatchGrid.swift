import SwiftUI

/// Swatches in rows of a fixed length, right-aligned like the rest of the row's controls.
struct SwatchGrid<Item: Identifiable, Swatch: View>: View {
    let items: [Item]
    var columns = 8
    @ViewBuilder let swatch: (Item) -> Swatch

    var body: some View {
        Grid(horizontalSpacing: 2, verticalSpacing: 2) {
            ForEach(Array(stride(from: 0, to: items.count, by: columns)), id: \.self) { start in
                GridRow {
                    ForEach(items[start..<min(start + columns, items.count)]) { item in
                        swatch(item)
                    }
                }
            }
        }
    }
}
