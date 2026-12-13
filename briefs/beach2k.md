# Brief beach2k: dry sand by the camera, the crab the same size on screen

Size: Content (the director: "ok but crab should stay the same sizer", 2026-12-13)
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, from its tip 1464977. Commit and push only there.

## Why
The director needs "a bit of dry sand", with the sea and the breaking waves in view; the berm "doresnt look good".
At camera 2 the screen is 1.3 m tall, and the sea with its breaks (about 0.5 m), the full run-ups (about 1 m) and a
dry strip (about 0.2 m) need about 1.7 m. Two camera options, in motion, with the crab sitting on the dry sand so its
size can be judged. The director: the crab stays the same size on screen. In option 1 that makes it bigger in the
world (a shell of about 20 cm instead of 15), so the waves look a little smaller next to it. That is the director's
call; keep it.

## Do
The water and the beach exactly as approved (d15556d): waves, breaking, flash, slope, run-ups. No berm (`?berm`
stays off).

**1. Zoom out** (a new camera option, for example `?camera=2.7`, the screen's width in metres). Choose the width
between about 2.5 and 2.8 m and the framing so that, at the laptop size:
- a strip at the bottom about 20 cm deep is wet under 5 % of the time and reads dry most of the time;
- 5 % or fewer of the breaks happen above the screen;
- the sea (always water) stays at least a third of the screen.
Everything in the water scales with the camera as it does between cameras 2 and 5 today. The app's cells stay the
same size in points.

**2. Camera toward the beach** at camera 2: the still water line about 20 % from the top (`?shore` about 1.04).

**The crab in both:** the 15 cm crab from `crab-body.html` at its current size in points (in option 1 scaled up in
the world to match), sitting on the dry strip in its hang-out state, facing the sea. No walking, no new behaviour.
If it can't stay put without new code, a still rest pose is fine.

## Show
- 30 s clips, laptop size (1800 x 1169 pt), 60 fps, seed 7, warm-up as beach2j, `-crf 16`, true brightness, under
  50 MB: `clips/dry-zoom.mp4`, `clips/dry-shore-20.mp4`, `clips/dry-zoom-side-by-side.mp4` (1 left, 2 right).
- For each, over 2 minutes at seeds 7 and 12: the wet share per row, the depth of the band wet under 5 % and under
  1 % of the time, the sea's share of the screen, and the share of breaks above the screen.
- Frame time for option 1 (median, p95) against beach2i.

## Checks
- Without the new camera option the page behaves as 1464977.
- The crab measures the same in points in both clips as in beach2g's clips.
- If you can't watch the clips at full speed, say so; the director will.

## Rules
Only `Tools/beach-sketch/` files, clips, stills and `reports/beach2k.md`. No new crab behaviour. No app code. Don't
launch the app or touch the wallpaper, ~/Applications or the app's defaults. No local paths, names or emails.

## Output and done when
Commit and push on `beach-sketch`; end with `report in: beach2k, <status>, beach-sketch @ <hash>`.
