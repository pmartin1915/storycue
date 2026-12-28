import SwiftUI

/// The consent card AND the permission-priming screen: the system camera/mic prompts
/// appear only after the confirm tap, with this explanation already on screen.
struct ConsentView: View {
    let deck: Deck
    let model: AppModel

    @Environment(\.paper) private var paper
    @State private var isBeginning = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.l) {
                Text(UICopy.consentTitle)
                    .font(.largeTitle)
                    .serif()
                    .accessibilityAddTraits(.isHeader)

                Text(UICopy.consentBody)
                    .font(.body)

                // The line to read aloud, large enough to hand the phone over.
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.s) {
                    Image(systemName: "quote.opening")
                        .font(.title)
                        .foregroundStyle(Color.accentColor)
                        .accessibilityHidden(true)
                    Text(UICopy.readAloudCallout)
                        .font(.title)
                        .serif()
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(DesignTokens.Spacing.l)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(paper.wash, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.card))

                PrivacyLine()

                Text(UICopy.permissionPrimer)
                    .font(.callout)
                    .foregroundStyle(DesignTokens.sub)

                if model.library.storage.isLow {
                    Text(UICopy.lowSpaceConsentNote)
                        .font(.callout)
                        .foregroundStyle(DesignTokens.sub)
                }
            }
            .foregroundStyle(DesignTokens.ink)
            .padding(DesignTokens.Spacing.l)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button {
                isBeginning = true
                Task {
                    await model.beginSession(deck: deck)
                    // Done/Finish pops back to this screen, so the button must re-enable.
                    isBeginning = false
                }
            } label: {
                // Disabled until the library loads: show that it is on its way, not dead.
                HStack(spacing: DesignTokens.Spacing.s) {
                    if !model.library.isLoaded {
                        ProgressView()
                            .tint(DesignTokens.onAccent)
                    }
                    Text(UICopy.consentConfirm)
                }
                .frame(maxWidth: .infinity)
            }
            .primaryAction()
            .disabled(isBeginning || !model.library.isLoaded)
            .accessibilityLabel(UICopy.consentConfirm)
            .accessibilityIdentifier("consentConfirm")
            .footer(paper)
        }
        .onPaper(paper)
        .toolbarVisibility(.hidden, for: .tabBar)
        .navigationTitle(deck.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
