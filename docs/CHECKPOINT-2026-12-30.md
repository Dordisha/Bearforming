# Bearforming checkpoint — December 30, 2026

Verified Dordisha/Bearforming draft PR #6 head d1bb44cbaccf60c4342a4ce320869f046d088562 and restored local source/checkpoints to matching tree 3ea4c0498618e39ada1dadd728afd77cf94b41c0 before editing. Retrieved latest checkpoint/backlog, PR discussion, Library market direction and native proposal; no new PR comments or approved scenario list found. December 29 job 162488006003 was cancelled before steps ran; retry requested, with no baseline pass assumed.

## Selected alternative provenance

Explicit alternative text adoption now retains a snapshot of the selected source alongside the unchanged original message. The review editor displays selected text, author, message date (unknown if absent/nonfinite), and reply link separately, explaining that later review edits may differ and that selection does not confirm activity. Subsequent explicit selection replaces the selection snapshot; ordinary edits/reimports retain it. Comparison decisions are excluded from the snapshot. This optional field preserves legacy decoding and does not feed planning, completion, recovery or quantity calculations.

One synthetic regression extends existing AlternativeDraftTests for save/reload/edit/reimport, second selection, original preservation, unapproved/no-workout isolation and old records without the optional field. Existing six-movement plans, manual focus choices, Full body/recovery, cycling gates, partial finish and numbered imports remain unchanged. No personal workout data copied or missing amounts inferred. Version 0.1.0 (1); no schema-version bump, service or workflow change. Existing issue #2 remains owner.

## Validation and acceptance

Local diff check passed. Scripts/check.sh is blocked locally because Swift/macOS/Xcode are unavailable. Final expected suite: 168 tests and unsigned simulator SDK compilation through existing hosted macOS CI. Exact final commit/tree/job and observed results are recorded in PR #6; queued jobs are not passes.

Native executed: 0; all 20 proposed cases await owner vetting. Refine existing BF-T17: adopt synthetic user alternative text, Save/reopen, verify selected snapshot and original are separately visible; edit review text, reimport, and confirm snapshot persists. Select a second alternative and verify only the selection snapshot changes while original evidence remains. Unknown message date remains unknown; no activity or quantity approval follows selection. Cancel and write failures use existing BF-T13/BF-T17 proposals. These are unexecuted native scenarios, not a new case or priority. Interactive simulator/device unavailable. Acceptance requires >=95% of all approved cases and every critical case passing, with blocked/skipped disclosed and never counted as passes. No approved native denominator exists.

Next: final regression evidence/in-scope fixes, guarded progression and approved native acceptance. January 2027 release remains conditional. No new costs, issue, merge/release, outreach or dashboard feed.
