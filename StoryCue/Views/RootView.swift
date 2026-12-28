import SwiftUI

struct RootView: View {
    @Bindable var model: AppModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @AppStorage(PaperChoice.key) private var paperChoice = PaperChoice.cream
    @State private var page = Page.decks
    @State private var path: [Step] = []

    enum Page: Hashable { case decks, recordings, settings }

    var body: some View {
        TabView(selection: $page) {
            Tab(UICopy.decksTab, systemImage: "rectangle.stack", value: Page.decks) {
                decks
            }
            Tab(UICopy.libraryTitle, systemImage: "play.rectangle", value: Page.recordings) {
                NavigationStack {
                    LibraryView(model: model, chooseDeck: { page = .decks })
                }
            }
            Tab(UICopy.settingsTitle, systemImage: "gearshape", value: Page.settings) {
                NavigationStack {
                    SettingsView(library: model.library)
                }
            }
        }
        .environment(\.paper, paperChoice.palette)
        // On the tabs, not inside Decks: these must run whichever tab is showing.
        .onChange(of: model.active?.id) { _, id in
            if let id {
                page = .decks
                showRecorder(id)
            } else {
                path = []   // back to the decks; a kept recording opens next
            }
        }
        .onChange(of: model.finishedSessionID) { _, id in
            if let id {
                path = [.finished(id)]
            } else {
                path.removeAll { if case .finished = $0 { true } else { false } }
            }
        }
        .onChange(of: path) { old, new in
            // While a session is open its recorder is on screen, whatever popped it.
            if let id = model.active?.id { showRecorder(id) }
            if let id = model.finishedSessionID, old.contains(.finished(id)), !new.contains(.finished(id)) {
                model.finishedSessionID = nil
            }
        }
        .overlay(alignment: .bottom) {
            if let toast = model.toast {
                ToastView(text: toast.text)
                    // Clear of a screen's bottom action bar (the consent card's We're ready).
                    .padding(.bottom, DesignTokens.Spacing.xl * 4)
                    .transition(.opacity)
                    .id(toast.id)
            }
        }
        .animation(reduceMotion ? nil : DesignTokens.Motion.fade, value: model.toast)
        .task(id: model.toast?.id) {
            guard let shown = model.toast else { return }
            AccessibilityNotification.Announcement(shown.text).post()
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled, model.toast?.id == shown.id else { return }
            model.toast = nil
        }
    }

    /// Decks' own way through: deck, consent, recorder, the finished recording. One path, because
    /// pushing the recorder beside open links lost it (screenshots run, 2026-12-28): the session
    /// began and the screen never came.
    enum Step: Hashable {
        case deck(Deck.ID)
        case consent(Deck.ID)
        case recorder(UUID)
        case finished(UUID)
    }

    private var decks: some View {
        NavigationStack(path: $path) {
            DeckPickerView(model: model, openRecordings: { page = .recordings })
                .navigationDestination(for: Step.self) { step in
                    switch step {
                    case let .deck(id):
                        if let deck = Self.deck(id) { DeckView(deck: deck) }
                    case let .consent(id):
                        if let deck = Self.deck(id) { ConsentView(deck: deck, model: model) }
                    case let .recorder(id):
                        if let active = model.active, active.id == id {
                            RecorderView(session: active, model: model)
                                // A fresh view per session so its preview connects to the new
                                // capture service instead of reusing the previous one's
                                // (black) representable.
                                .id(ObjectIdentifier(active.store))
                        }
                    case let .finished(id):
                        SessionDetailView(sessionID: id, model: model, showsCompletion: true)
                    }
                }
        }
    }

    private func showRecorder(_ id: UUID) {
        if !path.contains(.recorder(id)) { path.append(.recorder(id)) }
    }

    private static func deck(_ id: Deck.ID) -> Deck? { Deck.v1Decks.first { $0.id == id } }
}

/// The confirmation capsule. Informs only: it never takes a tap.
struct ToastView: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.callout)
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .padding(.horizontal, DesignTokens.Spacing.l)
            .padding(.vertical, DesignTokens.Spacing.s)
            // The over-camera backing, not a material: a light material vanished on the
            // light grouped background (comeup-06 review shot). White on it clears 7:1 anywhere.
            .background(DesignTokens.overCameraFill, in: Capsule())
            .padding(.horizontal, DesignTokens.Spacing.l)
            .allowsHitTesting(false)
            .accessibilityIdentifier("toast")
    }
}
