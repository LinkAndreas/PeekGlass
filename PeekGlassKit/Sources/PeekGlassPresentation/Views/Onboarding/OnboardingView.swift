import SwiftUI
import PeekGlassDomain

/// The welcome window's content: one page at a time, and a footer with the page dots and the
/// page's one action. Follows access as it changes: granting it, here or in System Settings,
/// moves on to connecting, and losing it comes back to the access page.
struct OnboardingView: View {
    @Environment(DevicesViewModel.self) private var manager
    /// The welcome page was seen and left, so a later launch starts where help is needed.
    @AppStorage("onboarding.welcomed") private var welcomed = false
    @State private var step = OnboardingStep.welcome
    @State private var hasAppeared = false
    /// The page dots show the way through the pages; someone who opens the app ready to connect
    /// skips them, so they see no dots.
    @State private var showsProgress = true

    static let size = CGSize(width: 560, height: 620)

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch step {
                case .welcome: WelcomePage()
                case .access: AccessPage()
                case .connect: ConnectPage()
                }
            }
            .id(step)
            .transition(.asymmetric(
                insertion: .move(edge: .trailing).combined(with: .opacity),
                removal: .move(edge: .leading).combined(with: .opacity)
            ))
            .padding(.horizontal, 56)
            .padding(.top, 24)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .clipped()

            OnboardingFooter(step: step, showsProgress: showsProgress, next: leaveWelcome)
                .padding(.horizontal, 28)
                .padding(.vertical, 22)
        }
        .frame(width: Self.size.width)
        .frame(minHeight: Self.size.height, maxHeight: .infinity)
        // The content sits under the hidden title bar; the background runs up behind it too.
        .background(OnboardingBackground().ignoresSafeArea())
        .tint(Brand.accent)
        .onChange(of: manager.access, initial: true) { syncStep() }
        .onChange(of: manager.requestWentUnanswered) { syncStep() }
    }

    private func leaveWelcome() {
        welcomed = true
        withAnimation(.smooth(duration: 0.5)) {
            step = manager.isAuthorized ? .connect : .access
        }
    }

    /// The page access calls for. The first time without animation, so the window opens on it.
    private func syncStep() {
        let next: OnboardingStep
        if manager.isAuthorized {
            next = .connect
        } else if step == .welcome && !welcomed {
            next = .welcome
        } else {
            next = .access
        }
        if !hasAppeared {
            showsProgress = next != .connect
        } else if next != .connect {
            // Access was lost: the way back to connecting leads through the pages again.
            showsProgress = true
        }
        guard next != step else {
            hasAppeared = true
            return
        }
        if hasAppeared {
            withAnimation(.smooth(duration: 0.5)) { step = next }
        } else {
            step = next
            hasAppeared = true
        }
    }
}
