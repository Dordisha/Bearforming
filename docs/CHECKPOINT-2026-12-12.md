# Bearforming checkpoint — December 12, 2026

Verified clean Dordisha/Bearforming draft PR #6 at be5266598866adc223ad7347a248c402cf6c6e77, matching remote. Inspected prior checkpoint, roadmap, source/tests, PR/discussion and Library market direction/native proposal. No newer owner instruction or approved native equivalent found. Issue #2 remains import owner; all earlier structured/numbered export work retained without duplicate fixtures.

December 11 queued run is now directly verified: job 149964531945 reports 138 tests with zero failures and BUILD SUCCEEDED using iphonesimulator26.5. This historical source/SDK result is not native acceptance.

## Bounded persistence safeguard

Active substitution already had a UI gate for completed/skipped exercises. It now also checks the current saved exercise by UUID at mutation time rather than writing by a captured array index. Completed sets (including future timestamps), skipped rows, missing/replaced IDs, same-name and unknown catalog choices reject without mutation. Valid pre-completion substitutions retain existing replacement behavior with fresh exercise/set identities. Other rows, active workout identity, authored draft and history remain intact. UI routes through this guard. No new exercise selection policy or inferred training.

Three synthetic regressions cover reordered identity targeting and persistence, stale repeated callbacks, completion/skip since menu render, invalid/missing/same-name/finished-session guards and state isolation. Six normal exercises, manual modes, recovery, cycling and import evidence safeguards unchanged.

## Checks and acceptance

Expected final suite: 141 core tests. Exact final candidate/tree/run and observed results are recorded in PR #6. Final diff check passed. Local script blocked by missing Swift/macOS/Xcode. Interactive simulator/device unavailable.

Approved native list not found; native executed 0. Existing BF-T10 refinement pending owner vetting, not a new case: on a synthetic six-movement workout substitute an untouched row, reopen and verify other rows/order; complete a set then attempt substitution (disabled); skip remaining sets then attempt (disabled); restore/undo explicitly and verify pre-completion substitution behavior. Verify saved draft and completed history unchanged, with no silent set loss. Stale callback guards are separate source regressions, not native claims.

Acceptance requires >=95% of all approved cases and every critical case passing; blocked/skipped disclosed and never counted as passes. January 2027 remains conditional. Next: alternative import application and guarded numeric progression, plus approved native acceptance. No new costs/workflow/issues, merge/release, outreach or dashboard.
