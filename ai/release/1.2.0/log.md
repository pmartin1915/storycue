# 1.2.0 release log

**Astra's look, for Perry to try on TestFlight. Not submitted.** Release SHA `8bd0f54` (PR #31). Deploy run 52255331303 (run 20); build 20.1 is VALID and in internal testing, build id `fd97f0a8-bfd7-4131-a560-7d7a5b79f3a9`.

1.1.0 was held on 2026-12-08 for "Recording stopped unexpectedly" on Perry's phone. Its fix (PR #29, `1b5e5ae`) is in this build. Only a real recording on a phone can confirm it: the simulator uses a stand-in camera.

## What changed

- Astra's (Sol's) blind redesign: new colours and type, a drawing for each deck, three tabs, a page for each deck, small pictures beside the answers.
- Settings, Background: Cream (the default) or White `#FDFCF9`. Dark mode follows the phone.
- Kept from before, where Astra drew something else: Record with a countdown and Done (Astra drew Pause, Skip and Next), an upright picture that shows the whole recorded frame, and the old app icon.
- The deck, consent, recorder and finished recording now share one navigation path in `RootView`. With the recorder pushed beside open links, it often never appeared after We're ready (screenshots run 52235817643).

## Checks

CI on the PR head `771dcba`: Build & Test passed, and so did the App Store screenshots. The review-screens step does not fail the job, so its log was read (run 52251397615):

- Record, pause, Done, saved recording, Record another: passed, end to end for the first time. The demo camera used to stop at "Saving..." because it never reported a finished clip.
- Accessibility audit: failed with 3 warnings, text size on two recorder lines and clipping on one Settings line. The last run before the redesign had 13. By eye the text shows in full.
- Countdown test: failed on a 10-second wait on a slow simulator, then went on to record. It passed in the three runs before.
- Screens looked at in cream, white, dark and at the largest text size.

Sonnet reviewed it twice and would merge (Sol was out of quota). Its one navigation note was fixed. The demo camera change and the last wording and button fix came after that review.

Not checked: a real phone, a real camera, VoiceOver by ear, small iPhones by eye.
