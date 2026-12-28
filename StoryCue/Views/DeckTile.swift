import SwiftUI

/// A deck's drawing, resizable. Anything that is not a deck gets a plain speech bubble.
struct DeckArt: View {
    let deckID: String

    var body: some View {
        if let name = DesignTokens.deckArt(deckID) {
            Image(name).resizable()
        } else {
            Image(systemName: "text.bubble")
                .resizable()
                .foregroundStyle(DesignTokens.sub)
        }
    }
}

/// The drawing whole, on its own ground, across the full width.
struct DeckBanner: View {
    let deckID: String

    var body: some View {
        DeckArt(deckID: deckID)
            .scaledToFit()
            .frame(height: DesignTokens.Size.deckBanner)
            .frame(maxWidth: .infinity)
            .background(DesignTokens.deckGround(deckID))
            .accessibilityHidden(true)
    }
}

struct DeckTile: View {
    let deckID: String

    @ScaledMetric(relativeTo: .title2) private var side: CGFloat = 60

    var body: some View {
        let cappedSide = min(side, 80)
        DeckArt(deckID: deckID)
            .scaledToFit()
            .padding(DesignTokens.deckArt(deckID) == nil ? DesignTokens.Spacing.l : 0)
            .frame(width: cappedSide, height: cappedSide)
            .background(DesignTokens.deckGround(deckID))
            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.tile))
            .accessibilityHidden(true)
    }
}

struct DeckRowLabel<Detail: View>: View {
    let deckID: String
    let title: String
    @ViewBuilder let detail: Detail

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.m) {
                    DeckTile(deckID: deckID)
                    text
                }
            } else {
                HStack(spacing: DesignTokens.Spacing.m) {
                    DeckTile(deckID: deckID)
                    text
                }
            }
        }
        .padding(.vertical, DesignTokens.Spacing.xs)
    }

    private var text: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
            Text(title)
                .font(.title3.weight(.semibold))
                .serif()
                .foregroundStyle(DesignTokens.ink)
            detail
        }
    }
}

/// A pressed card dims; it does not shrink, since it runs the width of the screen.
struct CardPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.7 : 1)
    }
}
