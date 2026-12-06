import SwiftUI

/// The look every Settings tab shares: grouped sections with room around them, sized to
/// their content rather than scrolling.
struct SettingsForm: ViewModifier {
    func body(content: Content) -> some View {
        content
            .formStyle(.grouped)
            .scrollDisabled(true)
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
    }
}
