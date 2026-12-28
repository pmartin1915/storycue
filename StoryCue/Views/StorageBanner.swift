import SwiftUI

/// Low-space warning. No button: it informs, it never blocks recording.
struct StorageBanner: View {
    let availableBytes: Int64?

    @Environment(\.paper) private var paper

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(DesignTokens.warningSymbol)
                .accessibilityHidden(true)
            Text(UICopy.lowSpaceBanner(availableBytes))
                .font(.callout)
            Spacer(minLength: 0)
        }
        .padding(DesignTokens.Spacing.m)
        .background(paper.wash, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.card))
    }
}
