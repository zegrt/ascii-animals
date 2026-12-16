# beach3f · Habitat code cleanup

Director requested "distill deslop and debloat session with house keeping" including
"the like code itself and the mechanics of this habitat". Content, no redesign.
Manager on WORKBOARD. Builder Codex gpt-6.3-astra. Base beach3e @ fbda640.
Use the handoff's combined view. Board commit introduces this brief.

Simplify the running sketch in place. Trace crab, water, manta and drawing first.
Remove verified dead code, stale experiment commentary and redundant work. Look
for repeated logic that can share one source without changing order, state or
math. Prefer deleting over introducing layers. Include executable cleanup.
Keep public and debug entry points, standalone modes, tuning, seed streams and
checks intact. Avoid cosmetic rewrites and new dependencies.

Audit mechanics separately. In combined mode stripY asks for a retreat 10 to
17 cm from the bottom. goTo limits it to 29 cm after strand computes x. Trace
actual decisions. Check wave freezes that always lead to fleeing, whether
wandering can start during normal rest, and which apparent duplicates are
necessary (especially the manta's control water). Give concise evidence
and prioritised suggestions. Leave behavior changes for director discussion.

Files under Tools/beach-sketch limited to crab-body.html, crab-mind.js,
crab-flea.js, swash-test.html. Report in reports/beach3f.md. No media, app,
test or dependency changes. No separate review risk. Verify in Chrome against
fbda640 with matched seeded inputs including high and low, visits, no tide,
standalone crab and water, pointer and flea, deterministic water, animal and
canvas checks. Include timing, before/after sizes, test limits and any mismatches.
Revert any cleanup that cannot be verified. Commit locally only. No private paths.
End with report in: beach3f, status, commit, changed files and report path.
