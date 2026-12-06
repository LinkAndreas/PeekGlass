import SwiftUI

/// Reports `value` into `hovered` while the pointer is over the view, and clears it on exit, so
/// a preview can show a choice before it is made.
struct HoverReport<Value: Equatable>: ViewModifier {
    @Binding var hovered: Value?
    let value: Value

    func body(content: Content) -> some View {
        content.onHover { inside in
            if inside {
                hovered = value
            } else if hovered == value {
                hovered = nil
            }
        }
    }
}
