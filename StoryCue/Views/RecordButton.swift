import SwiftUI

struct RecordButton: View {
    let primary: RecorderPresentation.Primary
    let label: String
    let action: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.paper) private var paper

    var body: some View {
        VStack(spacing: DesignTokens.Spacing.xs) {
            Button(action: action) {
                ZStack {
                    Circle()
                        .fill(paper.card)
                    Circle()
                        .strokeBorder(DesignTokens.ink, lineWidth: DesignTokens.RecordButton.ringWidth)

                    switch primary.glyph {
                    case .dot, .square:
                        let isSquare = primary.glyph == .square
                        RoundedRectangle(
                            cornerRadius: isSquare
                                ? DesignTokens.RecordButton.squareRadius
                                : DesignTokens.RecordButton.dot / 2
                        )
                        .fill(DesignTokens.recordingFill)
                        .frame(
                            width: isSquare
                                ? DesignTokens.RecordButton.square
                                : DesignTokens.RecordButton.dot,
                            height: isSquare
                                ? DesignTokens.RecordButton.square
                                : DesignTokens.RecordButton.dot
                        )
                        .animation(
                            reduceMotion ? nil : DesignTokens.Motion.morph,
                            value: primary.glyph
                        )
                    case .spinner:
                        ProgressView()
                            .tint(DesignTokens.ink)
                    case .cancel:
                        Image(systemName: "xmark")
                            .font(.title2.bold())
                            .foregroundStyle(DesignTokens.ink)
                    }
                }
                .frame(
                    width: DesignTokens.RecordButton.outer,
                    height: DesignTokens.RecordButton.outer
                )
                .contentShape(Circle())
            }
            .buttonStyle(PressScaleStyle())
            .disabled(primary == .saving || primary == .unavailable)
            .accessibilityLabel(label)
            .accessibilityIdentifier("recordButton")

            Text(label)
                .font(.footnote)
                .foregroundStyle(DesignTokens.ink)
                .accessibilityHidden(true)
        }
    }
}
