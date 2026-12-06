# Handoff 2026-12-06 -- Tellfolk 1.1.0 (lane comeup-tellfolk)

<!-- READ-FIRST:START -->
**State:** comeup finished (PRs #24-#27 merged), bump #28 merged, build 17.1 VALID in TestFlight (SHA 2b76f62, run 47678779396). ASC 1.1.0 id 0aba9ee6-8cbc-4bca-9b24-6ba55b9e7d87 is PREPARE_FOR_SUBMISSION, build attached, What's New set, AFTER_APPROVAL, asc.py release check no FAIL. NOT submitted.
**Next:** only after Perry's "clear 1.1.0" (his 5-item phone check on 17.1): release-train step 9: re-run `asc.py release tellfolk 1.1.0 --build 17.1`, POST reviewSubmissions (IOS, app 6818468570), POST reviewSubmissionItems (version id above), verify only this version, PATCH submitted:true, confirm WAITING_FOR_REVIEW, update STATE + ai/release/1.1.0/log.md, lane-report done, lanes.json row done.
**Waiting on Perry:** phone check: share sheet Cancel vs Save; record-play-record audio; recorder contrast; Record another; Done/Next feel.
**Traps:** gh/git: start commands with `unset GITHUB_TOKEN GH_TOKEN;` (rotated token). ASC writes: scratch script ascw.py used asc._token(); asc.py itself is GET-only. Deploy dispatch is classifier-blocked; never re-run past upload.
<!-- READ-FIRST:END -->
