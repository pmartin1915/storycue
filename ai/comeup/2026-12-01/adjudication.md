# comeup adjudication: Tellfolk (repo storycue), 2026-12-01 (second pass)

Reviewers held: Sonnet [x]  Kimi [x]  Sol [x] (codex-pal, account pmartin1913).
Delivery: each seat read only a scratchpad copy of `packet.md` (no repo access to the 2026-11-09 reviews). Sol and Kimi got the packet on stdin from an isolated folder; Sonnet was told to read that one file and nothing else. Sol's first launch failed on the `codex.ps1` wrapper (stdin `-` argument) and was rerun through `dev-ops/scripts/codex-pal.mjs`.
Seats: S = Sonnet, K = Kimi, O = Sol. Fabrication check: every quote below was checked in the source at `61d534b`. None was fabricated.

| ID | Dim | Finding (merged) | Said by | Verified in code? | Verdict | Reason | PR / Deferred |
|---|---|---|---|---|---|---|---|
| D1 | 2 | Cancelling the share sheet shows "Exported N videos." and the success haptic (C5) | S1 K1 O1 | yes: ShareSheet.swift:31 drops `completed`; ExportModel.swift:98 always `.finished` | accepted | Every seat flagged it. Fix without device timing: the handler's `completed` decides. A dismissal with no handler result waits briefly for it, then goes back to the choices | PR-A |
| D2 | 7 | "Preparing..." shows behind the share sheet after the export finished | S10 K11 | yes: ExportView.swift:81 `UICopy.exporting(0, 0)` | accepted | Copy describes the wrong phase | PR-A |
| D3 | 3 | "Camera unavailable" is a dead end: no Try again, and a plain retry cannot work (C23) | S3 K4 O3 | yes: AVCaptureService.swift:110 `if configured { return }`; :128 input stays attached when :152 `canAddOutput` throws; `recreateSession()` :217 guts and resets | accepted | Retry goes through `recreateSession()`, single-flight. configureSession also removes its half-added inputs on failure | PR-B |
| D4 | 3 | Full disk mid-answer reads "stopped unexpectedly"; no low-space cue inside the recorder (C22) | S4 K5 O2 | yes: RecorderPresentation.Banner has no storage case; StorageBanner only on deck picker and consent | deferred | Mapping AVError.diskFull needs a new SegmentEndReason through SessionMachine (296 lines, 776 lines of tests): its own spec, not a polish PR | IDEAS |
| D5 | 4 | Recorder Dynamic Type caps (pill AX1, banner AX2, controls AX2) break rule 18 (C21) | S2 K2 O4 | yes: RecorderView.swift:294, :317, :336 | accepted (banner, controls); pill deferred | Banner and control labels can wrap inside the existing scroll and AX5 layouts, guarded by the AX5 reachability test. The pill sits in the nav bar: moving it is the layout redesign the first pass deferred | PR-C; pill to IDEAS |
| D6 | 4 | Recorder secondary lines at white 85% over the 70% black card: the audit's "contrast failed" | K3 O6 (S14 doubts it) | yes: RecorderView.swift:243, :251 `.white.opacity(0.85)` | accepted (narrow) | Full white for the counter and next-question preview costs nothing. Fill stays at 0.7 unless the audit still flags it after this | PR-C |
| D7 | 8 | Question title "text clipped" at default size | S12 K7 O5 | partly: `.largeTitle.bold()` without vertical fixedSize inside ViewThatFits; cause not provable from code | accepted (S12's fix) | `fixedSize(horizontal: false, vertical: true)` makes ViewThatFits fall back to the scroll branch instead of truncating. The audit re-run is the check | PR-C |
| D8 | 4 | Recordings toolbar button disabled while loading (audit flag) | S6 K10 | yes: DeckPickerView.swift:45; LibraryView.swift:18 already has placeholder rows | accepted (S6) | The button never needs to be disabled: LibraryView owns its loading state | PR-C |
| D9 | 4 | Deck teaser `.secondary` "nearly passed" | S14 | yes: DeckPickerView.swift:21 | accepted | `.primary` at callout size; hierarchy comes from size | PR-C |
| D10 | 4 | Keep / Delete / Play answer read the same on every row for VoiceOver | S7 | yes: LibraryView.swift:130, :138; SessionDetailView.swift:187 | accepted | Lone finding, verified. Labels gain the question counter | PR-C |
| D11 | 2 | Done is disabled while recording with no reason for VoiceOver | S11 | yes: RecorderView.swift:73 | accepted | Hint "Stop recording first." | PR-C |
| D12 | 7 | Consent screen calls itself the permission primer but never says the camera and mic prompt is next (rule 15) | S8 | yes: UICopy.swift:20-27 comment vs text | accepted | One new line under the privacy note, outside the read-aloud text | PR-A |
| D13 | 5 | Remaining literals: record dot Color.red, StorageBanner/ExportView .orange, recorder spacing 16/24, handle 36x5 (C25) | S13 K8 O9 | yes: RecordButton.swift:27, StorageBanner.swift:10, ExportView.swift:96, RecorderView.swift:38, :44, :227 | accepted | Tokens; the record dot reuses `recordingFill` (two reds today) | PR-D |
| D14 | 6 | SessionDetailView builds an ExportModel per render (C26) | S9 K9 O8 | yes: SessionDetailView.swift:144 | accepted | A plain `Library` eligibility query shared with ExportModel | PR-D |
| D15 | 4 | Accessibility audit and review steps are continue-on-error, so new flags show green | S5 | yes: screenshots.yml:183, :200 | deferred | Same as the 2026-10-04 IDEAS item; a simulator launch flake hit the last pass, so make it blocking only after this pass's flags are closed | IDEAS |
| D16 | 3 | Audio after in-app playback is unverified (C24) | S15 K6 O7 | yes: AnswerPlayerView.swift:113-115 comment | deferred | Device check only; stays on Perry's device list | STATE |

Rejected: none outright this pass. S15's `replaceCurrentItem(with: nil)` is folded into D16 (no evidence the current release order fails).

## Veteran features to borrow (merged; Perry picks)
| VF | What | Seats | Veteran | Where | Recommendation |
|---|---|---|---|---|---|
| VF1 | Press feedback (quick scale/opacity dip, off under Reduce Motion) on the record ring and the advance capsule | S-VF1, K-VF5 | burn-wizard design-system.css:417 `active:scale-95` | RecordButton, RecorderView advanceButton | Recommended: two seats, one ButtonStyle |
| VF2 | "Record another" next step on the finished-session header | S-VF3, K-VF2 | wilderness BreathingExercise.tsx:140 "Start Over" | SessionDetailView completion header | Recommended |
| VF3 | Measured contrast ratio beside each colour token, with a unit test | S-VF2, K-VF4 | burn-wizard design-system.css:19-21 | DesignTokens + a test beside StyleLintTests | Recommended: turns the audit flags into numbers |
| VF4 | Short fade when the question text changes (Reduce Motion: none) | S-VF4 | BoardBound question.tsx:339 FadeInDown | RecorderView question title | Optional |
| VF5 | Larger (56 pt) Done and Next targets on the recorder | K-VF3 | wilderness PanicOverlay.tsx:78 `w-14 h-14` | RecorderView toolbar + advance | Optional |
| VF6 | "End session?" confirm with an answer count | K-VF1 | BoardBound question.tsx:201 | RecorderView Done | Not recommended: Done keeps every answer, nothing is lost, a confirm adds a tap |
| VF7 | Low-power look (solid fills, no countdown animation) under thermal strain | S-VF5 | burn-wizard design-system.css:290 | AnswerPlayerView, ConsentView | Not recommended: no measured cost |
| VF8 | Bookmark a question to return to | O-VF1 | BoardBound question.tsx:272 | Recorder, SessionDetail | Not recommended: new feature, not polish |
| VF9 | Quiet-haptics preference | O-VF2 | wilderness nativeHaptics.ts:45 (comment only) | Haptics + a settings screen that does not exist | Not recommended: iOS System Haptics already does this |

**Perry's pick (2026-12-01, AskUserQuestion):** VF1, VF2, VF3, VF4, VF5 (he also ticked "None this pass", read as noise next to five explicit picks). Added instruction: "Make sure they all have working back buttons including homestead" -> new item D17: every Tellfolk screen has a working back route, proven by a UI test that walks each push and sheet and back.
