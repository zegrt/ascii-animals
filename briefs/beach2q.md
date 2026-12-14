# Brief beach2q: the gestures (click drops a sand flea, hold still)

Size: Content (the director: "ok", 2026-12-14, gestures next; then "take a step back" and "ko" to the sand flea)
Board commit: the commit that adds this version of the brief (main)
Branch: `beach-sketch`, from its tip 743b72f. Commit and push only there.
Page: `docs/plans/2026-12-12-crab-life.md` on main, section 4d, with 4c and sections 5 to 8. Read it whole first.

## History (why this is rewritten)
Stage 1 drew a seaweed scrap (325e2b9, then green at 743b72f). The director: "it doesnt even read as food", "like
atleast a greenish color would help", then "take a step back". A still can't show food; in the Web a click drops a
fly that reads by what it does and what the spider does to it. Ghost crabs hunt at night (sand fleas, mole crabs)
and barely eat seaweed. The seaweed is dropped. Keep the ring of glow (`uRing`) and the fixed pool; remove the scrap
looks, `?food=` and the seaweed glyphs. No more stills: this is judged in motion.

## Build
1. **Click drops a sand flea:**
   - One small glyph, about 1.5 cm, pale and sandy, never black or cyan. It lands where you click.
   - It hops in quick, erratic jumps (short arcs, a few to about 30 cm), pauses unevenly between, and flees when the
     crab gets close. On wet sand its landings stir a little glow, like the crab's feet.
   - Left alone for about 30 to 60 s, it burrows into the sand with a small puff of sand glyphs and is gone.
   - In the water it lands with the ring of glow, tumbles with the swash until it strands, then hops again. Taken out
     past the break by a drain, it's gone.
   - At most 3 fleas; a 4th click replaces the oldest.
2. **The crab hunts it:**
   - A hungry crab spots it, turns, eyes up, stalks stop-start (dash, freeze, dash), and pounces from close. It
     catches it most of the time, not always; a miss sends the flea hopping and the crab after it or giving up.
   - It eats with its claws to its mouth for a few seconds. Fleas count toward a feed; enough of them, chill time.
   - A full crab watches it (eyes and body turn) and only sometimes goes after it.
   - A flea landing right beside the crab makes it flinch first.
   - Waves still come first: it braces, retreats or digs in for a run-up as today.
3. **Hold still invites trust:**
   - The pointer still for about 3 s (jitter under 2 pt) on the beach, sand or the swash, not the open sea.
   - A crab that has been let alone edges toward it in short dashes, freezes, raises its eyes and stays beside it,
     about one to two body widths away, living its small life. A nervous crab waits until it's calm. Dug in, it heaves
     out first; at home, it comes up.
   - Move the pointer more than a few points and it bolts.
   - A flea comes before the pointer while it's hungry.
4. **Seeded scenes** in `crab-test.html`: a flea on dry sand (hungry: caught), one that escapes and burrows, one in
   the sea, one beside the crab, a full crab watching, hold still, a move while it's beside the pointer.

## Show
Short clips, 10 to 20 s each, at 2.8 m, true brightness: the hunt and catch; an escape; a flea in the sea; a full crab
watching; hold still until it's beside the pointer, then a move and the bolt. Plus the live page with the real
pointer for the director to play with; say how to open it.

## Measure
- Time from click to catch (hungry), catch share over the scenes, distance kept beside the pointer, time from move
  to bolt.
- Budgets (page section 8): frame time median and p95 against 177d040; the mind's CPU time; no new allocation per
  frame (today's 1.6 KB must not grow); the read-back stays at most 32 x 32 (sample a flea in the water inside that
  window or one texel each, asynchronous). Keep the gesture logic small and table-driven; report the mind's line
  count before and after.

## Checks
- With no click and no still pointer, nothing approved changes: the water's state hash and the seed 7 and 12 scene
  state sequences match 177d040.
- No black from the flea or the crab.
- If you can't watch the clips at full speed, say so; the director will.

## Rules
Only `Tools/beach-sketch/` files, clips and `reports/beach2q.md` (append a new section). Remove the two seaweed
stills from the branch (they stay in history). No app code. Don't launch the app or touch the wallpaper,
~/Applications or the app's defaults. No local paths, names or emails. Clips under 50 MB.

## Output and done when
Commit and push on `beach-sketch`; end with `report in: beach2q, <status>, beach-sketch @ <hash>`.
