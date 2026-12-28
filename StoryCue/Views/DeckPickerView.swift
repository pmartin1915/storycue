import SwiftUI

/// Home: the five decks as illustrated cards, and above them anything that was cut off.
struct DeckPickerView: View {
    let model: AppModel
    let openRecordings: () -> Void

    @Environment(\.paper) private var paper

    private var recovered: [RecoveredClip] { model.library.recovered }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.m) {
                Wordmark()
                Text(UICopy.titleTagline)
                    .font(.largeTitle)
                    .serif()
                    .fixedSize(horizontal: false, vertical: true)
                if !recovered.isEmpty { recoveredCard }
                if model.library.storage.isLow {
                    StorageBanner(availableBytes: model.library.storage.availableBytes)
                }
                Text(UICopy.deckPickerTitle)
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, DesignTokens.Spacing.xs)
                ForEach(Deck.v1Decks) { deck in
                    NavigationLink {
                        DeckView(deck: deck, model: model)
                    } label: {
                        DeckCard(deck: deck)
                    }
                    .buttonStyle(CardPressStyle())
                    .accessibilityElement(children: .ignore)
                    .accessibilityAddTraits(.isButton)
                    .accessibilityLabel(
                        "\(deck.title), \(UICopy.deckTeaser(deck.id)), \(UICopy.questionCount(deck.questions.count))"
                    )
                    .accessibilityIdentifier("deck.\(deck.id)")
                }
            }
            .foregroundStyle(DesignTokens.ink)
            .padding(.horizontal, DesignTokens.Spacing.l)
            .padding(.vertical, DesignTokens.Spacing.s)
        }
        .onPaper(paper)
        // The page carries its own name; this one labels the way back here.
        .navigationTitle(UICopy.decksTab)
        .toolbarVisibility(.hidden, for: .navigationBar)
    }

    private var recoveredCard: some View {
        Button(action: openRecordings) {
            HStack(spacing: DesignTokens.Spacing.m) {
                Image(systemName: "clock.arrow.circlepath")
                    .font(.title3)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                    Text(UICopy.recoveredHeader).font(.body.weight(.semibold))
                    Text(UICopy.recoveredCard(recovered.count))
                        .font(.callout)
                        .foregroundStyle(DesignTokens.sub)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").accessibilityHidden(true)
            }
            .padding(DesignTokens.Spacing.m)
            .background(paper.wash, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.card))
            .contentShape(Rectangle())
        }
        .buttonStyle(CardPressStyle())
        .accessibilityIdentifier("recoveredCard")
    }
}

/// One deck on Home: its drawing down the left edge, its name and what it is about.
private struct DeckCard: View {
    let deck: Deck

    @Environment(\.paper) private var paper
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 0) {
                    DeckBanner(deckID: deck.id)
                    words
                }
            } else {
                words
                    .padding(.leading, DesignTokens.Size.deckArtWidth)
                    // Behind the words, so the drawing is always exactly as tall as they are.
                    .background(alignment: .leading) {
                        DeckArt(deckID: deck.id)
                            .scaledToFill()
                            .frame(width: DesignTokens.Size.deckArtWidth)
                            .frame(maxHeight: .infinity)
                            .clipped()
                    }
            }
        }
        .paperCard(paper)
        .contentShape(Rectangle())
    }

    private var words: some View {
        HStack(spacing: DesignTokens.Spacing.s) {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
                Text(deck.title)
                    .font(.title3.weight(.semibold))
                    .serif()
                    .foregroundStyle(DesignTokens.ink)
                Text(UICopy.deckTeaser(deck.id))
                    .font(.subheadline)
                    .foregroundStyle(DesignTokens.sub)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(DesignTokens.sub)
        }
        .padding(DesignTokens.Spacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
