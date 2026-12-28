import SwiftUI
import UIKit

struct RecorderView: View {
    let session: AppModel.ActiveSession
    let model: AppModel

    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var countdown: Int?
    @State private var countdownTask: Task<Void, Never>?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.paper) private var paper

    private var store: SessionStore { session.store }

    private var presentation: RecorderPresentation {
        RecorderPresentation.make(
            state: store.state,
            availability: store.captureAvailability,
            hasAudioInput: store.hasAudioInput,
            elapsed: store.elapsedInSegment,
            countdown: countdown
        )
    }

    var body: some View {
        ZStack {
            paper.page.ignoresSafeArea()

            VStack(spacing: DesignTokens.Spacing.m) {
                // The camera gets the room the question and the controls leave. The question sits
                // under the picture, so it never covers a face.
                cameraPicture
                questionArea
                // At accessibility sizes a banner can be taller than the phone, so it scrolls with
                // the question and never pushes Record off the screen.
                if !dynamicTypeSize.isAccessibilitySize { bannerRow }
                controlsRow
                    .padding(.bottom, DesignTokens.Spacing.s)
            }
            .padding(.horizontal)
            // Covered by the blocking overlay: VoiceOver must not walk the hidden recorder.
            // The Done button lives in the navigation bar, outside this, so it stays reachable.
            .accessibilityHidden(presentation.blocking != .none)

            if presentation.blocking != .none {
                blockingOverlay
            }
        }
        .sensoryFeedback(Haptics.recordToggle, trigger: presentation.primary) { old, new in
            (old == .pause) != (new == .pause)
        }
        .sensoryFeedback(Haptics.step, trigger: store.state.questionIndex)
        .task { store.startTicker() }
        .onDisappear { cancelCountdown() }
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)   // no empty large-title band above the camera
        .toolbarVisibility(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(UICopy.done) {
                    cancelCountdown()
                    Task { await model.endSession() }
                }
                .frame(minWidth: DesignTokens.recorderTarget, minHeight: DesignTokens.recorderTarget)
                .contentShape(Rectangle())
                .disabled(!presentation.canLeave)
                .accessibilityLabel(UICopy.done)
                .accessibilityHint(presentation.canLeave ? "" : UICopy.doneDisabledHint)
                .accessibilityIdentifier("doneButton")
            }
            // Only while recording, so an empty item never leaves a glass bubble behind.
            if presentation.showsRecordingDot {
                ToolbarItem(placement: .topBarTrailing) {
                    recordingIndicator
                }
                .sharedBackgroundVisibility(.hidden)
            }
        }
        .onChange(of: scenePhase) { old, new in
            if new != .active {
                cancelCountdown()
            }
            if let event = ScenePhaseMapping.event(from: old, to: new) {
                store.send(event)
            }
        }
        .onChange(of: presentation.blocking) { _, new in
            if new != .none { cancelCountdown() }
        }
        // The filmer is looking at the subject, not the screen: speak what changed.
        .onChange(of: presentation.countdownText) { _, new in
            if let new { announce(new) }
        }
        .onChange(of: presentation.showsRecordingDot) { _, isRecording in
            if isRecording { announce(UICopy.recordingIndicator) }
        }
        .onChange(of: presentation.banner) { _, new in
            if let text = bannerString(new) { announce(text) }
        }
        .onChange(of: nearsCap) { _, isNear in
            if isNear { announce(UICopy.nearCapAnnouncement) }
        }
    }

    /// The last minute before the ten-minute answer cap pauses the take.
    private var nearsCap: Bool {
        RecorderPresentation.nearsCap(
            elapsed: store.elapsedInSegment,
            cap: SessionStore.segmentCap,
            isRecording: presentation.showsRecordingDot
        )
    }

    private func announce(_ text: String) {
        AccessibilityNotification.Announcement(text).post()
    }

    private func bannerString(_ banner: RecorderPresentation.Banner) -> String? {
        switch banner {
        case .none: nil
        case .readAloud: UICopy.readAloudBanner
        case .noAudio: UICopy.noAudioBanner
        case let .paused(reason): UICopy.pausedBanner(reason)
        }
    }

    // MARK: - Camera

    /// The whole upright picture, uncropped, so what is in the frame is what is recorded. A red
    /// edge while the camera is writing.
    private var cameraPicture: some View {
        preview
            .aspectRatio(9.0 / 16.0, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.Radius.card))
            .overlay {
                if presentation.showsRecordingDot {
                    RoundedRectangle(cornerRadius: DesignTokens.Radius.card)
                        .strokeBorder(DesignTokens.recordingFill, lineWidth: DesignTokens.Size.recordingRing)
                }
            }
            .overlay {
                if let countdownText = presentation.countdownText {
                    countdownOverlay(countdownText)
                }
            }
            .frame(
                maxWidth: .infinity,
                minHeight: dynamicTypeSize.isAccessibilitySize
                    ? DesignTokens.Size.cameraMinHeightLargeText
                    : DesignTokens.Size.cameraMinHeight,
                maxHeight: .infinity
            )
    }

    /// The camera feed, or, in demo mode only (the simulator has no camera), a drawn stand-in.
    @ViewBuilder
    private var preview: some View {
        #if DEBUG
        if model.isDemo {
            Color.black.overlay { Image("DemoPortrait").resizable().scaledToFill() }
        } else {
            CameraPreview(source: session.capture.previewSource)
        }
        #else
        CameraPreview(source: session.capture.previewSource)
        #endif
    }

    // MARK: - Question

    /// At its natural height when it fits; in a ScrollView when it doesn't (largest accessibility
    /// sizes), so it can never push Record or Next off screen.
    private var questionArea: some View {
        ViewThatFits(in: .vertical) {
            questionPanel
            ScrollView {
                questionPanel
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .layoutPriority(1)
    }

    /// One mark per question: told, now, still to come. The counter below says it in words.
    private var steps: some View {
        HStack(spacing: DesignTokens.Spacing.xs) {
            ForEach(store.state.deck.questions.indices, id: \.self) { index in
                Capsule()
                    .fill(index <= store.state.questionIndex ? Color.accentColor : DesignTokens.line)
                    .opacity(index < store.state.questionIndex ? 0.5 : 1)
                    .frame(height: DesignTokens.Size.stepHeight)
            }
        }
        .accessibilityHidden(true)
    }

    /// The line to read aloud belongs ON the recording, so it stays up for all of the first
    /// question: a first take can fail or be cut short before anyone has read it.
    private var readsAloud: Bool { store.state.questionIndex == 0 }

    private var readAloudCard: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.xs) {
            Text(UICopy.readAloudLead)
                .font(.callout)
            Text(UICopy.readAloudCallout)
                .font(.title2)
                .serif()
        }
        .fixedSize(horizontal: false, vertical: true)
        .foregroundStyle(DesignTokens.ink)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DesignTokens.Spacing.m)
        .background(paper.wash, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.card))
    }

    private var questionPanel: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.s) {
            if dynamicTypeSize.isAccessibilitySize {
                bannerRow
                if readsAloud { readAloudCard }   // first, so it shows without scrolling
            }
            steps
            Text(UICopy.questionCounter(store.state.questionIndex, store.state.deck.questions.count))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(DesignTokens.sub)
            if readsAloud, !dynamicTypeSize.isAccessibilitySize { readAloudCard }
            Text(store.currentQuestion.text)
                .font(readsAloud ? .title : .largeTitle)
                .serif()
                // Wrap to full height so ViewThatFits falls back to its scroll branch instead
                // of truncating the question (accessibility audit: "text clipped").
                .fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(DesignTokens.ink)
                // A short fade when the question changes; none under Reduce Motion.
                .contentTransition(.opacity)
                .animation(reduceMotion ? nil : DesignTokens.Motion.fade, value: store.currentQuestion.text)
            if !readsAloud, let next = store.nextQuestionPreview {
                Text(next.text)
                    .font(.callout)
                    .serif()
                    .foregroundStyle(DesignTokens.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("questionPanel")
    }

    // MARK: - Recording indicator

    /// Top right, red, only while the camera is actually writing: the filmer and the subject
    /// can both tell at a glance whether it is on.
    @ViewBuilder
    private var recordingIndicator: some View {
        if presentation.showsRecordingDot, let timerText = presentation.timerText {
            // Near the cap the pill turns amber AND says so in words (not color alone).
            let word = nearsCap ? UICopy.nearCapIndicator : UICopy.recordingIndicator
            let ink = nearsCap ? DesignTokens.capWarningInk : Color.white
            HStack(spacing: 6) {
                Circle()
                    .fill(ink)
                    .frame(width: 8, height: 8)
                Text(word)
                    .fontWeight(.semibold)
                Text(timerText)
                    .monospacedDigit()
            }
            .lineLimit(1)
            // The toolbar item proposes less than the pill needs and the word truncated to
            // "Recordi..." (comeup-04 review shot, 2026-11-09): take the ideal width instead.
            .fixedSize()
            .font(.subheadline)
            .foregroundStyle(ink)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(nearsCap ? DesignTokens.capWarningFill : DesignTokens.recordingFill, in: Capsule())
            // The nav bar has a fixed height; past AX1 the pill would clip.
            // shortcut: pill capped at AX1 while it lives in the nav bar; lifting it means moving it into content (ai/IDEAS.md C21)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(word), \(timerText)")
            .accessibilityIdentifier("recordingIndicator")
        }
    }

    // MARK: - Banner

    @ViewBuilder
    private var bannerRow: some View {
        // The read-aloud line is part of the question panel, large.
        if presentation.banner != .readAloud, let text = bannerString(presentation.banner) {
            bannerText(text)
            if case .paused = presentation.banner, let detail = store.captureDiagnostic {
                Text(UICopy.captureDetails(detail))
                    .font(.caption)
                    .foregroundStyle(DesignTokens.sub)
                    .multilineTextAlignment(.center)
                    .accessibilityIdentifier("captureDiagnostic")
            }
        }
    }

    private func bannerText(_ text: String) -> some View {
        Text(text)
            .font(.callout)
            // Wrap, never truncate: the read-aloud banner quotes the consent line, and at AX5
            // it was cut to "First, have them…" (review screenshot ax5-03-recorder). Not capped
            // (HOUSE-STYLE 18); the question card yields by scrolling.
            .fixedSize(horizontal: false, vertical: true)
            .multilineTextAlignment(.center)
            .foregroundStyle(DesignTokens.ink)
            .frame(maxWidth: .infinity)
            .padding(DesignTokens.Spacing.m)
            .background(paper.wash, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.card))
    }

    // MARK: - Controls

    @ViewBuilder
    private var controlsRow: some View {
        if dynamicTypeSize.isAccessibilitySize {
            // Side by side, no spacer column: stacking cost the question card most of its
            // height at AX5 (review screenshot ax5-03-recorder). Labels are not capped
            // (HOUSE-STYLE 18): they wrap, and the question card scrolls to make room.
            HStack(spacing: DesignTokens.Spacing.l) {
                primaryButton
                advanceButton
            }
        } else {
            HStack(spacing: DesignTokens.Spacing.l) {
                Color.clear
                    .frame(maxWidth: .infinity, maxHeight: DesignTokens.Size.hairline)   // never takes height from the camera
                primaryButton
                    .frame(maxWidth: .infinity)
                advanceButton
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private var primaryButton: some View {
        let p = presentation.primary
        return RecordButton(primary: p, label: primaryLabel(p)) {
            switch p {
            case .record, .resume:
                startCountdown()
            case .cancelCountdown:
                cancelCountdown()
            case .pause:
                store.send(.tapPause)
            case .saving, .unavailable:
                break   // disabled
            }
        }
    }

    private func primaryLabel(_ p: RecorderPresentation.Primary) -> String {
        switch p {
        case .record: UICopy.record
        case .pause: UICopy.pause
        case .resume: UICopy.resume
        case .saving: UICopy.saving
        case .cancelCountdown: UICopy.cancel
        case .unavailable: UICopy.record   // disabled; behind the blocking overlay
        }
    }

    private var advanceButton: some View {
        let a = presentation.advance
        // Moving on after an answer is the filled button; skipping one is the quiet one.
        let isForward = a == .next || a == .finish
        return Button {
            switch a {
            case .skip:
                store.send(.tapSkip)
            case .next:
                store.send(.tapNextQuestion)
            case .finish:
                cancelCountdown()
                Task { await model.endSession() }
            case .disabled:
                break
            }
        } label: {
            Text(advanceLabel(a))
                .font(.body.weight(.semibold))
                .foregroundStyle(isForward ? DesignTokens.onAccent : Color.accentColor)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, DesignTokens.Spacing.m)
                .padding(.vertical, DesignTokens.Spacing.s)
                .frame(minHeight: DesignTokens.recorderTarget)
                .background(isForward ? Color.accentColor : paper.card, in: Capsule())
                .overlay {
                    if !isForward {
                        Capsule().strokeBorder(DesignTokens.line, lineWidth: DesignTokens.Size.hairline)
                    }
                }
        }
        .buttonStyle(PressScaleStyle())
        .disabled(a == .disabled)
        .accessibilityLabel(advanceLabel(a))
    }

    private func advanceLabel(_ a: RecorderPresentation.Advance) -> String {
        switch a {
        case .skip: UICopy.skip
        case .next: UICopy.next
        case .finish: UICopy.finish
        case .disabled: UICopy.next   // disabled; label is irrelevant to display
        }
    }

    // MARK: - Countdown

    /// 3-2-1 before record/resume. The store event is chosen from the phase re-READ at
    /// the end of the countdown, never the phase from when it started.
    private func startCountdown() {
        // A second activation before the view re-renders must not orphan a running task
        // that cancelCountdown() could no longer reach.
        guard countdownTask == nil else { return }
        countdown = 3
        countdownTask = Task {
            do {
                while let value = countdown, value > 1 {
                    try await Task.sleep(for: .seconds(1))
                    countdown = value - 1
                }
                try await Task.sleep(for: .seconds(1))
            } catch {
                return   // cancelled: send nothing
            }
            countdown = nil
            countdownTask = nil
            switch store.state.phase {
            case .idle:
                store.send(.tapRecord)
            case .paused:
                store.send(.tapResume)
            case .recording, .finishing:
                break
            }
        }
    }

    private func cancelCountdown() {
        countdownTask?.cancel()
        countdownTask = nil
        countdown = nil
    }

    @ViewBuilder
    private func countdownOverlay(_ text: String) -> some View {
        Text(text)
            .font(.largeTitle.bold().monospacedDigit())
            .foregroundStyle(.white)
            // 3-2-1 rolls like the rest of the recorder moves, instead of snapping.
            .contentTransition(.numericText(countsDown: true))
            .animation(reduceMotion ? nil : DesignTokens.Motion.morph, value: text)
            .padding(DesignTokens.Spacing.xxl)
            .background(DesignTokens.overCameraFill, in: Circle())
            .accessibilityIdentifier("countdown")
    }

    // MARK: - Blocking overlay

    /// Opaque, covers preview and controls; the "Done" toolbar button is in the
    /// navigation bar above this and stays usable when `canLeave`.
    @ViewBuilder
    private var blockingOverlay: some View {
        paper.page
            .ignoresSafeArea()
            .overlay {
                // Centered when it fits; scrolls at the largest text sizes so the whole
                // explanation and Open Settings stay reachable.
                ViewThatFits(in: .vertical) {
                    blockingContent
                    ScrollView {
                        blockingContent
                    }
                    .scrollBounceBehavior(.basedOnSize)
                }
            }
    }

    @ViewBuilder
    private var blockingContent: some View {
        switch presentation.blocking {
        case .none:
            EmptyView()
        case .preparing:
            VStack(spacing: DesignTokens.Spacing.l) {
                ProgressView()
                Text(UICopy.preparing)
                    .font(.body)
                    .foregroundStyle(DesignTokens.ink)
            }
            .padding()
        case .notAuthorized:
            VStack(spacing: DesignTokens.Spacing.l) {
                Text(UICopy.notAuthorizedTitle)
                    .font(.title)
                    .serif()
                    .foregroundStyle(DesignTokens.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(UICopy.notAuthorizedBody)
                    .font(.body)
                    .foregroundStyle(DesignTokens.ink)
                Button {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    Text(UICopy.openSettings)
                        .frame(maxWidth: .infinity)
                }
                .primaryAction()
                .accessibilityIdentifier("openSettings")
            }
            .multilineTextAlignment(.center)
            .padding()
        case .unavailable:
            VStack(spacing: DesignTokens.Spacing.l) {
                Text(UICopy.unavailableTitle)
                    .font(.title)
                    .serif()
                    .foregroundStyle(DesignTokens.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(UICopy.unavailableBody)
                    .font(.body)
                    .foregroundStyle(DesignTokens.ink)
                Button {
                    Task { await store.retryCapture() }
                } label: {
                    Text(UICopy.tryAgain)
                        .frame(maxWidth: .infinity)
                }
                .primaryAction()
                .disabled(store.isRetryingCapture)
                .accessibilityIdentifier("retryCapture")
            }
            .multilineTextAlignment(.center)
            .padding()
        }
    }
}
