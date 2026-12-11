# Brief beach1d: the incoming wave stops being a line (swash test, 2 m camera)

Size: Design (a fix to the latest version; the director's "ok", 2026-12-11)
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, from its tip 865e3b0. Commit and push only there.

## Why
The director on beach1c's clips: "rest looks good but the water wave coming in looks like a line in both sizes".
Everything else is approved: keep it as it is (`look`: change the least that fixes it). The camera is now **2 m**
(the director's "ok" to the manager's recommendation; the crabs need it).

The manager's diagnosis:
1. Each wave is fed in along the whole top edge at once, straight and in phase, and a shallow-water bore straightens
   as it travels, so every wave arrives parallel to the screen edge.
2. Foam is made evenly along the whole front; real white water is thick where the wave broke hard and thin or
   missing where it didn't.
3. The front band is drawn with the same few dense tiles all the way across, so even where the shape varies it
   reads as one strip.

## Do
1. **At an angle, in pieces.** Each wave comes in a little skewed (about 5 to 20 degrees, each its own, either way)
   with its height varying along its length, so some stretches break into foam and some arrive as dark, unbroken
   water. The front peels along the shore instead of arriving all at once. Do it in the sim (the inflow's phase and
   height along the edge, and the bottom if it helps), not by drawing.
2. **Foam by how hard it breaks.** Foam is made where the bore is steep or breaking (from the sim: the height
   gradient or energy loss at the front), so it comes in ragged clumps and plumes ahead of the front, thin patches
   and gaps elsewhere, and streaks trailing behind as it rushes in.
3. **Variety in the band.** Foam density and texture vary across the front, so it reads as churning white water,
   not a strip of identical tiles.
4. **A bit slower** (the director, mid-run: "also needs to be a bit slower the waves and water receeding
   especially"): the waves coming in a bit slower, the receding water noticeably slower. "A bit" means small steps:
   start at about 0.8 x the current speed for the incoming wave and about 0.6 x for the drain (it takes about 1.6 x
   as long), by eye over realism. Do it in a way the sim still looks like water (a time scale on the water, a
   gentler slope, more friction on the backwash: your call), and expose both as URL parameters (`?wave=0.8&drain=0.6`)
   so the director can try other values without a rebuild.
5. Everything else unchanged: the run-up, stop, drain and lace, the glow, the pointer, the smoothing (no cell jumps
   at 60 and 30 fps), the sand.
6. A new clip at the 2 m camera, same scripted pointer, 25 to 30 s, 60 fps: `clips/swash-camera2-v2.mp4`. Keep the
   old clip for comparison.

## Checks
- Look at the new clip frame by frame through at least three arriving waves and say how each front arrives (angle,
  broken stretches, foam). Stills at viewing size and in greyscale.
- The smoothness measure from beach1c at 60 and 30 fps; frame time at 2560 x 1440; cells changing per frame.

## Rules
Only `Tools/beach-sketch/swash-test.html`, the new clip and `reports/beach1d.md`. No app code. Don't launch the app
or touch the wallpaper, ~/Applications or the app's defaults. No local paths, names or emails in files or commits.

## Output and done when
Commit and push on `beach-sketch`; end with `report in: beach1d, <status>, beach-sketch @ <hash>`.
