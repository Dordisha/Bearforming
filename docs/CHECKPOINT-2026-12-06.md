# Bearforming checkpoint — December 6, 2026

Verified Dordisha/Bearforming draft PR #6 at 85deaa2746fc439e3122a6277c1d17def2bdf9f1, clean matching local/remote source. Read December 5 checkpoint, roadmap, source/import coverage, PR discussion and Library market direction/native proposal. No newer owner direction or approved native equivalent found. Issue #2 remains structured import owner. Earlier history and numbered-export work retained without duplication.

## Bounded increment: explicit keep-saved comparison decision

Each retained source alternative can now be marked Keep saved record in record review. Decisions are held locally alongside review edits and committed through the same store update on Save; Cancel discards them. Decisions can be reopened by switching off the choice. Nothing automatically replaces the original, changes approval or applies the alternative as activity. Source variants and decisions remain isolated from recommendations, recovery and numeric progression.

An optional keptSavedRecord field preserves legacy decoding. Deduplication compares only raw evidence, not decision status: reimporting the same evidence preserves the prior decision, while any different text/timestamp/role/parent remains a distinct undecided alternative. Missing or deleted variants cannot receive decisions. Original evidence remains available. Three synthetic regressions cover persistence/reimport/new evidence and planning isolation, reopening/missing/deleted guards, and old variant decoding/identity. Existing six-movement sessions, manual choices, full-body/recovery and verified cycling are preserved.

## Checks and acceptance

Expected suite: 126 core tests. Local Scripts/check.sh blocked: Linux has no Swift/macOS/Xcode. Final diff check and saved-source hosted core/unsigned SDK results, exact SHA/tree/run are recorded in PR #6; previous 123-test result is historical only.

Approved native cases found: 0; executed: 0. Existing critical BF-T17 refinement, pending owner vetting: compare a synthetic alternative, select Keep saved record then Cancel and reopen (decision unchanged); repeat and Save/reopen (decision retained); repeat the same import (no new alternative/decision loss); import a changed source (new alternative needs review); switch off decision and Save/reopen. Original approval, draft and Today explanation must remain unchanged. Earlier refinements remain proposals; no new case/priority/issue. Interactive simulator/device unavailable. Unit tests and Simulator SDK compilation are not native acceptance. Overall acceptance needs >=95% of all approved cases and every critical case passing, with blocked/skipped disclosed and never passes. January 2027 conditional.

Next: explicit alternative application/revocation rules and unit/date-safe numeric history, plus approved native acceptance. Keeping the saved record is supported; applying another version remains unavailable. Parsing responsiveness and large-history memory remain limitations. No new costs, workflows, issues, merge/release, outreach or dashboard feed.

Initial candidate 50edc427aa6da753157b2bde8583696b238c00bc passed 126 core tests but failed SDK compilation: Today still used the older EntryEditor callback. Updated Today to save decisions in the same transaction and use shared deletion cleanup, matching Journey. Final candidate reruns the complete existing workflow; the first failed build is not hidden or counted as a pass.
