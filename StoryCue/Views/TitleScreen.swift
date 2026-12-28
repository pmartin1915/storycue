import SwiftUI

/// The brief title screen shown on every cold launch, over the app while the library
/// loads behind it. It matches the launch screen's colour, so launch flows into it.
/// Under Reduce Motion it simply disappears after the same hold.
struct TitleScreen: View {
    var body: some View {
        ZStack {
            Color("LaunchBackground").ignoresSafeArea()
            VStack(spacing: DesignTokens.Spacing.m) {
                TellfolkMark(wave: Color("LaunchBackground"))
                    .frame(width: DesignTokens.Size.thumbnail, height: DesignTokens.Size.thumbnail)
                Text(UICopy.appTitle)
                    .font(.largeTitle.bold().italic())
                    .fontDesign(DesignTokens.questionFontDesign)
                Text(UICopy.titleTagline)
                    .font(.title3)
                    .fontDesign(DesignTokens.questionFontDesign)
            }
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .padding()
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("titleScreen")
    }
}

struct TitleScreenModifier: ViewModifier {
    let isEnabled: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var visible = true

    /// Long enough to read the name, short enough not to be a wait.
    private static let hold: Duration = .milliseconds(1200)

    func body(content: Content) -> some View {
        content.overlay {
            if isEnabled && visible {
                TitleScreen()
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .task {
            guard isEnabled else { return }
            try? await Task.sleep(for: Self.hold)
            if reduceMotion {
                visible = false
            } else {
                withAnimation(DesignTokens.Motion.fade) { visible = false }
            }
        }
    }
}
