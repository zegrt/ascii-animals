# Brief beach2r: skittish, but curious

Size: Content (the director: "i dont want it to run away to much from the pointer but like also be curious", then "ok
go with all three" to the manager's three changes, 2026-12-14)
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, from its tip 55a905a. Commit and push only there.
Page: `docs/plans/2026-12-12-crab-life.md` on main, sections 2, 3, 4c and 4d. Read them first; this changes how the
crab meets the pointer only.

## Why
Today the crab runs too much: a pass within about 20 cm sends it home or under the sand, the pointer between it and
home makes it back off, trust needs 3 s of a dead-still pointer after 10 s without a fright, and any move over 5 pt
while beside sends it all the way home. The director wants it skittish but curious.

## Build (the three changes)
1. **Smaller flinches.** An ordinary or slow pass near it: freeze, scuttle back a few steps (about 10 to 25 cm),
   watch the pointer. Only a fast swipe straight at it sends it home or digs it in. It gets used to the pointer
   sooner (the habituation builds faster and lasts). The pointer between it and home: a freeze and a watch, not a
   retreat, unless it comes fast.
2. **Curious on its own.**
   - With the pointer around and moving gently on the beach, it turns body and eyes to watch, and now and then edges a
     little closer in stop-start dashes, stopping short (not right up to it), even when the pointer isn't still.
     Not every time; uneven.
   - When the pointer stops, it comes over sooner: about 1.5 s still (jitter under 2 pt), after about 4 s without a
     fright.
3. **Moving doesn't end it.** Beside the pointer, a move: it hops back about 20 to 40 cm, freezes and watches; if the
   pointer stops again it comes back. Only a fast move makes it bolt home.

Pick the "fast" threshold so an ordinary hand move doesn't count and a quick flick does; report it in pt/s and m/s.
Kept: waves first, the flea hunt, hunger and chill, the speed rule, the frame and the water.

## Show
Short clips, 10 to 20 s each, at 2.8 m, true brightness, with a scripted pointer (visible arrow drawn in the clip):
a slow pass near it (flinch and watch); the pointer drifting gently (it watches and edges closer); the pointer stops
(it comes beside it within a few seconds); a move while beside (hop back, watch, comes back when it stops); a fast
flick (bolts). Plus the live page with the real pointer.

## Measure
Share of time running home or dug in over the two 2-minute seeded runs with the scripted cursor, before (55a905a)
and after; time from pointer stop to beside; distance of the hop back; habituation (passes until it stops
flinching). Frame time, mind CPU and allocation against 55a905a; the mind's line count before and after (keep it
from growing much; table-driven).

## Checks
- With the pointer off and no clicks, nothing changes: the water's state hash and the seed 7 and 12 scene state
  sequences match 55a905a.
- The catch, escape, sea and full flea scenes behave as at 55a905a (the pointer is off in them).
- If you can't watch the clips at full speed, say so; the director will.

## Rules
Only `Tools/beach-sketch/` files, clips and `reports/beach2r.md`. No app code. Don't launch the app or touch the
wallpaper, ~/Applications or the app's defaults. No local paths, names or emails. Clips under 50 MB.

## Output and done when
Commit and push on `beach-sketch`; end with `report in: beach2r, <status>, beach-sketch @ <hash>`.
