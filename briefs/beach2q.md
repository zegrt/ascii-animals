# Brief beach2q: the gestures (click offers food, hold still)

Size: Content (the director: "ok", 2026-12-14, to the manager's recommendation: gestures next)
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, from its tip 177d040. Commit and push only there.
Page: `docs/plans/2026-12-12-crab-life.md` on main, section 4d (new), with 4c and sections 5 to 8. Read it whole
first. The concept's words: "The gestures" in `docs/plans/2026-12-11-black-beach.md`.

## Why
The crab and the water are approved. The pointer only stirs the water and startles the crab. The family's gesture
language says a click offers something and holding still invites trust. This adds both for the one crab.

## Stage 1: a still, then stop
`stills/crab-food.png` at the approved framing (2.8 m), true brightness and lifted x 2.5:
- the scrap on dry sand, on wet sand, and in the water with its ring of glow (two moments of the ring);
- the crab picking at a scrap;
- the crab beside a still pointer, eyes up (draw a cursor marker in the still only, for reference).
The scrap in two looks side by side, for the director to pick: dark seaweed (olive brown, a few curled glyphs) and a
paler kelp tone. Neither may be black; both must read on the black sand without looking like the glow.
Commit, push, `report in: beach2q, stills, beach-sketch @ <hash>`, and wait for the director.

## Stage 2 (after the director has picked)
1. **Click offers food:**
   - On sand it stays. On wet sand a run-up can carry it and leave it where the water drops it.
   - In the water it lands with a ring of glow, moves with the flow, comes in with the waves and strands. Taken out
     past the break by a drain, it sinks and is gone.
   - The crab comes for it stop-start and cautious (dash, freeze, eyes up, dash), picks at it, and carries a piece
     off (home or dug in), then comes back until it's gone, about two or three pieces.
   - A hungry crab comes within a few seconds. A full one notices (eyes up, turns) and comes in its own time, within
     about 30 s. Eating counts as a feed, so chill time follows.
   - A click within about 30 cm of the crab startles it first; it comes back once calm.
   - At most 3 scraps; a 4th click replaces the oldest. An untouched scrap fades after about 2 minutes.
   - Waves still come first: it braces, retreats or digs in for a run-up as today.
2. **Hold still invites trust:**
   - The pointer still for about 3 s (jitter under 2 pt) on the beach, sand or the swash, not the open sea.
   - A crab that has been let alone edges toward it in short dashes, freezes, raises its eyes and stays beside it,
     about one to two body widths away, living its small life (eyes, picking, legs shifting). A nervous crab waits
     until it's calm. Dug in, it heaves out first; at home, it comes up.
   - Move the pointer more than a few points and it bolts.
   - Food on the beach comes before the pointer while it's hungry.
3. **Seeded scenes** in `crab-test.html` for each: click on dry sand (hungry, full), click in a run-up, click in the
   sea, click next to the crab, hold still, move while it's beside the pointer.
4. **Show:** short clips, 10 to 20 s each, at 2.8 m, true brightness: food on sand (from click to carrying a piece
   off), food carried in by the water, a click next to the crab, hold still until it's beside the pointer, then a
   move and the bolt. The live page with the real pointer, for the director to play with; say how to open it.
5. **Logs:** time from click to arrival (hungry, full), distance kept beside the pointer, time from move to bolt.
6. **Budgets (page section 8):** frame time median and p95 against beach2p; the mind's CPU time; no new allocation
   per frame from the gestures (today's 1.6 KB must not grow); the read-back stays at most 32 x 32 (sample a scrap
   inside that window or one texel each, asynchronous). Keep the gesture logic small and table-driven; report the
   mind's line count before and after.

## Checks
- Nothing approved changes when there's no click or still pointer: with the pointer off, the water's state hash and
  the seed 7 and 12 scene state sequences match 177d040.
- No black from the scrap or the crab; nothing it leaves stays past about 30 s, except a scrap still lying there.
- If you can't watch the clips at full speed, say so; the director will.

## Rules
Only `Tools/beach-sketch/` files, clips, stills and `reports/beach2q.md`. No app code. Don't launch the app or touch
the wallpaper, ~/Applications or the app's defaults. No local paths, names or emails. Clips under 50 MB.

## Output and done when
Stage 1: `report in: beach2q, stills, beach-sketch @ <hash>`. Stage 2: commit and push on `beach-sketch`; end with
`report in: beach2q, <status>, beach-sketch @ <hash>`.

## Correction 1: green (the director, 2026-12-14)
The director, on the still: "it doesnt even read as food", then "like atleast a greenish color would help". Redo
`stills/crab-food.png` with the scrap green: two greens side by side, a deep sea green and a brighter leaf green,
both clearly green, never cyan or blue-green so they don't read as the glow. Same shapes and tiles as 325e2b9. Add
one more column: the brighter green as a longer ragged strand (about 15 to 20 cm, fronds, no tiles), for comparison.
Same rows, true brightness and lifted x 2.5 (lifted may be a separate sheet if it gets too wide). Commit, push,
`report in: beach2q, stills, beach-sketch @ <hash>`, and wait.
