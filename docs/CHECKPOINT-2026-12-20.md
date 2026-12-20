# Bearforming checkpoint — December 20, 2026

Verified Dordisha/Bearforming draft PR #6 at 4071cbb29cbb2470083e79fa5394ad94802ad7d1, tree 31a7b1be4600583e6a90b65d88db9a0530b3a20f, matching clean local source. Read checkpoint/backlog, PR/discussion and Library market direction/native proposal. No new PR owner instructions or approved native list found. Previous final source passed 152 tests and unsigned SDK compilation. Existing history/import/correction/numbered-part fixtures retained; no personal workout data copied.

## Completed-activity correction

An active completed set edited to zero reps previously retained its completion timestamp and could remain activity evidence. Zero reps now clears that timestamp and the rest deadline, matching explicit Undo. Returning to positive reps does not silently restore completion. Zero weight remains valid and does not undo completion. Invalid combined edits reject atomically; zero on an already-pending row leaves the rest deadline unchanged. Skipped completed rows can be corrected to zero, then require Restore before further edits/completion. Logger explains this behavior.

Two synthetic regressions cover zero-load distinction, six-movement partial history/reload/finish, exclusion from previous performance, invalid combined edits, skip/restore/fresh completion and pending-row isolation. Six default exercises, manual modes, authored movement list, other sets, import gates and verified cycling/recovery logic remain intact. No historical migration or invented quantities/activity.

## Checks and native acceptance

Expected final suite: 154 core tests. Exact final commit/tree and hosted regression/unsigned SDK results are recorded in PR #6. Local Scripts/check.sh blocked by missing Swift/macOS/Xcode on Linux. Interactive simulator/device unavailable; native executed 0; approved cases found 0. Unit/SDK checks are not native acceptance.

Existing BF-T06/BF-T08 and partial-history refinement pending owner vetting: using synthetic data, complete a set, edit to zero reps while keyboard is focused, relaunch and confirm completion/rest cleared; enter positive reps and verify explicit completion is required. Repeat on a skipped completed row, restore, and complete again. Verify zero weight does not undo and invalid text preserves saved state. Finish/reopen a six-movement plan and verify zero-rep corrections provide no completed evidence. No new native case or priority. Overall acceptance requires >=95% of all approved cases and every critical case passing; blocked/skipped disclosed and never counted as passes.

Next: alternative-source application/revocation, guarded numeric progression and approved native acceptance. Issue #2 remains import owner. January 2027 conditional. No new costs/issues/workflows, merge/release, outreach or dashboard feeds.
