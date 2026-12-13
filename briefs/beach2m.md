# Brief beach2m: the crab for the new frame, and the water both ways

Size: Content (the director: "oj" to the plan, and "also wher is the fuild sim crab intraction?", 2026-12-13)
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, from its tip a263c2a. Commit and push only there.
Page: `docs/plans/2026-12-12-crab-life.md` on main, section 4c (new), with sections 1 to 8. Read it whole first.

## Why
The frame is settled (2.8 m, the crab 21 cm in the world, 135 pt on screen, a mostly dry strip at the bottom). The
crab is redesigned for it: no hole on screen, home off screen below, feeding with the waves, chill time after
feeding, and the water and the crab acting on each other both ways (today the water pushes the crab, but the crab
only lights the water).

## Stage 1: a still, then stop
`stills/crab-dug-in.png` at the new framing, true brightness and lifted x 2.5:
- the crab dug in on the strip, eyes up, a little churned sand round it;
- the same spot just after it heaves out: the churned pit, drawn in sand glyphs, never black;
- a few footprints on wet sand.
Commit, push, `report in: beach2m, stills, beach-sketch @ <hash>`, and wait for the director.

## Stage 2 (after the director has seen the still)
1. **Moving-obstacle test first:** an array of feet in the flow shader, each parting the sheet like the pointer's
   finger. A short test clip of one foot dragged through a run-up film and through still water: a wake, no leaks,
   no blow-ups. Its frame time with 8 feet in water.
2. **The crab in the water:** its legs are what the water flows round (the shell isn't). Tiny wakes and sparkles
   behind feet in water; a run-up piles against its legs and parts round it; the drain leaves a short trail behind
   it; feet on wet sand stir glow and leave sparkling prints that fade in about 30 s.
3. **The life for the frame (page 4c):** home just below the bottom edge (comes and goes, in view most of the time);
   digs in to hide and heaves out, no burrow on screen; feeding follows the waves (down after a drain, back or dug in
   as a run-up comes, now and then caught and tumbled); chill time after a good feed, hunger back slowly, varying;
   hangs out about a third of the time; skittish but quiet; the pointer. Sand balls get their own glyph.
4. **Show** (the director: "in motion and showrter clips", 2026-12-13): short clips, 10 to 20 s each, at the new
   framing, true brightness: digging in and heaving out, feeding through two waves, caught and tumbled, chilling after
   a feed, the pointer, and the moving-obstacle test. One 30 s unscripted excerpt. The two 2-minute unscripted runs
   (seeds 7 and 12) are measured and logged (state log with time shares: hang out, chill, feed, dug in, home), not
   delivered as clips.
5. **Budgets (page section 8):** frame time median and p95 against beach2l, the mind's CPU time, allocation per
   frame. A budget only reachable by a visible cut is reported missed.

## Checks
- No black on screen from the crab's digging; nothing dug stays past about 30 s.
- The crab never stands still in water without the water flowing round its legs.
- If you can't watch the clips at full speed, say so; the director will.

## Rules
Only `Tools/beach-sketch/` files, clips, stills and `reports/beach2m.md`. No app code. Don't launch the app or touch
the wallpaper, ~/Applications or the app's defaults. No local paths, names or emails.

## Output and done when
Stage 1: `report in: beach2m, stills, beach-sketch @ <hash>`. Stage 2: commit and push on `beach-sketch`; end with
`report in: beach2m, <status>, beach-sketch @ <hash>`.
