# Bearforming checkpoint — December 29, 2026

Verified Dordisha/Bearforming draft PR #6 head 39bcb942dfd12df6ff0d2187dee8018d0de18f8b, restored its latest documentation and matched tree 145750cff35a1833ba1075aea1e0a2f76aeec378 before editing. Read current source/backlog, checkpoint, PR discussion and Library market direction/native approval status. No new PR comments or native approval found. Baseline: 165 tests and unsigned SDK build passed on the unchanged app source in retry job 161734476487, after the original cancellation.

## Explicit alternative text review

Under existing issue #2, matching user-authored alternative export text can now be explicitly copied into the review draft. The saved record is untouched until Save; Cancel discards the draft. Only text is adopted: original source text/date/role/reply identity, record identity/date and entered lifting rows remain. Approval, cardio duration/effort, lifting quantity confirmation and familiarity opt-in are cleared. Dates/amounts must be reviewed again. Non-user, mismatched and blank alternatives cannot supply text. No automatic replacement or source-author inference; alternative source metadata is not adopted. Keep-saved comparison remains available. This is a bounded text-adoption increment, not full source replacement.

Two synthetic regression methods cover draft isolation, preserved original/entered values, revoked approvals/quantity/familiarity, save/reload/reimport, six-movement plan isolation and invalid alternatives. Existing partial-finish, adjacent-day correction and numbered-export coverage retained without duplication or personal workout data. Version 0.1.0 (1); no schema/workflow/service change.

## Validation and acceptance

Local diff check passed; local Scripts/check.sh is blocked by absent Swift/macOS/Xcode. Expected final suite: 167 tests plus unsigned simulator SDK compilation on existing hosted macOS CI; final commit and observed result recorded in PR #6. Native execution remains unavailable and separate from these checks.

All 20 proposed native cases await owner vetting; 0 executed. Refine existing BF-T17: with synthetic user-authored original and alternative, edit/approve the original and confirm a lifting row. Use alternative text in review draft; verify original evidence/entered rows remain, approvals/quantity confirmations/cardio details clear, and Cancel preserves saved state. Repeat with Save/reopen/reimport, verify no duplicates or planning influence before fresh review, and verify assistant/mismatched/blank alternatives cannot be adopted. Reuse BF-T13 persistence failure coverage. No new native case/priority or issue. Overall acceptance requires >=95% of all approved cases and all critical cases passing; blocked/skipped disclosed and never counted as passes. No approved native denominator exists.

Next: final CI and in-scope fixes, then broader source-selection provenance, guarded progression and approved native acceptance. January 2027 remains conditional. No new costs, merge/release, outreach or dashboard feeds.
