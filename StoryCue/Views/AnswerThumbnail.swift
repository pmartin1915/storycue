import AVFoundation
import SwiftUI

/// A still from the start of an answer, with a play mark. Read from the clip on this phone each
/// time and never saved. Until it is ready, or if it cannot be read, the deck's drawing stands in.
struct AnswerThumbnail: View {
    let source: URL
    let deckID: String
    var isDemo = false

    @State private var still: CGImage?

    var body: some View {
        Color.clear
            .frame(width: DesignTokens.Size.thumbnail, height: DesignTokens.Size.thumbnail)
            .overlay { picture.scaledToFill() }
            .overlay {
                Image(systemName: "play.fill")
                    .font(.footnote)
                    .foregroundStyle(.white)
                    .padding(DesignTokens.Spacing.s)
                    .background(DesignTokens.overCameraFill, in: Circle())
            }
            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.tile))
            .contentShape(Rectangle())
            .task(id: source) { still = await Self.still(from: source) }
    }

    @ViewBuilder
    private var picture: some View {
        if let still {
            Image(decorative: still, scale: 1).resizable()
        } else if isDemo {
            Image("DemoPortrait").resizable()
        } else {
            DeckArt(deckID: deckID)
        }
    }

    nonisolated private static func still(from url: URL) async -> CGImage? {
        let generator = AVAssetImageGenerator(asset: AVURLAsset(url: url))
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 320, height: 320)
        return try? await generator.image(at: CMTime(value: 1, timescale: 2)).image
    }
}
