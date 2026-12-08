/// The welcome window's pages, in order.
enum OnboardingStep: Int, CaseIterable {
    /// What PeekGlass does. Shown once.
    case welcome
    /// Camera and microphone access, which macOS requires to receive a device's screen and sound.
    case access
    /// Waiting for a device to be plugged in.
    case connect
}
