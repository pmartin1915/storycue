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
        static let card: CGFloat = 18      // cards, banners, callouts, the camera picture
        static let tile: CGFloat = 12      // small deck pictures and answer thumbnails
    }
    enum Motion {                          // nothing over 0.5 s
        static let morph = Animation.spring(duration: 0.3)
        static let fade = Animation.easeOut(duration: 0.2)
    }
    enum Size {
        static let hairline: CGFloat = 1
        static let deckArtWidth: CGFloat = 92
        static let deckBanner: CGFloat = 150
        static let stepHeight: CGFloat = 5       // one mark per question on the recorder
        static let cameraMinHeight: CGFloat = 180
        /// At accessibility text sizes the words and the buttons need the room more.
        static let cameraMinHeightLargeText: CGFloat = 80
        static let recordingRing: CGFloat = 4
        static let thumbnail: CGFloat = 72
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
    // Astra's colours (Perry's pick, 2026-12-27). The page, card and wash also come in white: see
    // `PaperPalette`, chosen in Settings.
    static let ink = Color("Ink")
    static let sub = Color("Sub")
    static let line = Color("Line")
    static let safe = Color("SafeGreen")
    /// The drawing for a deck; nil for anything that is not one of the five (recovered clips).
    static func deckArt(_ deckID: String) -> String? {
        switch deckID {
        case "grandparents": "DeckGrandparents"
        case "parents": "DeckParents"
        case "kids": "DeckKids"
        case "couples": "DeckCouples"
        case "holiday-table": "DeckHolidayTable"
        default: nil
        }
    }
    /// The ground of each drawing, so a wide banner continues it.
    static func deckGround(_ deckID: String) -> Color {
        switch deckID {
        case "grandparents": Color(red: 0.918, green: 0.765, blue: 0.467)
        case "parents": Color(red: 0.706, green: 0.784, blue: 0.694)
        case "kids": Color(red: 0.929, green: 0.702, blue: 0.604)
        case "couples": Color(red: 0.780, green: 0.745, blue: 0.843)
        case "holiday-table": Color(red: 0.827, green: 0.788, blue: 0.533)
        default: Color("Wash")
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
    static let warningSymbol = Color.accentColor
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
