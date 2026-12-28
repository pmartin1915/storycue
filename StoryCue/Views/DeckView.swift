import SwiftUI

/// One deck, before the camera: what will be asked, so nobody is surprised by a question.
struct DeckView: View {
    let deck: Deck
    let model: AppModel

    @Environment(\.paper) private var paper

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.m) {
                DeckBanner(deckID: deck.id)
                    .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.card))
                Text(deck.title)
                    .font(.largeTitle)
                    .serif()
                    .accessibilityAddTraits(.isHeader)
                Text(UICopy.deckTeaser(deck.id))
                    .font(.body)
                    .foregroundStyle(DesignTokens.sub)
                VStack(spacing: 0) {
                    ForEach(Array(deck.questions.enumerated()), id: \.element.id) { index, question in
                        HStack(alignment: .firstTextBaseline, spacing: DesignTokens.Spacing.m) {
                            Text("\(index + 1)")
                                .font(.title3.italic().monospacedDigit())
                                .foregroundStyle(Color.accentColor)
                                .accessibilityHidden(true)
                            Text(question.text)
                                .font(.title3)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .serif()
                        .padding(.vertical, DesignTokens.Spacing.m)
                        .overlay(alignment: .bottom) {
                            DesignTokens.line.frame(height: DesignTokens.Size.hairline)
                        }
                    }
                }
            }
            .foregroundStyle(DesignTokens.ink)
            .padding(.horizontal, DesignTokens.Spacing.l)
            .padding(.bottom, DesignTokens.Spacing.l)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            NavigationLink {
                ConsentView(deck: deck, model: model)
            } label: {
                Text(UICopy.consentTitle).frame(maxWidth: .infinity)
            }
            .primaryAction()
            .accessibilityIdentifier("deckStart")
            .footer(paper)
        }
        .onPaper(paper)
        .navigationTitle(deck.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(removing: .title)   // the page says it, large
        .toolbarVisibility(.hidden, for: .tabBar)
    }
}
