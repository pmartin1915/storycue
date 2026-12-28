import SwiftUI

/// The page behind everything: Astra's cream, or a white with a trace of cream so it does not glare
/// (Perry, 2026-12-27). A choice in Settings. Dark mode follows the phone and is the same for both.
enum PaperChoice: String, CaseIterable, Identifiable {
    case cream, white

    /// The `UserDefaults` key.
    static let key = "paper"

    var id: Self { self }

    var palette: PaperPalette {
        switch self {
        case .cream: PaperPalette(page: Color("Paper"), card: Color("Card"), wash: Color("Wash"))
        case .white: PaperPalette(page: Color("PaperWhite"), card: Color("CardWhite"), wash: Color("WashWhite"))
        }
    }
}

struct PaperPalette: Sendable {
    let page: Color
    /// Raised things: deck tiles, rows, secondary buttons.
    let card: Color
    /// Quiet notices and the line to read aloud.
    let wash: Color
}

extension EnvironmentValues {
    @Entry var paper: PaperPalette = PaperChoice.cream.palette
}

extension View {
    /// The page colour behind a whole screen, to its edges.
    func onPaper(_ paper: PaperPalette) -> some View {
        background(paper.page.ignoresSafeArea())
    }

    /// A card: filled, hairline edge, rounded.
    func paperCard(_ paper: PaperPalette) -> some View {
        self
            .background(paper.card)
            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: DesignTokens.Radius.card)
                    .strokeBorder(DesignTokens.line, lineWidth: DesignTokens.Size.hairline)
            }
    }

    /// The one action at the foot of a screen, on the page's own colour.
    func footer(_ paper: PaperPalette) -> some View {
        self
            .padding(.horizontal, DesignTokens.Spacing.xl)
            .padding(.vertical, DesignTokens.Spacing.m)
            .frame(maxWidth: .infinity)
            .background(alignment: .top) {
                paper.page
                    .ignoresSafeArea()
                    .overlay(alignment: .top) {
                        DesignTokens.line.frame(height: DesignTokens.Size.hairline)
                    }
            }
    }

    /// A tab's large title in the book face.
    func serifTitle(_ title: String) -> some View {
        self
            .navigationTitle(title)
            .toolbar {
                ToolbarItem(placement: .largeTitle) {
                    Text(title)
                        .font(.largeTitle)
                        .serif()
                        .foregroundStyle(DesignTokens.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityAddTraits(.isHeader)
                }
            }
    }

    /// Page titles, questions and the family's own words.
    func serif() -> some View { fontDesign(DesignTokens.questionFontDesign) }
}

/// The two speech marks with a voice in each, and the name.
struct Wordmark: View {
    @Environment(\.paper) private var paper
    @ScaledMetric(relativeTo: .title) private var side: CGFloat = 34

    var body: some View {
        HStack(spacing: DesignTokens.Spacing.s) {
            TellfolkMark(wave: paper.page)
                .frame(width: side, height: side)
            Text(UICopy.appTitle)
                .font(.title.bold().italic())
                .serif()
        }
        .foregroundStyle(Color.accentColor)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

struct TellfolkMark: View {
    /// The colour behind the mark: the voice is cut out of it.
    let wave: Color

    var body: some View {
        ZStack {
            Image("MarkQuotes").resizable().scaledToFit()
            Image("MarkWave").resizable().scaledToFit().foregroundStyle(wave)
        }
        .accessibilityHidden(true)
    }
}

/// "Recordings stay on this phone."
struct PrivacyLine: View {
    var body: some View {
        Label(UICopy.privacyNote, systemImage: "lock")
            .font(.callout)
            .foregroundStyle(DesignTokens.safe)
    }
}
