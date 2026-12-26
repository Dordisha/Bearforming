# Bearforming checkpoint — December 4, 2026

Verified Dordisha/Bearforming draft PR #6 and clean matching local/remote head f244a94ac672a3be2090f07d00cf8cd98b1ed443. Retrieved prior checkpoint, roadmap, source/parser/import coverage, PR description/discussion and Library market direction/native test proposal. No new owner instruction or approved native equivalent found. Issue #2 remains the structured import owner; no new issue. Earlier numbered-parts, partial-finish, adjacent-day correction and changed-duplicate regressions already exist.

## Bounded reliability fix

The JSON picker previously allocated the entire selected file before checking its 50,000,000-byte limit. Large exports could exhaust memory before rejection. Added a shared core file reader that reads 16 KiB chunks, rejects before appending bytes beyond the unchanged limit, closes the stream on success/failure, and propagates read errors. Enforcement uses actual bytes rather than trusting size metadata. The picker invokes it before parsing or updating state, with the existing size guidance and an explicit history-preserved message.

Three synthetic regressions cover exact-limit success, one-byte-over rejection across multiple chunks, byte preservation, an oversized parsed-import flow leaving saved review/draft untouched, a subsequent valid import remaining pending, empty JSON rejection and missing-file errors. No personal archive/data used. No JSON parser, source reconciliation, planning, cycling/recovery or completed-history policy changes. Normal six exercises and manual Upper/Lower/Cardio/Push/Pull plus full-body/recovery remain intact. JSON parts are still selected one at a time; no ZIP support. This bounds raw file buffering, not JSON parsing memory expansion or UI responsiveness; asynchronous parsing remains a possible follow-up.

## Verification and acceptance

Expected final suite: 120 core tests. Local Scripts/check.sh blocked because Linux lacks Swift/macOS/Xcode. Final diff check and final saved-source hosted core/unsigned SDK results, exact SHA/tree/run are recorded in PR #6. Previous 117-test pass is historical only.

Approved native cases retrieved: 0. Native executed: 0. Existing critical BF-T17 size-limit refinement remains pending owner vetting, not executed: with synthetic JSON files exactly 50,000,000 bytes and one byte above, select each through the picker; verify the valid boundary reaches import review, oversized input shows size guidance, existing approval/draft/history survive reopen, and a subsequent small part still imports pending. Earlier BF-T17 refinements remain proposed; no new case or priority change. No device or interactive simulator available. Hosted unit tests and SDK compilation are not native acceptance. Acceptance requires >=95% of all approved cases and every critical case passing; blocked/skipped cases are disclosed and never passes. January 2027 remains conditional.

Next: explicit source-variant review/resolution and unit/date-safe numeric history application, plus owner-approved native acceptance. No new costs, workflows, issues, merge/release, outreach or dashboard feeds.
