# Brief beach2g: a dry band, a real burrow, a busy crab

Size: Content (the director's answers on beach2f, 2026-12-12)
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, from its tip e012e86. Commit and push only there.

## Why
beach2f found that at this camera the run-up reaches the screen's bottom edge: the burrow sat on the edge, the
resting crab was cut off, and waves kept reaching the mouth (seed A hidden or peeking 42 of 120 s). Asked whether to
raise the shoreline for a dry band, the director: "yes also the hole looks like a butt and seperately the crab doesnt
just hang out". Spec: `docs/plans/2026-12-12-crab-life.md`, new section 4b, and section 8 (lean, never at the cost
of what you see).

## Do
1. **The dry band:** raise the shoreline (its existing slider/default) so the highest run-up over 4 minutes, both
   seeds, stops about 30 cm above the screen's bottom edge. The water's look is approved (beach1e); only where the
   swash sits changes. Put the burrow in the band, with room for the crab to rest fully on screen and to back up.
2. **The burrow:** one round dark opening about the crab's shell width, a lit rim on the side toward the light, a fan
   of thrown-out sand on one side only (downhill), a few sand balls. Never two lobes or symmetrical mounds; it must
   read at a glance, in greyscale, as a hole in sand.
3. **Hangs out, and is busy too** (correction 2026-12-12, the director: "i mmeant i also wanted it to hang out
   also"): hanging out is a real state, not a short pause: spells of sitting in full view at the burrow mouth or on
   the dry sand, relaxed and alive (eyes idly turning, a leg shuffle, a groom, settling lower). Between spells add
   the ghost crab's own activities to the mind's table: dig (into the burrow, out carrying sand held under the body,
   fling it on the fan, which grows a little and settles back slowly), wander the dry band, groom (claws wipe the
   eyes and mouth), feeding trips down to the wet band. Keep the reactions, nerves and budgets as built.
4. **Clips under 50 MB:** for the 2-minute runs use `-crf 16` (it matched the page at 4x in beach2c), and say the
   sizes.

## Checks
- Run-up reach per column over 4 minutes, both seeds, against the band's top. The burrow and resting crab fully on
  screen.
- Time per state per seed (as the manager measured for beach2f): hanging out in view, busy, hidden or peeking, and
  ducks from water at the mouth. Hanging out in view should be a good share (about a third); hidden much less than
  beach2f's 20 to 35 %.
- The burrow: a still at viewing size and greyscale, empty, with the crab peeking, and mid-dig.
- `clips/crab-life2-seedA.mp4`, `clips/crab-life2-seedB.mp4` (2 minutes, same seeds 7 and 12, same scripted cursor
  passes) and `clips/crab-scene-dig.mp4`. Beat by beat for seed A, as before.
- The section 8 budgets, as in beach2f.

## Rules
Only `Tools/beach-sketch/` files, clips, stills and `reports/beach2g.md`. No app code. Don't launch the app or touch
the wallpaper, ~/Applications or the app's defaults. No local paths, names or emails. Step 2 (feet in the flow
shader) is still not in this brief.

## Output and done when
Commit and push on `beach-sketch`; end with `report in: beach2g, <status>, beach-sketch @ <hash>`.
