# Bearforming checkpoint — December 26, 2026

Verified Dordisha/Bearforming draft PR #6 at 4e6f82359ea3efe965df6df13275b0bc5286a6f5, tree 4b5c0b48c197431181c5884732fca911e38ea50c, and restored the local checkout to that exact tree before editing. Retrieved current checkpoint/backlog, PR discussion and Library market direction/native proposal; no new owner instruction or approved native list found. Direct logs for run 51786793208/job/160098672289 confirm 161 tests passed, zero failures and unsigned SDK BUILD SUCCEEDED for that baseline.

## Coach reflects the saved workout

The Today/training Coach response now reads the authored draft and shared Today summary instead of generating a fresh TrainingPlan. It retains edited movement names and set counts even when preferences change, respects an explicitly empty draft, and labels a suggestion as unsaved only when no draft exists. Pain/unwell readiness, explicit recovery and active cardio/strength sessions take priority. Recovery is a preference, timers are unconfirmed activity, and planned exercises are not reported as performed. Responses do not mutate the draft or log.

Two synthetic regression methods cover edited six-movement drafts, changed focus/time, persistence, empty versus absent draft, recovery, active cardio/strength, pain readiness and state isolation. Existing completed-history, cycling provenance, partial finish, adjacent-day correction and numbered-export coverage remains in place without duplicate fixtures or personal workout data. Normal six exercises, manual Upper/Lower/Cardio/Push/Pull, Full body and recovery are preserved. No schema, workflow or service change. Version 0.1.0 (1).

## Validation and native acceptance

Expected final suite: 163 unit tests. Final commit/tree and observed CI results are recorded in PR #6 after saving. Local diff check passed; Scripts/check.sh is blocked by missing Swift/macOS/Xcode. Existing hosted macOS CI is available for unit tests and unsigned simulator SDK compilation. Interactive simulator/device execution is unavailable. These are separate validation levels.

Native executed: 0. All 20 proposed BF-T cases remain pending owner vetting; no approved denominator or native pass rate is established. Refine existing BF-T18 with BF-T05/recovery setup, without adding a case or changing priority: edit a synthetic six-movement draft and set count, change focus/time, ask Coach what to train, and compare its movement list/count/explanation with Today after relaunch. Check empty versus absent drafts, selected recovery, active cardio/strength and pain readiness. Confirm no draft replacement or inferred performed activity. Reuse existing evidence/import and persistence proposals; these interactive checks are unexecuted. Overall acceptance requires >=95% of all approved cases and every critical case passing, with blocked/skipped disclosed and never counted as passes.

Next: verify final CI and fix in-scope failures, then alternative-source application preserving prior review/revocation, guarded progression and approved native acceptance. Issue #2 remains import owner. January 2027 release remains conditional. No new costs, issues, workflows, merge/release, outreach or dashboard feeds.
