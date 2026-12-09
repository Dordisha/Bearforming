# Bearforming checkpoint — December 9, 2026

Verified Dordisha/Bearforming draft PR #6 at 28dbb90336d9f7a36bce26b14b554f23adbffb62, matching clean local/remote source. Retrieved prior checkpoint, roadmap, source/review tests, PR discussion and Library market direction/native proposal. No newer owner direction or approved native equivalent found. Issue #2 remains structured import owner; earlier history and numbered-part work retained.

## Bounded fix: parent review revocation cannot silently revive familiarity

Previously, saving an entry as unreviewed/planned/non-lifting/assistant-source excluded it from recommendations but retained dormant row confirmations and familiarity opt-ins. Restoring its eligible parent fields could revive them without a fresh quantity review. saveJourneyEntry now clears row quantity confirmations and familiarity opt-ins whenever the saved parent is ineligible. A shared eligibility predicate keeps save-time revocation aligned with the planner's gate. Entered sets, quantities, catalog match, original evidence and workout day remain available. Eligible saves are unchanged. UI explains the consequence before saving an ineligible record. Cancel still discards editor changes; revocation occurs on save, not on a temporary toggle.

Two synthetic regressions cover four parent revocation paths, persistence/reapproval, separate fresh confirmation and fresh opt-in, retained source/quantities/draft/history, eligible saves and newly saved unreviewed rows. No personal data used. No automatic alternative application, inferred activity or numeric progression. Existing six-movement normal plans/manual modes/full-body/recovery/verified cycling remain intact. This fixes future save transitions; it does not infer prior revocations in legacy records or migrate historical confirmations.

## Checks and acceptance

Expected suite: 133 core tests. Local Scripts/check.sh blocked: Linux lacks Swift/macOS/Xcode. Final diff check passed. Final saved-source hosted core/unsigned SDK results, exact commit/tree/run are recorded in PR #6; previous 131-test pass is historical only.

Initial candidate 10b8e84 ran 133 tests with one failure: the catalog-persistence fixture saved confirmed quantities under an unreviewed, unclear parent. Its positive persistence setup now explicitly marks the synthetic parent reviewed/completed, consistent with the new save contract. The new revocation regressions separately assert unreviewed-save clearing. Full final regression and SDK checks must pass after this fixture correction; the initial failure is not a final pass.

Approved native cases found: 0; native executed: 0. Existing critical BF-T17 refinement pending owner vetting: using synthetic reviewed/confirmed/opted-in lifting, uncheck parent review and Cancel (saved state unchanged); uncheck and Save/reopen (quantities retained, confirmations/opt-in cleared); reapprove/save (no silent familiarity revival); explicitly reconfirm, then opt in again. Repeat planned/non-lifting parent transitions and verify saved draft remains intact. Existing scenarios remain proposed; no new native case/priority/issue. Interactive simulator/device unavailable. Unit/SDK checks are not native acceptance. Overall acceptance requires >=95% of all approved cases and every critical case passing, blocked/skipped disclosed and never counted as passes. January 2027 conditional.

Next: explicit alternative application/revocation and unit/date-safe numeric history, plus owner-approved native acceptance. Parsing responsiveness and large-history memory remain limitations. No new costs, workflows, issues, merge/release, outreach or dashboard feed.
