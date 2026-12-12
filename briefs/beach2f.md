# Brief beach2f: the crab's life, step 1 (the mind and the water reaching the crab)

Size: Design (plan approved: `docs/plans/2026-12-12-crab-life.md`, the director's "ok" 2026-12-12)
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, from its tip 98f1bde. Commit and push only there.

## Why
Until now the crab ran a script through its moves, and a puppet never looks alive. The director asked for behaviour,
life, skittishness and the crab with the water, then for a step back. The approved page is the spec. **Read it
first, all of it.** This is step 1 of its two; stop after it.

## Do (step 1 in the page's "How it's built")
1. **The mind:** the named states and the "What sets off what" table, nervousness that rises and calms, small
   startles often and big scares rarely, critter life in every state but freeze, timing from noise and the senses,
   seeded. No script drives the crab any more; the old clip script may stay as a separate test mode.
2. **The burrow:** a dark hole with a fan of thrown-out sand in the dry band, the crab going in, the eyes peeking
   out, the full burrow cycle. Check the room to back uphill at this camera and say what you found.
3. **The water reaching the crab:** depth and flow in a small window around it and a little seaward, read back
   without stalling (one frame late is fine); felt run-ups, push, tumble as the page defines it, the wet sheen.
   `swash-test.html` alone must look as it does now.
4. **The live cursor** reaches the crab on the page (today the frame ignores pointer events), as well as a scripted
   cursor for clips.
5. **Speed rule:** top 0.55 m/s, drawn peak at most 0.65; at 15 fps it steps back instead of dashing.
6. **Still frame:** a settle path that puts the crab in a resting pose.
7. **The flat middle leg** that reads as a run of 6 to 8 `-`.
8. **Lean from the foundation** (correction 2026-12-12, the director: "aslo think bloat and pref also from the
   foundation onwards"): meet the page's section 8 budgets from the first line, not as a later pass. Report each
   budget with its number: frame time and the mind's CPU time (walking, dashing, at rest; 60, 30, 15 fps), allocation
   per frame, read-back size, lines in the mind, lines in the live page against 98f1bde, what moved to the test file
   or was removed.

## Checks (the page's "How it's judged", step 1 part)
- `clips/crab-life-seedA.mp4` and `clips/crab-life-seedB.mp4`: 2 minutes each, unscripted, true size, 60 fps,
  encoded as v4; the scripted cursor crosses once near and fast and once far and slow.
- Short seeded scenes, one clip each: a wave catching it late, a tumble, the cursor rushing it, the cursor between it
  and its burrow, the full burrow cycle.
- A log per run: state changes with times, startles and scares per minute, peak drawn speed.
- The speed rule at 60 and 30 fps; frame time at 2560 x 1440 against the water alone (budget: +1 ms).
- Say for each beat of seed A's run what the crab does and whether its intent reads.

## Rules
Only `Tools/beach-sketch/` files, clips, stills and `reports/beach2f.md`. No app code. Don't launch the app or touch
the wallpaper, ~/Applications or the app's defaults. No local paths, names or emails in files or commits. Step 2 (feet
in the flow shader, wakes, prints) is not in this brief.

## Output and done when
Commit and push on `beach-sketch`; end with `report in: beach2f, <status>, beach-sketch @ <hash>`.
