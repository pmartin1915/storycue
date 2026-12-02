| Dimension | Score | Basis |
|---|---|---|
| 1. Motion and fluidity | 3/4 | Short tokenized animations, Reduce Motion handling, meaningful feedback; hitch measurements absent. |
| 2. State clarity | 2/4 | Good loading and export failure states; cancelled sharing reports success, camera failure lacks retry. |
| 3. Input and recording robustness | 2/4 | Interruption and recovery plumbing; disk-full classification missing, playback-to-record audio unverified. |
| 4. Accessibility | 2/4 | Labels, announcements and adaptive layouts; explicit text-size caps and open audit flags. |
| 5. Visual system | 3/4 | Strong shared foundation with remaining color and geometry literals. |
| 6. Performance | 2/4 | Lazy camera setup and in-memory playback; render-time model allocation, incomplete production measurements. |
| 7. Copy | 3/4 | Mostly plain and specific; some outcomes overclaim success or omit the actual failure cause. |
| 8. Layout resilience | 2/4 | Scrolling fallbacks and AX layouts; measured title clipping remains. Portrait lock is reported; configuration and APPLE-IPHONE-DUO-PREP are not in packet. |
| 9. Android parity | N/A | iOS-only. |

Scores reflect packet evidence, not a device review. No confirmed blocker. Veteran counterparts below demonstrate analogous behavior; none supplies a camera/audio implementation.

FINDING 1
- dimension: 2
- severity: should
- target: storycue/StoryCue/Views/ShareSheet.swift:31 quote: "controller.completionWithItemsHandler = { _, _, _, _ in"
- veteran counterpart: wilderness/src/components/breathing/BreathingExercise.tsx:67 quote: "if (nextCycle >= pattern.totalCycles) {"
- evidence: The veteran gates completion on reaching its endpoint. ShareSheet discards completion status and errors; ExportModel.swift:98 always executes "phase = .finished(summary(for: result, destination: .files))". Cancelling therefore produces an exported summary and the success feedback attached to `.finished`.
- fix: Pass completed/cancelled/failed outcomes through ShareSheet into ExportModel. Keep cleanup exactly once, but show exported success only for completed activities; cancellation should return to the export choices or show neutral cancellation copy. Test cancellation, successful sharing, activity errors and competing dismissal callbacks.

FINDING 2
- dimension: 3
- severity: should
- target: storycue/StoryCue/AVCaptureService.swift:274 quote: "continuation.yield(.segmentFinished(segmentID: segmentID, outcome: .failed(kept: kept)))"
- veteran counterpart: BoardBound/boardbound/app/quiz/question.tsx:176 quote: "{isSrsMode"
- evidence: BoardBound distinguishes the reason for an unavailable state. Here every recording error loses its cause and retains only file existence; RecorderPresentation.Banner has no low-storage case. The packet explicitly reports that disk-full reads as stopped unexpectedly. Apple: "Show people when a command can't be carried out and help them understand why." https://developer.apple.com/design/human-interface-guidelines/feedback
- fix: Preserve storage-exhaustion errors through the capture event and recording state, then show a specific recorder message explaining that space ran out and what to do next. Describe partial footage according to its actual outcome rather than promising a usable recording merely because a file exists. Refresh storage before another take.

FINDING 3
- dimension: 2
- severity: should
- target: storycue/StoryCue/Views/RecorderView.swift:529 quote: "Text(UICopy.unavailableBody)"
- veteran counterpart: wilderness/src/components/breathing/BreathingExercise.tsx:137 quote: "onClick={handleReset}"
- evidence: The veteran offers an action that resets its underlying driver. The recorder's unavailable branch contains only text, while UICopy says "Close other camera apps and try again." AVCaptureService.swift:110 also returns immediately when configured, so simply repeating configuration cannot repair every failed session.
- fix: Add Try again to the existing unavailable state and route it through a single-flight capture recovery operation. Clean partial inputs and outputs before retrying, reset configuration when necessary, and update availability from the result. Keep Done available after a failed retry.

FINDING 4
- dimension: 4
- severity: should
- target: storycue/StoryCue/Views/RecorderView.swift:294 quote: ".dynamicTypeSize(...DynamicTypeSize.accessibility1)"
- veteran counterpart: BoardBound/boardbound/app/quiz/question.tsx:231 quote: "<ScrollView className=\"flex-1 bg-white dark:bg-gray-900\" contentContainerClassName=\"p-5 pb-12\">"
- evidence: The recording indicator caps at AX1; bannerText at line 317 and controlsRow at line 336 cap at AX2. These directly violate house rule 18, and the supplied audit reports partially unsupported Dynamic Type. Apple: "Support larger text sizes." https://developer.apple.com/design/human-interface-guidelines/accessibility
- fix: Remove all three caps. At accessibility sizes, move recording status into wrapping content outside the fixed-height toolbar and let the banner and control labels grow within an adaptive, scrollable layout. Verify AX5 with the longest question, interruption banner and near-cap status together.

FINDING 5
- dimension: 8
- severity: should
- target: storycue/StoryCue/Views/RecorderView.swift:172 quote: "questionPanel(movable: true)"
- veteran counterpart: BoardBound/boardbound/app/quiz/question.tsx:231 quote: "<ScrollView className=\"flex-1 bg-white dark:bg-gray-900\" contentContainerClassName=\"p-5 pb-12\">"
- evidence: The supplied Apple audit reports the recorder question title as "text clipped" at default size. Existing AX5 assertions check control reachability and overlap, not whether the question renders fully. The packet establishes clipping, but does not establish its precise layout cause.
- fix: Reproduce the audited question and inspect the fitting candidate's proposed height and text compression. Ensure ViewThatFits chooses scrolling whenever the complete title cannot fit; use intrinsic vertical text sizing where needed. Add a focused check for complete default-size question rendering on the smallest supported iPhone.

FINDING 6
- dimension: 4
- severity: should
- target: storycue/StoryCue/DesignTokens.swift:43 quote: "static let overCameraFill = Color.black.opacity(0.7)"
- veteran counterpart: burn-wizard/app/src/styles/design-system.css:21 quote: "against all four light surfaces: card 5.265, background 5.070, secondary 4.776,"
- evidence: The supplied audit flags recorder white-on-70%-black text as "contrast failed", despite the source's contrast guarantee. The veteran documents measurements against actual surfaces. Apple: "Use standard contrast calculators to ensure your UI meets acceptable levels." https://developer.apple.com/design/human-interface-guidelines/accessibility
- fix: Identify the exact failing element and measure its rendered foreground/background pair over bright and dark camera feeds, including secondary text opacity. If it fails, adjust the shared backing or ink tokens to meet the required ratio; if the audit is misreading compositing, document reproducible measurements before narrowly suppressing that issue. Do not assume that merely increasing opacity resolves the reported flag.

FINDING 7
- dimension: 3
- severity: should
- target: storycue/StoryCue/Views/AnswerPlayerView.swift:113 quote: "// AVCaptureSession.automaticallyConfiguresApplicationAudioSession reconfigures the"
- veteran counterpart: wilderness/src/components/breathing/BreathingExercise.tsx:93 quote: "window.speechSynthesis.cancel();"
- evidence: The veteran explicitly releases its audio activity on exit. Playback sets the shared session to `.playback` and deactivates it on release; its comment expressly calls subsequent capture reconfiguration "unverified". The packet contains no successful real-device playback-to-record result. This is a validation gap, not proof that recording loses audio.
- fix: Verify record, play, dismiss, start another session and record again on a real device, checking the second recording's audible track and interruption recovery. If automatic configuration fails, implement explicit, serialized ownership transfer between playback and capture. Record the verified behavior and add regression coverage appropriate to the failure.

FINDING 8
- dimension: 6
- severity: polish
- target: storycue/StoryCue/Views/SessionDetailView.swift:144 quote: "ExportModel(sessionID: sessionID, library: library, exporter: model.exporter).canExport"
- veteran counterpart: BoardBound/boardbound/app/quiz/question.tsx:72 quote: "const todayTotal = useMemo(() => getTodayAnsweredCount(), [isAnswered]);"
- evidence: Every evaluation constructs an observable ExportModel solely to read eligibility, then discards it. The veteran avoids repeatedly rebuilding derived work without relevant changes. The allocation is demonstrable; a visible hitch is not established.
- fix: Extract export eligibility into a shared query on Library or a pure helper used by both the button and ExportModel. Construct the actual ExportModel only when Export is tapped, preserving live eligibility updates.

FINDING 9
- dimension: 5
- severity: polish
- target: storycue/StoryCue/Views/RecordButton.swift:27 quote: ".fill(Color.red)"
- veteran counterpart: burn-wizard/app/src/styles/design-system.css:49 quote: "--warning: 43 89% 58%; /* Amber for caution */"
- evidence: House rule 5 requires shared spacing and radius tokens. RecorderView still uses spacing 16, bottom padding 24, countdown padding 32 and handle dimensions 36x5 directly; StorageBanner uses `.orange`, while recording colors otherwise live in DesignTokens. These literals bypass the shared visual vocabulary.
- fix: Add semantic record-control and warning colors to DesignTokens and replace the view-level color literals. Reuse existing spacing tokens for 16/24 and add named tokens for the missing countdown and handle geometry. Preserve established appearance unless contrast verification requires a change.

VETERAN FEATURE 1
- what: Let people bookmark a question to return to later.
- veteran: BoardBound/boardbound/app/quiz/question.tsx:272 quote: "toggleMarkForReview(currentQuestion.id);"
- where it would go in the target: RecorderView.swift and SessionDetailView.swift
- why it fits this app: An interviewer could flag an answer needing another conversation without interrupting the current take.

VETERAN FEATURE 2
- what: Offer a quiet haptics preference.
- veteran: wilderness/src/services/nativeHaptics.ts:45 quote: "/* haptics are optional */"
- where it would go in the target: Haptics.swift and a small preferences surface; a settings screen is not in packet.
- why it fits this app: People could silence optional tactile feedback while retaining visible recording and completion states.
 
The veteran excerpt supports treating haptics as optional enhancement, but does not demonstrate a user-facing toggle; that proposed preference is supported by the supplied Apple guidance.

Tellfolk already pairs recording state with visible glyphs, readable status, VoiceOver announcements and short motion that respects Reduce Motion.
Its consent-first camera setup, system playback controls, export retry, deletion confirmations and recovery choices provide a solid foundation.