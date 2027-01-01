# Bearforming checkpoint — December 3, 2026

Verified Dordisha/Bearforming draft PR #6 at fdc718cec43f42055bfa1922262197ef38cfc159, with a clean matching local checkout and delivery branch. Read December 2 checkpoint, roadmap, current import/parser/tests, issue #2, PR discussion, project context and Library market direction/native test proposal. No newer Bearforming source or native approval found. The numbered-export sequential regression and guidance already exist; retained them rather than duplicating the work. Issue #2 remains the structured import owner.

## Bounded increment: disclose changed duplicate source evidence

Previously a repeated conversation/message identity was silently counted as a duplicate even if its source evidence changed. ImportSummary now reports changedDuplicates as a subset of skipped duplicates. The existing import result alert explains that different source text, timestamp, role or parent link was not saved or applied. Existing source evidence, owner edits, approvals and structured review remain untouched. Identical source evidence with different editable review fields or a renamed conversation title does not raise this notice.

Detection also covers repeated identities in a single batch and tolerates legacy states containing repeated IDs; the first saved version remains the comparison baseline. Missing provenance stays missing and counts as a difference when the incoming value differs. No dates, quantities, completion or corrections are inferred, no candidates are restaged, and no schema migration is needed. This is detection/disclosure only: incoming variants are not retained, and side-by-side conflict resolution remains outstanding. It does not revoke existing review or automatically apply a newer export.

Added three synthetic core regressions for source-field differences and state round-trip preservation, owner-review-only changes, and same-batch/legacy repeated identities. Extended the existing sequential export and changed-source regressions with count assertions. No personal workout content used. Six-movement planning, manual choices, full-body/recovery, cycling, saved drafts and completed-history behavior remain unchanged.

## Validation and acceptance

Expected core suite: 117 tests. Final diff check passed. Local Scripts/check.sh is blocked: Linux has no Swift/macOS/Xcode. The unchanged existing hosted macOS workflow will check the final saved source; exact commit/tree/run and final results are recorded on PR #6. Prior 114-test results are historical, not this version's result.

Existing critical BF-T17 refinement, pending owner vetting, NOT RUN interactively: after the sequential JSON-part review/save/reopen steps, import the same identity with changed source evidence. The result should report one skipped duplicate with one source difference; reopening the entry should show the original evidence, explicit review and approval unchanged. Reimport identical original evidence after editing review text/date/status and verify no source-difference notice. Earlier adjacent-day correction, unknown quantity, partial-finish and pending-import refinements remain proposed. No new native case, issue or native priority change.

Approved native cases verified: 0; executed: 0. Interactive simulator/device unavailable. Hosted unit tests and unsigned simulator SDK compilation are not native acceptance. Overall acceptance requires >=95% of all approved cases, all cases completed and every critical case passing; blocked/skipped cases are disclosed and never counted as passes. January 2027 remains conditional on these gates and device readiness.

Next: explicit source-variant review/resolution and unit/date-safe numeric history application, plus owner-vetted native acceptance. No new costs, workflows, issues, production merge/release, outreach or dashboard feed.
