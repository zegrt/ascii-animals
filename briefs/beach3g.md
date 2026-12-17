# beach3g · Crab retreats

17 Dec 2026. Director "ok go" to steps 1 and 2 of the plan after the double
check. Decide on a reachable destination first. Reassess the wave when a freeze
ends. Stay put if safe and retreat if necessary. Reassess exploration later.
Manager on WORKBOARD. Codex gpt-6.3-astra. Base beach3f @ 6dbd9b5.
Read reports/beach3f.md and handoffs/manager.md. Board commit introduces brief.

Reproduce the base. Combined scene, seeds 7 and 13, tideStart 600 and 0,
1800x1169, DPR 1, freeze=1, sense.wait=true, default warmup, no pointer or
forced visit. Step and render 2700 frames each. Manager saw 3/5/6/4 wave
freezes lead to 18 flights. Each stripY target was clipped after the diagonal
was chosen. Seed 7 high at 10.45 s, 28.4 cm across and 4 mm seaward.

Fix wave retreats in crab-mind.js. Respect the existing walking bounds and
offscreen exceptions. Avoid targeting seaward, sliding along the boundary or
looping on zero-distance escapes. Reuse existing sensing and decisions. Check
fresh evidence of danger at freeze expiry, including an approaching front
when the crab is still dry. Avoid stale resume targets, repeated freeze loops
and ignoring real contact. Keep hard pushes, bracing, sideways gait, home,
pointer and flea behaviour intact. Do not force a lower flight count.
No new drives, wandering, visuals, physics, framing or unrelated cleanup.

Repeat the four runs. Report attempted and actual displacement, freeze
outcomes, exposure and tumbles. Test a fading front, a continuing threat,
hard push and boundary cases, both heights, pointer, flea and existing
drive checks. Compare natural runs before and after at the same seed and
time. Check a longer uninterrupted 10-minute unattended run with repeat
visits and no forced calls, high to low, seed 7. Record frame timing, wave
responses, range, stalls and visits. Distinguish live from stepped results.

Deliver a short matched normal-speed old left/new right clip at original
brightness showing the crab through retreat and recovery. Include a safe
hold example if observed. Label any fixtures separately. Verify continuity,
60 fps, under 50 MB per clip. Use 6.3 Video Understanding on motion.
Files only Tools/beach-sketch/crab-mind.js, new beach3g clips under
Tools/beach-sketch/clips and reports/beach3g.md. Preserve all checks.
No separate review risk. No app, merge, private paths or push. Commit locally.
End with report in: beach3g, status, commit, changed files and clip paths.

## Correction 1 · Return after a tumble

17 Dec 2026. Director "continue your work" after proposed reuse of the existing
return behaviour. Base beach3g @ ab4073e. Preserve the current retreat changes.
The crab's visual polish is a separate pass after this fix. No drawing changes.

Reproduce the high seed 7 unattended failure. After the tumble at 62.93 s the
crab rests 9 cm below the edge. Route offscreen recovery through the existing
away and return logic. Preserve ordinary on-screen recovery, physical drift,
temporary exits and the home and pointer paths. No snapping, forced recentering,
new exploration, timer systems or movement redesign. Check boundary cases and
whether a subsequent push or interrupted return can strand it again.

Repeat the four matched checks and a full seeded 10-minute unattended high to
low simulation. Verify actual visible returns, count exits, time offscreen,
tumbles and flights. Check both heights, normal home, pointer, flea and existing
drive checks. Report stepped versus live timing. Show the natural exit, absence
and return at normal speed in one uncut clip. Verify with 6.3 Video Understanding
and check encoded continuity. Same file limits, append report, preserve prior
clips and tests. Commit locally only. Stop for director review.
