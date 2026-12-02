# STATE: storycue (NOW)

**Updated 2026-12-01.** Keep this to one screen. Update it in the same commit as any change of state, and replace lines rather than appending dated entries. Older state is in `ai/archive/STATE-through-2026-10-04.md`; handoffs live in `docs/HANDOFF-*.md` (newest: `docs/HANDOFF-2026-10-04-s6-icon-card.md`).

## Critical path
Tellfolk (formerly StoryCue) 1.0 was added for review by Perry on 2026-10-19 (ASC status: Waiting for Review; build 15.1 attached; unverified in ASC since the click). Next: watch Apple mail (to:pmartin1912@) for review status; if Apple rejects the name, the fallback is a rename in ASC before approval. Owner: Perry.

## Live workstreams
| Stream | State | Next |
|---|---|---|
| App code | comeup pass 2026-12-01 (second; Sonnet/Kimi/Sol all held) in progress on branch `comeup/2026-12-01`: adjudication `ai/comeup/2026-12-01/adjudication.md`, PRs A-D pending. Before that, comeup pass 2026-11-09 (Sonnet/Kimi/Sol review, `ai/comeup/2026-11-09/`): PRs #19-#22 merged to main (#22 = Perry's veteran picks V1-V5, `cecd196`). All for the NEXT version; 1.0 in review is untouched | Next TestFlight build: Perry's device look (amber pill near 10 min, toasts, VoiceOver countdown); second comeup pass takes the audit flags and the Dynamic Type caps (scorecard) |
| TestFlight | 1.0 (14.1) = deploy run `37258274920` from main `f2332ea`, Xcode 27A266a | Perry device checks (Reduce Motion morph, VoiceOver, haptics, serif over camera, drag feel) |
| S6 listing | metadata in `docs/S6-ASC-METADATA.md`; support/privacy pages on martinapps-site branch `storycue-pages` `cd10b5d`, MERGED and live (martinapps-site `cfaa378`, 2026-10-16) | None; support and privacy URLs resolve |
| Featuring nomination | drafted `docs/S6-FEATURING-NOMINATION.md` (`0e8fe1b`), App Launch window 11-16..11-29 | "Why I built it" line DONE 2026-10-19 (in the doc); Perry files; week of 2026-10-19, Claude prefills the nomination (was targeted ~10-09; filed status unverified, last seen 2026-10-04) |
| S7 Duo pivot check | re-framed: is a RELEASE 27.1+ Xcode on the runner image and does ASC accept 27.1 builds (a beta does not count). Date 10-10 has passed; outcome unverified, last seen 2026-10-04 | Re-check runner image; S9 Duo path is after 1.0 |

Status: **Tellfolk 1.0 RESUBMITTED 2026-11-10 ~20:30Z with build 16.1 (comeup), WAITING_FOR_REVIEW, releaseType AFTER_APPROVAL** (boss session, Perry's go). The 2026-10-20 submission (build 15.1) got Guideline 2.1 Information Needed (device video + info) on 2026-10-30; items 2-6 are in App Review Notes and the device video is attached (`tellfolk-review.mov`, 3.1 MB: multi-part uploads over 5 MB never left UPLOAD_COMPLETE, see ~/.claude/PAPERCUTS.md). The reply draft in ai/comeup/2026-11-09/ was not sent; the old thread closed when its submission completed. Name check was exact-match USPTO + App Store only, not legal clearance.

## Waiting on Perry
0. **Pick veteran features for Tellfolk (comeup 2026-12-01, second pass).** Recommended: VF1 press feedback on the record ring and Next, VF2 "Record another" on the finished-session screen, VF3 measured contrast ratios beside each colour token with a test. Optional: VF4 fade on question change, VF5 56 pt Done/Next. Not recommended: VF6-VF9. Full table: `ai/comeup/2026-12-01/adjudication.md`. Findings that do not depend on this are being built meanwhile.
1. Device checks from comeup 2026-11-09 (next TestFlight, no date): share sheet Cancel vs Save to Files message (IDEAS C5), record -> play -> record keeps audio (C24), recorder text contrast the CI audit flagged (scorecard M6).
2. Later: free + one-time unlock for 1.x (parked for 1.1, sitting 2026-10-16; undated, the 2027-01-15 date was model-set and removed, Perry 2026-10-19; `isIncluded` bit exists in the deck model); optional real-camera recorder screenshot and captioned screenshots; incoming-call-mid-clip test was deferred in S5 rung 4b.

## Hard dates
- 2026-10-16: submit 1.0 (S8).
- 2026-11-16..11-29: featuring nomination window (App Launch, Thanksgiving).
- 2027-03-14: distribution cert expires (no renewal needed before then).

## Traps
- Deploy command is blocked by the classifier; Perry runs `! gh workflow run deploy.yml --ref main -f upload=true -f duo=false`. A `!`-prefixed `gh secret set` saves an EMPTY value (no TTY); use a real terminal.
- Red "Select Xcode" on every push means the allowlist gate fails closed: the image replaced the RC with a build not in `ASC_REVIEW_XCODE_BUILDS` (`.github/scripts/select-xcode.sh`, both repos). A GA 27.x is approved by definition; add its build number. Beta Xcode builds cannot be submitted.
- Review-screenshot steps are `continue-on-error`: read the test log, not the check color (`ai/IDEAS.md`). `build.yml` runs on PRs only; code reaches main only through a green PR, docs/STATE commits go straight to main. Repo is public (Actions minutes free).
- Hand-authored XcodeGen lacks Xcode template defaults: `ENABLE_TESTABILITY` (`30696c0`) and `SWIFT_ACTIVE_COMPILATION_CONDITIONS: DEBUG` (`e735199`) had to be set in `project.yml`. Profile name must be exactly "StoryCue AppStore". No local Swift compiler. Kimi/Sol quota walls: check `return_code`, not prose.

## Where things live
- Plan and verdicts: `docs/PLAN.md`, `docs/research/SYNTHESIS-2026-09.md`, governing order `docs/STRATEGY-2026-09-22.md`.
- Specs `docs/S*-SPEC.md`; audits and reviews `docs/reviews/`; design review `docs/reviews/DESIGN-REVIEW-2026-10-03.md`; house style `dev-ops/research/WW-0103-ADJUDICATION.md`.
- Deferred ideas: `ai/IDEAS.md`. ASC screenshots: untracked `.orchestrate/asc-screenshots-2026-10-04/` (artifact `asc-screenshots-6.9`, run `37258281482`).
- ASC app Apple ID `6818468570`, bundle `dev.pmartin1915.storycue`; signing `.p12` at `C:\tmp\apple-signing\storycue.p12`.
- Old per-session commit list, CI run IDs and Duo-SDK runner-image history: `ai/archive/STATE-through-2026-10-04.md`.
