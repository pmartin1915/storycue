import SwiftUI

enum DesignTokens {
    enum Spacing {           // multiples of 4
        static let xs: CGFloat = 4
        static let s: CGFloat = 8
        static let m: CGFloat = 12
        static let l: CGFloat = 16
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
    }
    enum Radius {
        static let card: CGFloat = 12      // cards, banners, callouts
        static let tile: CGFloat = 10      // deck tiles
    }
    enum Motion {                          // nothing over 0.5 s
        static let morph = Animation.spring(duration: 0.3)
        static let fade = Animation.easeOut(duration: 0.2)
    }
    enum Size {
        static let handleWidth: CGFloat = 36   // the question card's drag-handle capsule
        static let handleHeight: CGFloat = 5
    }
    enum RecordButton {
        static let outer: CGFloat = 72
        static let ringWidth: CGFloat = 4
        static let dot: CGFloat = 58
        static let square: CGFloat = 28
        static let squareRadius: CGFloat = 6
    }
    /// The serif trial (design review row 6). Revert to `.default` in this one line.
    static let questionFontDesign: Font.Design = .serif
    static let onAccent = Color("OnAccent")
    /// Deck tiles: one terracotta family, never a rainbow (WW-0103 disagreement 4).
    static let tileFill = Color.accentColor.opacity(0.15)
    static let tileSymbol = Color.accentColor
    static func deckSymbol(_ deckID: String) -> String {
        switch deckID {
        case "grandparents": "house"
        case "parents": "figure.2.and.child.holdinghands"
        case "kids": "questionmark.bubble"
        case "couples": "heart"
        case "holiday-table": "fork.knife"
        default: "text.bubble"
        }
    }
    /// Translucent black behind text over the camera (white text over a pure-white feed: 8.52:1).
    static let overCameraFill = Color.black.opacity(0.7)
    /// The recording pill: darker than system red so white text clears 4.5:1 (measured 5.86:1,
    /// pinned by StyleLintTests.testOverCameraContrastRatios).
    static let recordingFill = Color(red: 0.78, green: 0.10, blue: 0.10)
    /// The recording pill in the last minute before the answer cap: amber with black ink
    /// (12.95:1), always paired with the "1 min left" word.
    static let capWarningFill = Color(red: 1.0, green: 0.76, blue: 0.03)
    static let capWarningInk = Color.black
    /// Warning symbols (low space, export failed); always paired with words.
    static let warningSymbol = Color.orange
    #if DEBUG
    static let demoBackdropTop = Color(red: 0.20, green: 0.13, blue: 0.09)
    static let demoBackdropBottom = Color(red: 0.06, green: 0.04, blue: 0.03)
    #endif
}

/// Quick scale dip while a control is pressed. Off under Reduce Motion (the label still
/// dims, so the press is visible without movement).
struct PressScaleStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.94 : 1)
            .opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.4)
            .animation(reduceMotion ? nil : DesignTokens.Motion.fade, value: configuration.isPressed)
    }
}

extension DesignTokens {
    /// Recorder Done / Next / Skip hit area: larger than the 44 pt minimum (one-handed, nervous).
    static let recorderTarget: CGFloat = 56
}

extension View {
    /// The one filled primary action of a screen: full width, large, accent fill,
    /// `OnAccent` label. Apply to a `Button` whose label is `Text`.
    func primaryAction() -> some View {
        self
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .foregroundStyle(DesignTokens.onAccent)
    }
}
