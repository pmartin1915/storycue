QA REVIEW: Tellfolk (storycue) second pass, main @ 61d534b
(Sonnet seat. Agent model "sonnet", fresh context, told to read only the scratchpad copy of packet.md. Raw final report, saved unedited by Opus.)

SCORE TABLE (0-4)
| # | Dimension | Score | Note |
|---|---|---|---|
| 1 | Motion and fluidity | 3 | Short springs, Reduce Motion honored everywhere, one haptic catalog. Custom buttons have no pressed state; the question text swaps with no transition. |
| 2 | State clarity | 3 | Failure paths have text. A cancelled share reports success (F1). The camera dead-end has no retry (F3). |
| 3 | Input and recording robustness | 3 | Interruptions, recovery and permission denial are covered. Disk-full and camera retry are not (F3, F4). |
| 4 | Accessibility | 2 | Dynamic Type caps break rule 18 (F2). Five audit flags are open and the audit cannot fail CI (F5, F14). Row labels are not contextual (F7). |
| 5 | Visual system | 3 | Tokens are used well. A few literals remain (F13). |
| 6 | Performance | 2 | No hitch or crash metric (M4, M7). Per-render model builds (F8). |
| 7 | Copy | 3 | Plain and specific. Two gaps (F10, F9). |
| 8 | Layout resilience | 3 | Portrait lock, ViewThatFits and scroll fallbacks. The AX5 test is the only proof. |

No blockers found. Findings run most important first. I cannot show F5's contrast failure from the packet. For the contrast flag and the clipped title (F12), I cannot prove the cause from code alone.

FINDING 1
- dimension: 2
- severity: should
- target: storycue/StoryCue/Views/ShareSheet.swift:31  quote: "controller.completionWithItemsHandler = { _, _, _, _ in"
- veteran counterpart: BoardBound/boardbound/app/quiz/question.tsx:134  quote: "Haptics.notificationAsync("
- evidence: This is C5. The handler drops `completed`. ExportModel.swift:98 `phase = .finished(summary(for: result, destination: .files))` then runs for any dismissal, so a cancel shows UICopy.swift:147 "Exported 1 video." and fires `case .finished: Haptics.success` (ExportView.swift:36). Apple feedback HIG (https://developer.apple.com/design/human-interface-guidelines/feedback): "Show people when a command can't be carried out and help them understand why." The veteran keys its feedback to the real outcome (isCorrect).
- fix: Pass `completed` through `onComplete(Bool)`. Make `shareDismissed(completed:)` set `.finished` only when true. When false, return to `.choosing` and call `library.endExport`, with no success haptic. Discard the temp files either way.

FINDING 2
- dimension: 4
- severity: should
- target: storycue/StoryCue/Views/RecorderView.swift:294  quote: ".dynamicTypeSize(...DynamicTypeSize.accessibility1)"  (same cap at :317 "accessibility2" and :336 "accessibility2")
- veteran counterpart: HOUSE-STYLE clinical text (no veteran file in packet)  quote: "never cap text size to protect a layout (wrap or scroll so the unit stays visible at AX5)"
- evidence: This is C21. It contradicts rule 18 and the Expo column "do not cap with `maxFontSizeMultiplier`". Apple accessibility HIG (https://developer.apple.com/design/human-interface-guidelines/accessibility): "Ideally, give people the option to enlarge text by at least 200 percent". The audit's "partially unsupported" flag is the same defect.
- fix: Pill: at accessibility sizes, move it out of the nav bar into a content row under the bar, where it can wrap or scale. Banner: remove the cap and put `bannerRow` inside the existing ScrollView branch of `questionArea`, so it scrolls with the card. Controls: remove the cap at :336 and let the footnote labels wrap. The 72 pt ring stays fixed. Keep `testComeupAX5ControlsReachable` as the guard.

FINDING 3
- dimension: 3
- severity: should
- target: storycue/StoryCue/Views/RecorderView.swift:529  quote: "Text(UICopy.unavailableBody)"
- veteran counterpart: BoardBound/boardbound/app/quiz/question.tsx:185  quote: "<Text className=\"font-bold text-white\">Back to Study</Text>"
- evidence: This is C23. UICopy.swift:56 says "Close other camera apps and try again." but the `.unavailable` case (RecorderView.swift:523-534) has no button. A plain retry would also fail. AVCaptureService.swift:128 adds the video input and :152 `guard session.canAddOutput(output) else {` throws, leaving that input attached. A second `configureSession` then fails `canAddInput`, so the dead end becomes permanent. `recreateSession()` (:217) already guts inputs and outputs. Separately, RecorderPresentation.swift:111 `canLeave = false   // a configure is in flight; endSession refuses too` plus the hidden back button (RecorderView.swift:66) traps the user if `prepareCapture` never returns. SessionStore is not in the packet, so I cannot tell whether it is bounded.
- fix: Add a "Try again" primary button (UICopy.tryAgain exists) to `.unavailable`. It should call `recreateSession()` then `prepareCapture()`, and disable itself while preparing. Also remove the half-added inputs on the failure paths. Check that `.preparing` always resolves.

FINDING 4
- dimension: 3
- severity: should
- target: storycue/StoryCue/UICopy.swift:71  quote: "return \"Recording stopped unexpectedly. What was recorded is kept.\""
- veteran counterpart: BoardBound/boardbound/app/quiz/question.tsx:225  quote: "elapsedSeconds >= 90"
- evidence: This is C22. `Banner` (RecorderPresentation.swift:34) is "case none, readAloud, noAudio, paused(SegmentEndReason)", with no storage case. StorageBanner appears only in DeckPickerView.swift:10. A full disk mid-answer lands in the generic runtime-error text. Apple feedback HIG: "Show people when a command can't be carried out and help them understand why." The veteran escalates a state by threshold.
- fix: Add `Banner.lowSpace`, fed by `library.storage.isLow`, using the existing `UICopy.lowSpaceBanner`. When a segment ends by runtime error and free space is under the threshold, use specific copy: "Your iPhone is full. What was recorded is kept. Free some space, then Resume."

FINDING 5
- dimension: 4
- severity: should
- target: storycue/StoryCueUITests/ComeupHarnessTests.swift:98  quote: "try app.performAccessibilityAudit { issue in"
- veteran counterpart: burn-wizard/app/src/styles/design-system.css:19  quote: "WCAG 2.1 AA: 38% measured 2.860:1 on white"
- evidence: The handler returns `false`, so issues fail the test. Per M6/M8 the workflow step is continue-on-error, so five known flags and any new regression show green. The veteran records measured ratios next to each token and enforces them. Apple accessibility HIG: "Strive to meet color contrast minimum standards."
- fix: Close or document the five flags. Where a flag is an accepted false positive, return `true` for that exact `issue.auditType` plus element label. Then remove continue-on-error from the audit and review steps so a new regression turns CI red.

FINDING 6
- dimension: 2
- severity: should
- target: storycue/StoryCue/Views/DeckPickerView.swift:45  quote: ".disabled(!model.library.isLoaded)"
- veteran counterpart: BoardBound/boardbound/app/quiz/question.tsx:192  quote: "return <QuestionSkeleton />;"
- evidence: LibraryView.swift:18 already handles `if !library.isLoaded {` with placeholder rows, so the disable is redundant. The disabled toolbar item is the open "Recordings toolbar button flagged while disabled" audit flag. The ProgressView appearing at :39-41 also changes the label width when the library loads.
- fix: Drop `.disabled`, and drop the toolbar ProgressView. Let the button push straight to LibraryView, which shows its own loading state. Update the UI tests that wait for `isEnabled` on `libraryButton`.

FINDING 7
- dimension: 4
- severity: should
- target: storycue/StoryCue/Views/SessionDetailView.swift:187  quote: ".accessibilityLabel(UICopy.playAnswer)"  (also LibraryView.swift:130 "Button(UICopy.keep) {" and :138 "Button(UICopy.deleteClip, role: .destructive) {")
- veteran counterpart: wilderness/src/components/breathing/BreathingExercise.tsx:171  quote: "aria-label=\"Restart breathing exercise\""
- evidence: Every row announces an identical "Play answer", "Keep" or "Delete answer", so a VoiceOver user cannot tell which answer a control acts on. Rule 17 asks for VoiceOver complete. Apple accessibility HIG: "Describe your app's interface and content for VoiceOver."
- fix: Label with the question, e.g. "Play answer, Question 3 of 8", using `UICopy.questionCounter`. Likewise "Keep, Question N". Or group each row with `.accessibilityElement(children: .contain)` and a combined label.

FINDING 8
- dimension: 7
- severity: should
- target: storycue/StoryCue/UICopy.swift:24  quote: "Everyone on camera needs to agree to be recorded. When you start, have the person you're interviewing read this line aloud:"
- veteran counterpart: no priming copy in the veteran excerpts (HOUSE-STYLE rule 15)  quote: "one sentence and a \"Not now\" before the system dialog"
- evidence: ConsentView.swift:3 claims "The consent card AND the permission-priming screen", but no consent text says the app will ask for the camera and microphone. The system prompt follows the "We're ready" tap with no preparation. Leaving via the back button is the only "not now".
- fix: Add one sentence under `privacyNote` (ConsentView.swift:33), e.g. "Next, your iPhone will ask to use the camera and microphone." Put it in a new UICopy string, not in `consentBody`, which the interviewee reads aloud.

FINDING 9
- dimension: 6
- severity: should
- target: storycue/StoryCue/Views/SessionDetailView.swift:144  quote: "ExportModel(sessionID: sessionID, library: library, exporter: model.exporter).canExport"
- veteran counterpart: BoardBound/boardbound/app/quiz/question.tsx:72  quote: "const todayTotal = useMemo(() => getTodayAnsweredCount(), [isAnswered]);"
- evidence: This is C26. `canExportNow` builds a throwaway observable model on each body evaluation. The same body calls `playbackSources(...)` per row at :153 and again for the cover at :137. The Export button (:80-86) also makes a new `ExportModel` on every tap with no guard.
- fix: Move the check to a plain `library.canExport(sessionID)` that ExportModel.canExport also calls. Compute playback sources once per record version. Make the button `guard exportModel == nil`.

FINDING 10
- dimension: 7
- severity: polish
- target: storycue/StoryCue/Views/ExportView.swift:81  quote: "Text(UICopy.exporting(0, 0))"
- veteran counterpart: BoardBound/boardbound/app/quiz/question.tsx:173  quote: "{isSrsMode ? \"All caught up\" : \"No questions available\"}"
- evidence: `exporting(0, 0)` returns "Preparing..." (UICopy.swift:140). Behind the share sheet the export is finished, so the copy is wrong, and VoiceOver can read it after the sheet appears.
- fix: Add a state-specific string such as "Ready to save or share." for the `.sharing` case.

FINDING 11
- dimension: 2
- severity: polish
- target: storycue/StoryCue/Views/RecorderView.swift:73  quote: ".disabled(!presentation.canLeave)"
- veteran counterpart: BoardBound/boardbound/app/quiz/question.tsx:195  quote: "const handleEndSession = () => {"
- evidence: While recording, Done is disabled with no reason given, which is a dead tap. Apple feedback HIG: "Show people when a command can't be carried out and help them understand why." The veteran's End control always responds.
- fix: Add an `.accessibilityHint` while disabled, with a new UICopy string "Stop recording first." The pill already shows the state sighted users need.

FINDING 12
- dimension: 4
- severity: polish
- target: storycue/StoryCue/Views/RecorderView.swift:244  quote: "Text(store.currentQuestion.text)"
- veteran counterpart: wilderness/src/components/breathing/BreathingExercise.tsx:159  quote: "className=\"text-brand-text-primary text-center text-3xl font-semibold\""
- evidence: This is the open flag "recorder question title text clipped at default size". `.font(.largeTitle.bold())` has no `fixedSize`, and the card sits in `ViewThatFits` with `frame(maxHeight: .infinity)`. I cannot prove from code why it clips.
- fix: Add `.fixedSize(horizontal: false, vertical: true)` to the title Text so it never truncates. Overflow then goes to the ScrollView branch. Re-run the audit and the AX5 test.

FINDING 13
- dimension: 5
- severity: polish
- target: storycue/StoryCue/Views/RecordButton.swift:27  quote: ".fill(Color.red)"  (also StorageBanner.swift:10 ".foregroundStyle(.orange)"; ExportView.swift:96 "Color.orange"; RecorderView.swift:38 "VStack(spacing: 16)", :44 ".padding(.bottom, 24)", :227 ".frame(width: 36, height: 5)")
- veteran counterpart: burn-wizard/app/src/styles/design-system.css:49  quote: "--warning: 43 89% 58%; /* Amber for caution */"
- evidence: This is C25. Rule 5 asks for no literals outside tokens. Two different reds are in play: `Color.red` on the dot and `recordingFill` (0.78, 0.10, 0.10) on the pill.
- fix: Add tokens `recordDot` (reuse `recordingFill`), `warning` and `handle` (36x5), plus `Spacing.l` and `.xl` in the recorder. Update the StyleLint test to ban `Color.red` and `.orange`.

FINDING 14
- dimension: 4
- severity: polish
- target: storycue/StoryCue/Views/DeckPickerView.swift:21  quote: ".foregroundStyle(.secondary)"
- veteran counterpart: burn-wizard/app/src/styles/design-system.css:39  quote: "--muted-foreground: 192 30% 35%; /* Darker for WCAG AA contrast (4.5:1+) */"
- evidence: This is the "nearly passed" deck teaser flag. The recorder text sits on `overCameraFill = Color.black.opacity(0.7)` (DesignTokens.swift:43), which the code comment claims is at least 7:1 over a white feed (about 8.5:1). The arithmetic looks sound, so the audit flag may be a measurement artifact. I cannot confirm that from the packet.
- fix: Teaser: use `.primary` at callout size, since the hierarchy comes from title2 versus callout. Recorder: after F5 makes the audit blocking, only raise the fill to 0.8 if the audit still flags it. Add a unit test that computes token contrast.

FINDING 15
- dimension: 3
- severity: polish
- target: storycue/StoryCue/Views/AnswerPlayerView.swift:174  quote: "player = nil"  (then :175 "try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)")
- veteran counterpart: none in packet
- evidence: This is C24. The comment at :112-115 says the audio-session re-configuration is unverified. Here `setActive(false)` runs right after the player is dropped, and `try?` hides a failure if I/O is still active. Whether it fails is not provable from the packet.
- fix: Call `player?.replaceCurrentItem(with: nil)` before deactivating, and log the error in a debug build. Add a device check: play an answer, then record, and confirm the take has audio. `ComeupReviewTests` cannot cover this because the simulator has no camera.

VETERAN FEATURE 1
- what: A pressed state on tappable controls (a quick scale-down), turned off under Reduce Motion.
- veteran: burn-wizard/app/src/styles/design-system.css:417  quote: "@apply active:scale-95 transition-transform duration-100;"
- where it would go in the target: A shared `ButtonStyle` in DesignTokens.swift, used by RecordButton and the advance button in RecorderView.swift.
- why it fits this app: Both use `.plain` and show no press feedback, which is the most-tapped part of a filming session.

VETERAN FEATURE 2
- what: Write the measured contrast ratio beside each color token, and fail a test if it drops.
- veteran: burn-wizard/app/src/styles/design-system.css:19  quote: "WCAG 2.1 AA: 38% measured 2.860:1 on white"
- where it would go in the target: DesignTokens.swift comments plus a new unit test next to StyleLintTests.
- why it fits this app: The over-camera and amber tokens carry unverified claims, and the audit contradicts them.

VETERAN FEATURE 3
- what: A "Record another" next step on the completion header.
- veteran: wilderness/src/components/breathing/BreathingExercise.tsx:140  quote: "<Icon icon={RotateCcw} size=\"md\" /> Start Over"
- where it would go in the target: SessionDetailView completion header (`showsCompletion`), SessionDetailView.swift:51-62, popping back to the deck picker.
- why it fits this app: The finished screen has only Export, so the next move is unclear.

VETERAN FEATURE 4
- what: A short fade when the question text changes, skipped under Reduce Motion.
- veteran: BoardBound/boardbound/app/quiz/question.tsx:339  quote: "entering={reduceMotion ? undefined : FadeInDown.delay(200).duration(300)}"
- where it would go in the target: The question Text in RecorderView.swift:244, as `.contentTransition(.opacity)` with `DesignTokens.Motion.fade`.
- why it fits this app: The selection haptic already fires on a question change but the text swaps instantly. The countdown already rolls (RecorderView.swift:459).

VETERAN FEATURE 5
- what: A low-power visual mode that drops blur and non-essential animation when the system is under strain.
- veteran: burn-wizard/app/src/styles/design-system.css:290  quote: "/* Reduce backdrop blur on slower devices (very CPU-intensive) */"
- where it would go in the target: Replace the materials in AnswerPlayerView (`.ultraThinMaterial`) and ConsentView (`.thinMaterial`) with solid fills, and skip the countdown animation, when `ProcessInfo.thermalState` is serious or critical or Low Power Mode is on.
- why it fits this app: The app already reacts to thermal pressure (`.thermalPressureCritical`, `reduceFrameRate`), and filming runs the phone hot.

STRENGTHS
- Single-flight and cancellation are careful (ExportModel phase guards, countdown task, `.task` cancellation in the player), with a designed state, text and action for most failures.
- Strong harness: AX5 reachability, audit and seeded demo tests, plus a measurable token system with one haptic catalog.
