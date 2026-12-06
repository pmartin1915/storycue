# comeup scorecard: Tellfolk, second pass 2026-12-01 (finished 2026-12-05)

Reviewers held 2026-12-01: Sonnet, Kimi, Sol (adjudication.md, D1-D17, VF1-VF9). 2026-12-05: no new review round (the packet covered the app; this pass finished the shipped-to-branch work). Reviewer agent (Sonnet) read PR-D before commit; no Sol on PR-D.

## Shipped to main (CI Build & XCTest green on each)
- #24 share sheet: cancel returns to the choices, ready-to-share copy, permission primer on consent (D1-D3)
- #25 camera unavailable: Try again rebuilds a clean session (D6)
- #26 recorder accessibility: audit flags, Dynamic Type caps, VoiceOver row labels, tokens (D7-D12)
- #27 PR-D: Library.canExport query replaces per-render ExportModel (D14); record dot and warning symbols on tokens (D13); VF1 press feedback, VF2 Record another, VF3 contrast numbers + unit test, VF4 question fade, VF5 56 pt Done/Next; D17 back-route UI test (testComeupBackRoutesWork)

## Not verified
No Swift compiler locally; CI compile + XCTest is the proof. #27 screenshots job and the new UI test ran after merge, not read here. Reviewer flagged (unverified): the 56 pt Done frame may be clipped by the nav bar height; back-route test skips the session-detail leg if the demo seeds no session row. No device run.

## Deferred (ai/IDEAS.md)
D4 disk-full end reason, D5 pill AX1 cap, D15 blocking audit.
