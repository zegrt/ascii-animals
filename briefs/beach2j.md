# Brief beach2j: a bit of dry sand, two ways, in motion

Size: Content (the director: "show in motion", 2026-12-13)
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, from its tip d15556d. Commit and push only there.

## Why
The breaking waves are approved at 45 % (beach2i). The director: "wait i do need a bit of dry sand", "we can change
tyhe 45 a bit", and of the berm idea "might kiik wierd", then "show in motion". With the approved waves the run-up
wets everything on screen: in beach2h the wet share falls about 1 % per cm up the beach and reaches near 0 only
past about 1 m, and the screen at 45 % shows 0.71 m of beach. Two ways to get dry sand, shown side by side so the
director can judge by eye. No crab.

## Do
Keep the new water exactly as approved (d15556d): waves, breaking, flash, slope below the berm.

**A. A berm, camera at 40 %** (`?shore` about 0.78, a new option such as `?berm=1`, off by default).
- The bed only: a berm crest about 0.55 m up the beach from the still water line, the face just below it steepening
  so most run-ups stop at the berm; behind the crest a nearly flat top, sloping slightly back down, that stays dry.
- Only the biggest run-ups (about one in ten) spill a little over the crest and soak in.
- The crest's height and position wander slowly along the shore by a few cm, with soft scallops (beach cusps), so the
  line where the water stops is ragged and changes wave to wave, never a straight wall.
- Don't draw the ridge. The water stopping and the wet and dry sand show where it is. The dry sand reads as dry
  (paler than wet), and wet sand left by a spill dries back over time as today.
- Aim: a dry strip at the bottom about 20 cm deep (about 15 % of the screen).

**B. Camera only, at 25 %** (`?shore` about 0.97, the beach unchanged).

## Show
- 30 s clips of the water alone, laptop size (1800 x 1169 pt), 60 fps, seed 7, `-crf 16`, true brightness, under
  50 MB: `clips/dry-berm-40.mp4`, `clips/dry-camera-25.mp4`, and `clips/dry-side-by-side.mp4` (A left, B right,
  the same moments).
- For each, over 2 minutes at seeds 7 and 12: the wet share per screen row (as in beach2h), the depth of the band
  that is never wet and of the band wet under 5 % of the time, and the share of breaks above the top of the screen.
- For A: where run-ups end (median and the highest), and how often one spills over the crest.
- Frame time for A (median, p95) against beach2i.

## Checks
- The water above the berm (sea, breaking, flash, run-ups below the berm's face) unchanged from d15556d; without
  `?berm` the page behaves as d15556d.
- Clips at true brightness. If you can't watch them at full speed, say so; the director will.

## Rules
Only `Tools/beach-sketch/` files, clips, stills and `reports/beach2j.md`. No crab work. No app code. Don't launch the
app or touch the wallpaper, ~/Applications or the app's defaults. No local paths, names or emails.

## Output and done when
Commit and push on `beach-sketch`; end with `report in: beach2j, <status>, beach-sketch @ <hash>`.
