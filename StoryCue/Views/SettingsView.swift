import SwiftUI

/// The page colour, and how much room the recordings take.
struct SettingsView: View {
    let library: Library

    @AppStorage(PaperChoice.key) private var paperChoice = PaperChoice.cream
    @Environment(\.paper) private var paper

    var body: some View {
        Form {
            Section {
                Picker(UICopy.paperTitle, selection: $paperChoice) {
                    ForEach(PaperChoice.allCases) { choice in
                        Text(UICopy.paperName(choice)).tag(choice)
                    }
                }
                .pickerStyle(.inline)
                .labelsHidden()
                .accessibilityIdentifier("paperPicker")
            } header: {
                Text(UICopy.paperTitle)
            } footer: {
                Text(UICopy.paperFootnote)
            }
            .listRowBackground(paper.card)

            Section(UICopy.storageTitle) {
                if library.storage.isLow {
                    Text(UICopy.lowSpaceBanner(library.storage.availableBytes))
                }
                Text(UICopy.storageFooter(
                    used: library.storage.usedBytes,
                    available: library.storage.availableBytes
                ))
                PrivacyLine()
            }
            .listRowBackground(paper.card)
        }
        .foregroundStyle(DesignTokens.ink)
        .scrollContentBackground(.hidden)
        .onPaper(paper)
        .navigationTitle(UICopy.settingsTitle)
        .onAppear { library.refreshStorage() }
    }
}
