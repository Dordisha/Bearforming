# Bearforming checkpoint — December 2, 2026

Verified Dordisha/Bearforming draft PR #6 and clean matching local/remote head e3d8cb8c393faff57570fb8d4a1646dadc8a3ee3. This is the latest source retrieved; no intervening development is assumed. Read current checkpoint, roadmap, source/import tests, PR conversation and Library market direction/native proposals. No newer native approval found. Existing issue #2 remains structured import owner.

## Bounded increment: numbered JSON export parts

Verified OpenAI's current help article on December 2: larger exports may contain numbered conversation JSON files; those may be handled separately. Source: https://help.openai.com/en/articles/9106926-transfer-exported-conversations-between-chatgpt-accounts . Bearforming's existing picker accepts a single JSON file regardless of name; extract/merge already uses conversation+message identity rather than filenames. Existing tests separately covered merge duplicates and review preservation but not sequential parsed file payloads with a review/save/reopen between them.

Added one synthetic end-to-end core regression: parse first JSON payload, stage, edit/approve the record and explicitly change its review date, persist/reload, then parse/stage second payload with a repeated identity (changed export text/date) and a distinct conversation using the same message ID. Assert one addition/one duplicate, both original source dates and workout-day text retained, prior review/approval/date preserved, new candidate still pending, no inferred lifting rows, unchanged active workout/history/draft/Today explanation. Persist/reload and reimport again: zero additions/two duplicates and identical state. Uses no personal archive or workout content.

Updated import button/help/empty/oversize copy: conversations.json or numbered conversation JSON parts, selected one at a time; existing limit <=50,000,000 bytes per file; ZIP files must be extracted first and are not supported directly. No parser or merge rewrite, no multi-file picker claim. The source timestamps are message dates; workout dates in text remain unparsed and unresolved until review.

## Validation and acceptance

Expected core suite: 114. Final diff check passed. Scripts/check.sh blocked locally because Swift/macOS/Xcode are absent on Linux. Final saved-source hosted core and unsigned SDK results will be recorded on PR #6 with exact commit/tree/run. Previous 113-test pass is historical only.

Existing BF-T17 refinement, pending owner vetting, NOT RUN interactively: select synthetic numbered JSON part one; review/edit/approve, save/reopen; select part two with one duplicate and one new record. Verify import counts, original dates/text, preserved review, pending new record and unchanged Today draft. Repeat part two and verify no extra records. Check file-picker cancellation, per-file size guidance and no ZIP selection/support. This does not change native priority or add a native case/issue; prior history/import refinements remain proposals.

Approved native cases verified: 0; native executed: 0. Interactive simulator/device unavailable; hosted unit/SDK compilation is not native acceptance. Overall acceptance requires >=95% of all approved cases and every critical case passing, with blocked/skipped disclosed and never counted as passes. January 2027 remains conditional.

Next: source-conflict reconciliation and unit/date-safe numeric history application, plus owner-approved native acceptance. Six-exercise planning/manual modes/cycling/recovery preserved. No costs, new workflow, issue, production merge/release, outreach or dashboard feed.
