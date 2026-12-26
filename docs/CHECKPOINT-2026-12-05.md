# Bearforming checkpoint — December 5, 2026

Verified Dordisha/Bearforming draft PR #6 at 0ba2eedf2edcaf88582954b27ca219609c783826, matching clean local/remote source. Retrieved December 4 checkpoint, roadmap, import source/tests, current PR discussion, issue #2 and Library market direction/native proposal. No newer owner direction or native approval found. Previously completed numbered-part, partial-finish, adjacent-day correction and bounded-file work retained without duplication.

## Bounded increment: retain alternative sources for comparison

Changed duplicate source evidence is now saved in an optional, separate importSourceVariants collection. Each variant retains conversation/message identity and original text, timestamp, author role and parent identity, including unknown values. Exact variants deduplicate across batches and disk reload. Original Journey records, edits, approvals, structured occurrences, drafts and activity remain unchanged. The collection is not read by planning, recovery, Coach or numeric progression. Old files lacking it still decode; no existing field or schema version is rewritten.

Journey labels records with alternatives and shows read-only alternative evidence under Source in Review record. The result message now states that alternatives are retained but not applied. Existing manual review remains explicit; automatic replacement, conflict-resolution status and applying numeric history are not implemented. Deleting the last record for a source identity removes its alternatives, while unrelated sources remain. Missing dates/amounts are not inferred, assistant recaps are not promoted, and no personal records were used.

Three new synthetic regressions cover retention/deduplication/disk persistence and planning isolation, deletion cleanup, and legacy decoding plus review edits. Existing source-difference regression now checks variant persistence separately from unchanged activity state. Normal six-movement planning, manual Upper/Lower/Cardio/Push/Pull, full-body/recovery and verified cycling behavior remain intact.

## Validation and acceptance

Expected suite: 123 core tests. Local Scripts/check.sh blocked on Linux without Swift/macOS/Xcode. Final saved-source hosted core/unsigned SDK results with exact SHA/tree/run are recorded on PR #6. Final diff check passed. Prior 120-test result is historical only.

No approved native equivalent found; 0 native cases executed. Existing critical BF-T17 refinement, pending owner vetting: import a synthetic changed duplicate after reviewing its original; verify the original approval/text remain, the alternative is labelled not applied, unknown date stays unknown, and both survive reopen. Repeat the import and verify no duplicate alternative. Compare Today before/after, then delete the record and verify alternatives disappear while unrelated records remain. Earlier BF-T17 scenarios remain pending; no new case/issue or priority change. Interactive simulator/device unavailable. Hosted core tests and Simulator SDK compilation are not native acceptance. Acceptance requires >=95% of all approved cases and every critical case passing, with blocked/skipped disclosed and not counted as passes. January 2027 remains conditional.

Next: explicit conflict-resolution status/application rules and unit/date-safe numeric history application, plus owner-approved native acceptance. Alternatives are retained indefinitely until their record is deleted; large-history responsiveness and parsing-memory expansion remain limitations. No new costs, workflows, issues, merge/release, outreach or dashboard feed.
