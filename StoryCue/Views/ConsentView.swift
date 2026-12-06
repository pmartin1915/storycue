import SwiftUI

/// The consent card AND the permission-priming screen: the system camera/mic prompts
/// appear only after the confirm tap, with this explanation already on screen.
struct ConsentView: View {
    let deck: Deck
    let model: AppModel

    @State private var isBeginning = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(UICopy.consentTitle)
                    .font(.largeTitle.bold())

                Text(UICopy.consentBody)
                    .font(.body)

                // The read-aloud line, in a quoted callout.
                HStack(alignment: .firstTextBaseline) {
                    Image(systemName: "quote.opening")
                        .foregroundStyle(.tint)
                        .accessibilityHidden(true)
                    Text(UICopy.readAloudCallout)
                        .font(.title3)
                        .fontDesign(DesignTokens.questionFontDesign)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.card))

                Text(UICopy.privacyNote)
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                Text(UICopy.permissionPrimer)
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                if model.library.storage.isLow {
                    Text(UICopy.lowSpaceConsentNote)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .safeAreaInset(edge: .bottom) {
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
            .padding(DesignTokens.Spacing.l)
            .background(.bar)
        }
        .navigationTitle(deck.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
