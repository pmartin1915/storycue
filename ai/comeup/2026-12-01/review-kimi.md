# Tellfolk (storycue) comeup review - second pass (Kimi seat)

## Score table

| # | Dimension | Score 0-4 | One-line basis |
|---|---|---|---|
| 1 | Motion and fluidity | 4 | All motion from tokens, <=0.3 s springs, Reduce Motion gates every animation, haptics have visible twins |
| 2 | State clarity | 3 | Strong state coverage, but a cancelled share sheet still reports success (C5) and camera-unavailable has no retry (C23) |
| 3 | Input and recording robustness | 3 | Interruption handling is excellent; disk-full mid-take, camera retry and the unverified audio-session restore (C22-C24) remain |
| 4 | Accessibility | 2 | Five open audit flags and the C21 Dynamic Type caps violate HOUSE-STYLE rule 18 |
| 5 | Visual system | 3 | DesignTokens is the real thing; C25 literals (Color.red, .orange, 16/24/32, 36x5) still live outside it |
| 6 | Performance | 3 | No main-thread hazards visible; C26 builds an ExportModel per render |
| 7 | Copy | 3 | UICopy is a model single-source file; the share-cancel summary and the "Preparing..." behind the share sheet say the wrong thing |
| 8 | Layout resilience | 3 | ViewThatFits + scroll fallbacks are the right pattern; the audit still flags a question-title clip at default size |
| 9 | Android parity | N/A | iOS-only app |

## Findings

FINDING 1
- dimension: 2
- severity: blocker
- target: storycue/StoryCue/Views/ShareSheet.swift:31  quote: "controller.completionWithItemsHandler = { _, _, _, _ in"
- veteran counterpart: wilderness/src/components/emergency/PanicOverlay.tsx:35  quote: "if (newCount >= TOTAL_CYCLES) {"
- evidence: The handler discards `completed`, and ExportModel.swift:98 runs `phase = .finished(summary(for: result, destination: .files))` unconditionally, so cancelling the share sheet produces "Exported 3 videos." when nothing left the phone (deferred C5). Apple, https://developer.apple.com/design/human-interface-guidelines/feedback : "Show people when a command can't be carried out and help them understand why." The veteran only sets its completed state after the work actually finished.
- fix: Capture the `completed` Bool in the completion handler and pass it through onComplete into shareDismissed(completed:). When completed is false, show a neutral outcome such as "Share closed. Nothing was exported." instead of the success summary; keep the temp-directory discard either way.

FINDING 2
- dimension: 4
- severity: should
- target: storycue/StoryCue/Views/RecorderView.swift:294  quote: ".dynamicTypeSize(...DynamicTypeSize.accessibility1)"
- veteran counterpart: BoardBound/boardbound/app/quiz/question.tsx:231  quote: "<ScrollView className=\"flex-1 bg-white dark:bg-gray-900\" contentContainerClassName=\"p-5 pb-12\">"
- evidence: The recording pill caps at AX1 (line 294), the banner at AX2 (line 317) and the controls at AX2 (line 336), matching the open audit flag "recorder Dynamic Type 'partially unsupported'" (deferred C21). HOUSE-STYLE rule 18: "never cap text size to protect a layout (wrap or scroll so the unit stays visible at AX5)". Apple, https://developer.apple.com/design/human-interface-guidelines/accessibility : "Make sure people can adjust the size of your text or icons... enlarge text by at least 200 percent." The veteran wraps the whole screen in a ScrollView instead of capping.
- fix: Remove the three caps. Let the pill drop the timer text (keeping the word "Recording" plus the dot) past AX1, let the banner and control labels wrap, and rely on the existing questionPanel ScrollView branch to absorb the height. Re-run performAccessibilityAudit at AX5 to confirm the flag clears.

FINDING 3
- dimension: 4
- severity: should
- target: storycue/StoryCue/Views/RecorderView.swift:243  quote: ".foregroundStyle(.white.opacity(0.85))"
- veteran counterpart: burn-wizard/app/src/styles/design-system.css:21  quote: "against all four light surfaces: card 5.265, background 5.070, secondary 4.776,"
- evidence: The open audit flag "recorder white-on-70%-black overlay text flagged 'contrast failed'" stands against the question panel's secondary lines, which use 0.85-opacity white over a 70%-black card that itself composites over a live feed. The burn-wizard comments show the bar: every surface pairing measured and recorded. Apple, https://developer.apple.com/design/human-interface-guidelines/accessibility : "Strive to meet color contrast minimum standards."
- fix: Raise the counter and next-question preview to full .white (the panel comment already admits 0.85 was a compromise), and if the flag persists, raise overCameraFill from 0.7 toward 0.8. Record the measured ratio in the DesignTokens comment the way burn-wizard's F-01 note does, and re-run the audit.

FINDING 4
- dimension: 3
- severity: should
- target: storycue/StoryCue/Views/RecorderView.swift:523  quote: "case .unavailable:"
- veteran counterpart: BoardBound/boardbound/app/quiz/question.tsx:185  quote: "<Text className=\"font-bold text-white\">Back to Study</Text>"
- evidence: The notAuthorized overlay has an Open Settings button (lines 510-519) but the unavailable overlay (lines 523-535) is text only, so a transient camera failure is a dead end; and AVCaptureService.swift:110 "if configured { return }" means a naive re-entry early-returns (deferred C23). HOUSE-STYLE rule 12: "Designed empty, error and missing-data states, each with one action." The veteran's dead-end state always carries one action.
- fix: Add a "Try again" primaryAction to the unavailable overlay that sends a retry event to the store. Route the retry through AVCaptureService.recreateSession() (which already resets `configured = false` at line 238) rather than configureSession(), so the early-return guard cannot swallow the retry.

FINDING 5
- dimension: 3
- severity: should
- target: storycue/StoryCue/UICopy.swift:71  quote: "return \"Recording stopped unexpectedly. What was recorded is kept.\""
- veteran counterpart: BoardBound/boardbound/app/quiz/question.tsx:224  quote: "? \"text-amber-500\""
- evidence: A full disk mid-answer lands in the generic runtimeError bucket above, with no low-storage warning anywhere inside the recorder: StorageBanner appears only on the deck picker (DeckPickerView.swift:8-12) and consent (ConsentView.swift:37-41) (deferred C22). The veteran warns before the limit with an escalating timer color. Apple, https://developer.apple.com/design/human-interface-guidelines/feedback : "Use alerts to deliver critical -- and ideally actionable -- information."
- fix: Surface the low-storage state inside the recorder (reuse the banner slot with UICopy.lowSpaceBanner when library.storage.isLow), and map a disk-write failure to its own paused reason and copy, e.g. "Your iPhone is full. This answer was stopped; what was recorded is kept."

FINDING 6
- dimension: 3
- severity: should
- target: storycue/StoryCue/Views/AnswerPlayerView.swift:115  quote: "// AVCaptureService.swift:160 -- unverified, so it is on the S2c device-check list)."
- veteran counterpart: wilderness/src/components/breathing/BreathingExercise.tsx:92  quote: "window.speechSynthesis.cancel();"
- evidence: Playback sets the audio session to .playback (line 118) and release() deactivates it (line 175), but nothing restores a record-ready configuration; the code itself flags the reliance on automatic capture re-configuration as unverified (deferred C24). The veteran explicitly tears down the audio resource it borrowed on exit. A recording that starts silent after in-app playback is exactly the failure this invites.
- fix: Run the S2c device check (play an answer, then record, confirm audio). If the capture session does not reclaim the session, set the record category explicitly in configureSession() before startRunning(), or in startSegment when hasAudio is true, and remove the "unverified" comment once measured.

FINDING 7
- dimension: 8
- severity: should
- target: storycue/StoryCue/Views/RecorderView.swift:245  quote: ".font(.largeTitle.bold())"
- veteran counterpart: burn-wizard/app/src/styles/design-system.css:387  quote: "@apply text-2xl sm:text-3xl font-bold tracking-tight;"
- evidence: The open audit flag "recorder question title 'text clipped' at default size" stands against a largeTitle.bold() question rendered in the ViewThatFits non-scroll branch (lines 168-182). The veteran's title style steps down on small screens instead of clipping.
- fix: On compact heights (small phones, or when ViewThatFits is near the boundary), step the question style down from largeTitle to title, or bias the ViewThatFits choice toward the ScrollView branch. Verify on the smallest supported iPhone at default size that the audit flag clears.

FINDING 8
- dimension: 5
- severity: polish
- target: storycue/StoryCue/Views/RecordButton.swift:27  quote: ".fill(Color.red)"
- veteran counterpart: burn-wizard/app/src/styles/design-system.css:70  quote: "--radius: 0.75rem; /* Consistent border radius */"
- evidence: HOUSE-STYLE rule 5's check is "Grep for padding and radius literals outside the tokens file", and the grep still finds Color.red (RecordButton.swift:27), .orange (StorageBanner.swift:10), spacing 16/24/32 (RecorderView.swift:38, 44, 461) and the 36x5 handle (RecorderView.swift:227) - deferred C25. The veteran keeps every value in one tokens file.
- fix: Add tokens (recordDot, warningIcon, the recorder spacing values, handle width/height) to DesignTokens and reference them at these call sites. StyleLintTests can then grep-enforce the rule the way it already does for haptics.

FINDING 9
- dimension: 6
- severity: polish
- target: storycue/StoryCue/Views/SessionDetailView.swift:144  quote: "ExportModel(sessionID: sessionID, library: library, exporter: model.exporter).canExport"
- veteran counterpart: BoardBound/boardbound/app/quiz/question.tsx:72  quote: "const todayTotal = useMemo(() => getTodayAnsweredCount(), [isAnswered]);"
- evidence: canExportNow is evaluated by .disabled(!canExportNow) (line 87) on every render and constructs a fresh ExportModel each time (deferred C26). The veteran memoizes derived values behind the dependency that actually changes them.
- fix: Compute the flag once per record change (e.g. a @State refreshed in .onChange(of: library.record(id: sessionID)?.manifest.count) and on appear), or make canExport a pure static check on (record, library) that needs no model instance.

FINDING 10
- dimension: 4
- severity: polish
- target: storycue/StoryCue/Views/DeckPickerView.swift:45  quote: ".disabled(!model.library.isLoaded)"
- veteran counterpart: BoardBound/boardbound/app/quiz/question.tsx:192  quote: "return <QuestionSkeleton />;"
- evidence: The open audit flag "Recordings toolbar button flagged while disabled" comes from shipping a disabled control during load. The veteran replaces not-ready content with a loading representation instead of showing a disabled control.
- fix: While !model.library.isLoaded, show only the ProgressView in the toolbar item (no disabled button); insert the enabled Recordings link once loaded. The consent screen already models the enabled-with-spinner pattern (ConsentView.swift:55-65).

FINDING 11
- dimension: 7
- severity: polish
- target: storycue/StoryCue/Views/ExportView.swift:81  quote: "Text(UICopy.exporting(0, 0))"
- veteran counterpart: BoardBound/boardbound/app/quiz/question.tsx:177  quote: "\"Questions may not have loaded yet. Try restarting the app.\""
- evidence: Behind the up share sheet the export screen reads "Preparing..." (exporting(0,0) maps total==0 to "Preparing...", UICopy.swift:140), which describes a phase that already finished. The veteran's status copy names what is actually happening right now.
- fix: Give the .sharing phase its own string, e.g. "Choose where to save your videos." in UICopy, and use it at ExportView.swift:81.

## What the target already does well

The haptics catalog (Haptics.swift) with a visible twin per event, Reduce Motion gating on every animation, and RecorderPresentation as a pure unit-tested function are at or above the veteran bar. UICopy as the single string source, the per-state copy (pausedBanner reasons, playbackAudioBusy), and the ViewThatFits-plus-scroll pattern for accessibility sizes are genuinely veteran-grade.

## Veteran features worth borrowing

VETERAN FEATURE 1
- what: A confirm dialog with a progress summary and verb buttons before ending a session
- veteran: BoardBound/boardbound/app/quiz/question.tsx:201  quote: "\"End Session?\","
- where it would go in the target: RecorderView.swift Done button (line 69) and the Finish advance action
- why it fits this app: Ending a multi-answer conversation is one tap today; rule 13 asks for a verb-labeled confirm on significant actions, and the veteran's "You've answered N questions" summary maps directly to "You've recorded N answers".

VETERAN FEATURE 2
- what: One-tap "Start Over" restart offered inside the completion moment
- veteran: wilderness/src/components/breathing/BreathingExercise.tsx:140  quote: "<Icon icon={RotateCcw} size=\"md\" /> Start Over"
- where it would go in the target: SessionDetailView completion header (showsCompletion, SessionDetailView.swift:51-62)
- why it fits this app: Rule 16's one completion moment plus rule 14's fast path - after "You recorded 5 answers", one tap back into a new session (or the same deck) beats navigating back to the deck picker.

VETERAN FEATURE 3
- what: Oversized (56 pt) touch targets on a screen used under pressure
- veteran: wilderness/src/components/emergency/PanicOverlay.tsx:78  quote: "className=\"w-14 h-14 rounded-full bg-brand-surface border-2 border-brand-text-secondary/20 text-brand-text-primary flex items-center justify-center\""
- where it would go in the target: RecorderView Done toolbar button and the advance capsule (RecorderView.swift:69-76, 376-404)
- why it fits this app: Rule 4 sets 48 pt as the floor on time-pressured screens; the filmer is watching the subject, not the screen, so Done/Next deserve the panic-overlay treatment.

VETERAN FEATURE 4
- what: Measured contrast ratios recorded in a comment on every color token
- veteran: burn-wizard/app/src/styles/design-system.css:21  quote: "against all four light surfaces: card 5.265, background 5.070, secondary 4.776,"
- where it would go in the target: DesignTokens.swift (overCameraFill, recordingFill, capWarningFill, tileFill)
- why it fits this app: Three contrast flags are open right now; the F-01/F-02 comment discipline (rejected values recorded too) turns "nearly passed" into verified numbers and blocks regressions.

VETERAN FEATURE 5
- what: A 100 ms press-scale feedback on custom controls
- veteran: burn-wizard/app/src/styles/design-system.css:417  quote: "@apply active:scale-95 transition-transform duration-100;"
- where it would go in the target: RecordButton.swift and the recorder's .plain controls (advanceButton, questionHandle)
- why it fits this app: The custom record ring and capsules use .plain with no pressed state; a brief Reduce-Motion-aware scale/opacity dip gives the immediate "it heard me" confirmation the veterans ship, for the cost of one modifier.
