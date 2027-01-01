# Roadmap — January 2027 target

## Milestone 1: dependable logger
- [x] Native four-tab shell written
- [x] Models, local persistence and logger source written
- [x] Source folders and persistence tests prepared
- [x] Compile app with Xcode — PR #6 candidate 63a8034, November 4 CI
- [x] Run persistence tests on macOS — 22/22 unit tests passed November 4; current results in PR #6
- [ ] Start/log/terminate/relaunch on iPhone and compare all values
- [ ] Verify focused numeric input is saved
- [ ] Verify timer, undo, substitution and finish across relaunch

## November
Confirm design, equipment/goals/time profile and units. Complete logger acceptance. Build editable history staging and provenance/review gate.

## December
Journey metrics/cycling/photos; explainable suggestions; grounded conversational coach; TestFlight device testing.

## January
Beta fixes, recovery/privacy controls, accessibility and release QA. Confirm personal TestFlight versus public App Store and exact release date.

Source completion is distinct from verified behavior. Local Linux cannot run Xcode. Hosted macOS unit tests and simulator SDK compilation are available; simulator interaction and physical-device acceptance remain unverified.

## November 11 increment and next steps
- [x] Saved-draft Today summary uses displayed counts/sets/time and verified recent evidence; no inferred generation rationale.
- [ ] Rolling Upper/Lower plan with explicit completion/partial/override semantics (market direction, November 10).
- [ ] Today-only choices and proper cardio mode; preserve edited drafts.
- [ ] Review structured actual history before personalizing beyond verified in-app records.
- [ ] Approve and execute native scenarios, including saved-summary/relaunch checks in November 11 checkpoint.

## November 12 increment
- [x] Separate evidence-based next-focus advisory for recent finished upper/lower work; preserves saved draft and six-exercise defaults.
- [ ] Automatic rolling sequence and today-only overrides remain unimplemented; advisory does not advance a program.
- [ ] Native next-focus/relaunch scenarios in November 12 checkpoint await approval; no native acceptance run.

## November 13 increment
- [x] Next-workout strength focus override with preview replacement confirmation, persistence and consumption at start; usual focus preserved.
- [ ] Rolling sequence and cardio mode remain outstanding. Earlier November 12 today-only gap is now addressed as a next-workout override, not a calendar-day expiry.
- [ ] Approve/run override, cancellation, relaunch and upgrade scenarios in November 13 checkpoint.

## November 14 increment
- [x] Optional rolling Upper/Lower with persisted next slot and explicit fully-logged/matching completion rule; missed days, partial sessions and other-focus overrides do not advance.
- [x] Confirmation protects draft replacement when configuring sequence; legacy and active-state handling covered by core regressions.
- [ ] Cardio mode remains outstanding; no recovery score or inferred ride effort.
- [ ] Approve/run native sequence, partial/override, persistence and failure scenarios in November 14 checkpoint before release.

## November 15 increment
- [x] Structured Journey cardio/cycling duration and self-reported effort with unknown defaults, validation and legacy-compatible persistence.
- [ ] Today cardio-mode integration/timed session remains outstanding; structured notes do not consume strength slots or infer fatigue.
- [ ] Review/run native cardio editing, invalid-input, legacy and strength-isolation scenarios in November 15 checkpoint.

## November 16 increment
- [x] Today opens shared validated cardio/cycling editor, saves to Journey and preserves all strength/sequence state.
- [ ] Durable start/stop cardio session lifecycle remains outstanding; current entry point logs manual records.
- [ ] Approve/run Today cardio cancel/save/failure/relaunch/strength-isolation scenarios in November 16 checkpoint.

## November 17 increment
- [x] Persistent Today Cardio/Cycling timer with start/stop/review, confirmed discard, duplicate guards and strength-state preservation.
- [ ] Pause/active-time tracking remains outstanding; current timer measures wall-clock time requiring review.
- [ ] Approve/run native timer/relaunch/failure/concurrent-start scenarios in November 17 checkpoint.

## November 18 increment
- [x] Persisted cardio pause/resume excludes explicit breaks from displayed/proposed duration, including relaunch and stop while paused; no inferred exercise/completion/effort.
- [x] Legacy timer compatibility, duplicate transition guards and backward-clock protection; earlier pause gap is addressed.
- [ ] Add explicit Rest/recovery action preserving the strength queue and edited draft.
- [ ] Approve/run native pause/resume, persistence/failure, upgrade and accessibility scenarios in November 18 checkpoint. Source regressions/SDK build do not constitute native acceptance.

## November 19 increment
- [x] Explicit persistent Rest/recovery choice and Return to training preserve edited draft, strength queue and evidence; no completed activity or recovery credit inferred.
- [x] Core/UI start guards and active-session protection; existing pain/unwell remains effective after returning.
- [ ] Review structured actual history and improve evidence-backed recommendations without seeding private records publicly.
- [ ] Approve/run native recovery/return/relaunch/failure/upgrade scenarios in November 19 checkpoint alongside existing end-to-end logger scenarios.

## November 20 increment
- [x] Explicit remaining-set skip/restore preserves completed sets and the authored plan; Journey separates completed activity from the saved plan.
- [x] Synthetic partial six-movement history and pending-import regression coverage; no personal data copied into fixtures.
- [ ] Owner-vet the November 20 native history candidate (refines existing proposed cases); no native execution before approval.
- [ ] Structured lifting-history review/confirmation remains outstanding; free-text intentions must not become completed sets.

## November 21 increment
- [x] Preserve linked owner corrections omitted by keyword-only import, with source author/reply provenance and explicit message-date review guidance.
- [x] Synthetic adjacent-day/correction/unquantified/implausible-unit regression fixture; no inferred sessions or numeric progression.
- [ ] Build explicit date-scoped lifting confirmation with unknown quantities preserved; correction capture alone does not implement semantic reconciliation.
- [ ] Vet existing critical BF-T17 refinement in November 21 checkpoint before native execution. Issue #2 remains the owner; no new native case or issue.

## November 22 increment
- [x] Manual per-day lifting occurrence review with stable rows, explicit status, unresolved dates/amounts and preserved source; no automatic semantic reconciliation.
- [x] Date validation, adjacent-day correction isolation and persistence/reimport regressions; unquantified notes remain excluded from progression/recommendations.
- [ ] Explicit quantified-set confirmation and date/unit/unknown-value gates remain outstanding.
- [ ] Vet existing BF-T17 refinements in November 22 checkpoint before native execution; no native case added.

## November 23 increment
- [x] Per-set optional reps/load/unit review and explicit quantity confirmation; edits invalidate confirmation and unknowns do not become defaults.
- [x] Date/status/quantity gates, legacy/persistence regressions and planning isolation; original evidence retained.
- [ ] Apply confirmed review sets to history explicitly with deduplication, units and correction/revocation rules; confirmation alone does not change progression.
- [ ] Vet existing critical BF-T17 quantity refinements in November 23 checkpoint before native execution.

## November 24 increment
- [x] Material lifting-review edits permanently clear prior quantity confirmation; restoring original field values now requires explicit reconfirmation.
- [x] Synthetic edit/revert/persistence and unchanged-binding regressions; prior history/import coverage retained.
- [ ] Apply confirmed sets to history with units, deduplication and correction/revocation safeguards.
- [ ] Vet existing critical BF-T17 edit/revert refinement in November 24 checkpoint before native execution.

## November 25 increment
- [x] Resolved November 24 CI: 105 tests, zero failures and unsigned SDK compilation succeeded.
- [x] Actionable lifting confirmation reasons identify unresolved set/field without inventing values; shared UI/core gate and synthetic regressions.
- [ ] Apply confirmed sets to history with unit/deduplication/correction safeguards.
- [ ] Owner-vet BF-T17 field-guidance/accessibility refinement before native execution.

## November 26 increment
- [x] Explicit catalog matching for lifting review, unknown default, preserved source wording and correction-triggered invalidation; synthetic persistence/legacy/isolation regressions.
- [ ] Apply confirmed history with unit/date precision, deduplication and correction/revocation safeguards.
- [ ] Vet BF-T17 catalog matching/clear/correction/accessibility refinement before native execution.

## November 27 increment
- [x] Explicit opted-in reviewed lifting familiarity influences new suggestions within existing movement groups; pending/advice/unknown records excluded, corrections revoke use, saved drafts preserved.
- [x] Synthetic persistence, isolation, gating, revocation and duplicate-name influence regressions.
- [ ] Numeric history application remains gated on unit/date precision and source-conflict reconciliation; familiarity does not prescribe loads or infer recovery timing.
- [ ] Vet BF-T17 familiarity opt-in/revocation/reset refinement before native execution.

## December 2 increment
- [x] Sequential parsed JSON-part regression with interleaved review/persistence, duplicate identity, distinct source dates and no activity inference.
- [x] Import guidance now names numbered JSON parts, one-at-a-time selection, 50 MB per-file limit and no ZIP support.
- [ ] Owner-vet existing BF-T17 picker/reopen refinement; no native execution or priority change.
- [ ] Continue source-conflict reconciliation and unit/date-safe numeric history application.

## December 3 increment
- [x] Import result distinguishes changed source evidence among skipped duplicate identities while preserving saved evidence, edits and approval.
- [x] Synthetic source-field, review-only, same-batch and legacy duplicate regressions; sequential numbered-export coverage retained.
- [ ] Add explicit source-variant review/resolution; incoming differences are currently disclosed but not retained or applied.
- [ ] Unit/date-safe numeric history application and owner-vetted BF-T17 native acceptance remain outstanding.

## December 4 increment
- [x] Enforce existing JSON per-file size limit during reading, before parsing/state updates; close streams and preserve history on rejection.
- [x] Synthetic byte-boundary, multi-chunk, import isolation/retry and empty/missing-file regressions.
- [ ] BF-T17 native picker/size/reopen refinement remains pending owner vetting; source-variant resolution and numeric history remain outstanding.

## December 5 increment
- [x] Retain and deduplicate alternative raw import sources separately; expose read-only comparison without applying them to activity or planning.
- [x] Persistence, planning isolation, legacy/review and deletion-cleanup regressions; existing source-difference coverage updated.
- [ ] Explicit conflict-resolution status/application and numeric history remain outstanding; BF-T17 comparison/reopen/deletion refinement awaits owner vetting.

## December 6 increment
- [x] Explicit keep-saved-record comparison decisions, saved/cancelled with review; reopen supported, repeated evidence preserves decisions and new evidence remains undecided.
- [x] Synthetic persistence/reimport/isolation, missing/deleted guards and legacy variant regressions.
- [ ] Alternative application/revocation and numeric history remain outstanding; BF-T17 decision/save/cancel/reopen refinement awaits vetting.

## December 7 increment
- [x] Index alternative raw identities once per import batch; avoid repeated full scans while preserving decisions, unknown provenance and saved order.
- [x] Synthetic 1,000-record/3,000-record mixed reimport and provenance identity regressions.
- [ ] Alternative application/revocation, numeric history and approved native acceptance remain outstanding.

## December 8 increment
- [x] Show original message date separately from editable record/workout dates; identify exact source-field differences for each alternative.
- [x] Synthetic original-vs-review, missing provenance, identity and persistence regressions.
- [ ] Alternative application/revocation, numeric history and native BF-T17 comparison acceptance remain outstanding.

## December 9 increment
- [x] Ineligible parent review saves revoke dormant quantity confirmations and familiarity opt-ins; reapproval requires explicit reconfirmation/opt-in.
- [x] Shared eligibility gate, UI explanation and synthetic revocation/persistence/isolation regressions.
- [ ] Alternative application/revocation, numeric history and approved BF-T17 native acceptance remain outstanding.

## December 10 increment
- [x] Read-only confirmed lifting evidence in workout logger, latest explicit day, separate records/source and original units; no load prescription or log mutation.
- [x] Synthetic date/unit/gate/persistence/revocation/isolation coverage; existing numbered-part coverage retained.
- [ ] Alternative application, numeric progression and BF-T17 native acceptance remain outstanding.

## December 11 increment
- [x] Direct full-record review from logger evidence, resolving original identity and retaining undisplayed occurrences; existing Save/Cancel/error path reused.
- [x] Synthetic full-record persistence/session-isolation and stale/deleted/identity guard coverage.
- [ ] Alternative application, numeric progression and approved native acceptance remain outstanding.

## December 12 increment
- [x] Guard active substitution at mutation time by exercise identity and completion/skip state; avoid stale index replacement.
- [x] Synthetic reordered/stale/persistence/state-isolation regressions; existing BF-T10 native refinement awaits approval.
- [ ] Alternative import application, numeric progression and approved native acceptance remain outstanding.

## December 13 increment
- [x] Identity-based idempotent set completion/undo with current skip/input validation and stable repeated-completion rest deadline.
- [x] Synthetic persistence/reorder/stale-action/invalid-input/isolation regressions; BF-T08/BF-T09 native refinements await approval.
- [ ] Identity-safe numeric edits, alternative import application, progression and approved native acceptance remain outstanding.

## December 14 increment
- [x] Identity-safe reps/weight writes with finite/bounds/skip validation and atomic rejection; completed-set corrections preserved.
- [x] Synthetic reordered/persistence/stale/invalid/skip/isolation regressions; BF-T06/BF-T07 native refinements await approval.
- [ ] Alternative import application, progression and approved native acceptance remain outstanding.

## December 15 increment
- [x] Verified December 14 candidate: 147 unit tests passed and unsigned simulator SDK compilation succeeded; native acceptance still unrun.
- [x] Guard Add set/Add exercise by displayed workout identity and current exercise/skip state; preserve custom movements and pending-only additions.
- [x] Synthetic reorder/disk-reload/skip/replacement/removal/next-session regressions; existing native scenario refinements await owner vetting.
- [ ] Alternative import application, progression and approved native acceptance remain outstanding.

## December 16 increment
- [x] Bind finish confirmation to the displayed workout; stale/repeated confirmation cannot save a later session.
- [x] Synthetic partial-plan/reload/repeated/next-session regressions; BF-T11 refinement awaits owner vetting.
- [ ] Alternative import application, progression and approved native acceptance remain outstanding.

## December 17 increment
- [x] Verified December 16 candidate: 152 tests and unsigned simulator SDK compilation passed.
- [x] Journey filter and status distinguish pending source comparisons from completed keep-saved decisions; existing regression extended for new/reopened/orphan alternatives.
- [ ] Alternative application/revocation, progression and owner-vetted BF-T17 native acceptance remain outstanding.

## December 18 increment
- [x] Previous logged sets display their actual latest completion timestamp and explicit reference-only wording; existing evidence selection reused.
- [ ] Owner-vet BF-T14 timestamp/locale/reopen and BF-T20 readability refinement; alternative application/revocation and guarded progression remain outstanding.

## December 19 validation recovery
- [x] Resolved cancelled December 18 job by retrying the existing workflow: 152 tests passed, zero failures/skips; unsigned simulator SDK compilation succeeded.
- [x] Saved validation evidence and checkpoint; no app-code fix needed or feature change introduced.
- [ ] Native approval/execution, alternative application/revocation and guarded progression remain outstanding.

## December 20 increment
- [x] Zero-rep correction of an active completed set now undoes completion/rest; positive edits require fresh completion, zero load remains valid.
- [x] Synthetic reload/partial-history/skip/restore/invalid-edit regressions; existing BF-T06/BF-T08 refinement awaits vetting.
- [ ] Alternative-source application/revocation, guarded progression and approved native acceptance remain outstanding.

## December 21 increment
- [x] Corrected review text revokes lifting quantity confirmation/familiarity while preserving entered rows and original evidence; save/reopen required before fresh confirmation.
- [x] Synthetic correction/reload/revert/unknown-quantity/isolation regressions; record-date edits and keep-saved comparisons retain unchanged confirmations.
- [ ] Existing BF-T17 correction refinement awaits owner vetting; alternative-source application, numeric progression and native acceptance remain outstanding.

## December 22 increment
- [x] Verified December 21 final CI: 156 tests passed and unsigned simulator SDK compilation succeeded.
- [x] Rest Skip now checks displayed workout/deadline; synthetic reload/repeat/newer-timer/session-isolation coverage added.
- [ ] BF-T09 refinement awaits vetting; alternative-source application, numeric progression and native acceptance remain outstanding.

## December 23 validation recovery
- [x] Retried cancelled December 22 job: direct logs confirm 158 tests passed, zero failures/skips and unsigned simulator SDK BUILD SUCCEEDED.
- [x] Saved validation evidence; no app-code fix or duplicate feature/test needed.
- [ ] Alternative-source application, guarded progression and approved native acceptance remain outstanding.

## December 24 increment
- [x] Shared cycling evidence gate excludes imported non-owner author roles from generated and saved Today explanations; preserves legacy/manual records and existing date/review gates.
- [x] Synthetic author/persistence/unknown-quantity/draft-isolation regression; BF-T17 refinement saved pending owner vetting.
- [ ] Final CI, alternative-source application, guarded progression and approved native acceptance remain outstanding.

## December 25 increment
- [x] Verified December 24 baseline: 159 tests passed and unsigned SDK compilation succeeded.
- [x] Today exposes reviewed cycling source records with date/known quantities and full-record correction/revocation; synthetic ordering/persistence/gating/isolation coverage added.
- [ ] Existing BF-T15/BF-T17/BF-T20 refinement awaits vetting; alternative-source application, progression and native acceptance remain outstanding.

## December 26 increment
- [x] Verified December 25 baseline: 161 tests passed and unsigned SDK compilation succeeded.
- [x] Coach Today response uses the authored draft/shared explanation and respects recovery, active sessions and pain readiness; two synthetic regression methods added.
- [ ] Final CI and existing BF-T18/BF-T05 refinement pending; alternative-source application, guarded progression and approved native acceptance remain outstanding.

## December 27 increment
- [x] Confirmed December 26 source and recorded 163-test/SDK-build baseline.
- [x] Coach progress counts only completed activity within valid finished-session bounds, retaining partial completion and excluding planned/active/imported activity; two synthetic regressions added.
- [ ] Final CI and existing BF-T18 refinement pending owner vetting; alternative-source application, guarded progression and native acceptance remain outstanding.

## December 28 validation recovery
- [x] Recovered cancelled December 27 CI: direct retry logs confirm 165 tests passed, zero failures and unsigned simulator SDK BUILD SUCCEEDED on unchanged app/test source.
- [x] Saved exact commit/tree/job evidence; original pre-execution cancellation retained. No duplicate feature or fixture added.
- [ ] Existing BF-T18 refinement still awaits owner vetting; alternative-source application, guarded progression and native acceptance remain outstanding.

## December 29 increment
- [x] Explicit matching user-authored alternative text adoption into review draft, with fresh approval/quantity review and preserved original evidence; two synthetic regressions added.
- [ ] Final CI and existing BF-T17 refinement pending; broader source-selection provenance, guarded progression and approved native acceptance remain outstanding.

## December 30 increment
- [x] Selected alternative text provenance retained and displayed separately from original evidence; synthetic edit/reload/reimport/second-selection/legacy coverage added.
- [ ] Final CI, guarded progression and owner-approved native acceptance remain outstanding; existing BF-T17 provenance refinement awaits vetting.

## December 31 validation closure
- [x] Direct final-version CI logs confirm 168 tests passed, zero failures and unsigned simulator SDK BUILD SUCCEEDED for combined import adoption/provenance work.
- [x] Saved commit/tree/job evidence and January release gates; no additional app changes or duplicate tests needed.
- [ ] Guarded progression and owner-approved native acceptance remain outstanding; all 20 native proposals are unexecuted and awaiting vetting.

## January 1 increment
- [x] Previous-performance reference excludes invalid/nonfinite quantities and dates without changing saved history/drafts; two synthetic regressions added.
- [ ] Final CI, guarded progression and approved native acceptance remain outstanding; existing BF-T14 refinement awaits owner vetting.
