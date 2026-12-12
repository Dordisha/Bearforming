# Bearforming checkpoint — December 8, 2026

Verified Dordisha/Bearforming draft PR #6 at 88d8443c081d3f49c1781a796675f5b6a74a7d8d. Scratch was stale at December 5; fetched and switched to current remote source before editing. Read latest checkpoint, backlog, parser/review implementation, PR discussion and Library market direction/native proposal. No newer owner direction or native approval found. Issue #2 continues to own structured import; earlier history/numbered-part work retained.

## Bounded increment: explain source differences before deciding

The review screen now exposes the original message timestamp separately from the editable record date, explicitly stating that it is not a confirmed workout day. Missing source dates remain unknown. Each alternative lists exactly which original evidence fields differ: message text, message date, author and reply link. Comparison ignores mutable review text/date/category/approval and keep-saved decisions. Different message identities are not compared. No source is applied, no quantities or workout dates inferred, and original evidence remains unchanged.

Three synthetic regressions cover all source-field differences despite review edits/decisions and persistence, missing-versus-known provenance including timestamp zero, and unrelated identities/state isolation. Normal six-movement sessions, manual Upper/Lower/Cardio/Push/Pull, full-body/recovery and verified cycling remain intact. This supports explicit comparison; alternative application/revocation and numeric history are still outstanding.

## Checks and acceptance

Expected final core suite: 131 tests. Final diff check passed. Local Scripts/check.sh is blocked on Linux without Swift/macOS/Xcode. Final saved-source hosted core and unsigned SDK results with exact commit/tree/run are recorded in PR #6; previous 128-test result is historical only.

Approved native scenarios found: 0; executed: 0. Existing critical BF-T17 refinement is pending owner vetting: use synthetic original and alternative messages with different source dates/authors/text/reply links; edit the record date/text and verify source differences and original timestamp remain unchanged; compare a missing source date against timestamp zero and confirm unknown is not replaced by the record date. Save/reopen and inspect labels with VoiceOver/Dynamic Type under an approved native run. No new native case, issue or priority change. Interactive simulator/device unavailable. Unit/SDK checks are not native acceptance. Overall acceptance requires >=95% of all approved cases and every critical case passing, with blocked/skipped disclosed and never counted as passes. January 2027 remains conditional.

Next: alternative application/revocation and unit/date-safe numeric history, plus owner-approved native acceptance. Parsing responsiveness and large-history memory remain limitations. No new costs, workflows, issues, merge/release, outreach or dashboard feed.
