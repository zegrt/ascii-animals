# Brief beach1e: the backwash shows again, every wave shows coming in (swash test, 2 m camera)

Size: Design (a fix to the latest version; the director's "ok", 2026-12-11)
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, from its tip 0664271. Commit and push only there.

## Why
The director on beach1d: "mm the backwash isnt visible now". Then "ok" to the manager's two fixes below (one brief,
the whole wave from arrival to drain). The angle, the pieces, the foam by breaking and the slower pace stay: change
the least that fixes it.

The manager's diagnosis:
1. **Backwash.** beach1d made the run-up's front foam only where foam already is (`churn`), so the run-up carries
   almost none to the top and the drain has nothing bright to pull back. And the drain is now about 0.6 x as fast,
   so most of it sits under the glow's speed threshold (`spd - 0.1`): its glow roughly halved. The drain still
   happens, dark on dark.
2. **Incoming edge.** Before the foam reaches it, the front of the sheet running up the sand is one clean slanted
   edge, so it can still read as a ruled line. A wave that doesn't break makes no foam and arrives nearly invisible.

## Do
1. **Lace that slides back.** Foam that reaches the top of the run-up stays on the thin film instead of fading where
   it stops, and the drain pulls it back down in streaks and holes (the lace), thinning as it goes.
2. **Glow at the slower pace.** Scale the glow's speed threshold (and gain if needed) with the drain setting, so the
   draining film lights up about as much as it did at beach1c's speed. It should still be quieter than the arriving
   wave.
3. **A wet sheen.** Sand the water just left stays slightly lighter and darkens as it drains, over a few seconds, so
   you can see where the water was after it's gone. Subtle: one or two ramp steps, never brighter than thin foam.
4. **A ragged edge.** The edge of the sheet running up the sand runs ahead in tongues where the sand is lower and
   lags where it's higher, changing as it moves; still one wave. Do it in the sim (small variation in the bottom
   along the shore, slowly drifting, or the inflow), not by drawing.
5. **A faint glow on every wave.** Unbroken water glows dimly along its front as it moves over the sand (stirred
   plankton), so every wave shows coming in. Broken stretches stay the bright ones.
6. Everything else unchanged: the angle and peel, the foam by breaking, `?wave` and `?drain`, the pointer, the
   smoothing (no cell jumps at 60 and 30 fps), the sand.
7. A new clip at the 2 m camera, 25 to 30 s, 60 fps: `clips/swash-camera2-v3.mp4`. This time move the scripted
   pointer through an arriving sheet, not a film. Keep the old clips.

## Checks
- Frame by frame through at least three full waves: how each arrives (edge, glow on unbroken stretches) and how
  each drains (lace, glow, sheen). Stills at viewing size and in greyscale, including one mid-drain next to the same
  moment in v2.
- The smoothness measure at 60 and 30 fps; frame time at 2560 x 1440; cells changing per frame.

## Rules
Only `Tools/beach-sketch/swash-test.html`, the new clip and `reports/beach1e.md`. No app code. Don't launch the app
or touch the wallpaper, ~/Applications or the app's defaults. No local paths, names or emails in files or commits.

## Output and done when
Commit and push on `beach-sketch`; end with `report in: beach1e, <status>, beach-sketch @ <hash>`.
