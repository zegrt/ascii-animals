# Brief beach2h: where the camera sits (more sea than beach)

Size: Content (the director's "ok go", 2026-12-13)
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, from its tip 4d6907f. Commit and push only there.

## Why
beach2g moved the view up the beach for a dry band; the director wants "a bit more sea than beach", no constant
hole, and: "not smaller waves or steeper beahc just move the camera". The waves, the bed and the water's look stay
exactly as approved. Only where the camera sits changes. This step is the frame only; the crab is redesigned for the
chosen frame afterwards.

## Do
Use the existing `?shore` framing (metres from the screen's bottom up to the still water line; the screen is 1.30 m
tall at camera 2). Three positions, with the still water line at about 50 %, 55 % and 60 % of the screen's height
from the top (`?shore` about 0.65, 0.585, 0.52). No crab behaviour, no sim changes.

For each position:
1. A 30 s clip of the water alone at the laptop size (1800 x 1169 pt), 60 fps, seed 7, encoded as beach2g
   (`-crf 16`): `clips/frame-50.mp4`, `frame-55.mp4`, `frame-60.mp4`.
2. **How often each band of the screen is wet,** over 2 minutes, seeds 7 and 12: the share of time each row has water
   on it, as a plot beside a still of the frame. Mark the row where the wet share drops under 10 % and under 25 %, if
   any is on screen.
3. Mark on the still: the Dock's top edge when it shows (about 70 pt above the bottom) and a crab outline at true size
   (the 15 cm crab from `crab-body.html`, legs out) in the lowest band where it could sit between waves.
4. The sea's share of the screen, averaged over the 2 minutes (always water), the swash's (sometimes wet) and the
   never-wet sand's.
One sheet with the three side by side: `stills/frame-options.png`. Also say what the open sea at the top shows over
the clip (where waves break and glow, or a dark band).

## Checks
- `swash-test.html` without `?shore` stays byte-identical.
- The water's settings, seed and waves identical across the three; only the view moves.

## Rules
Only `Tools/beach-sketch/` files, clips, stills and `reports/beach2h.md`. No app code. Don't launch the app or touch
the wallpaper, ~/Applications or the app's defaults. No local paths, names or emails.

## Output and done when
Commit and push on `beach-sketch`; end with `report in: beach2h, <status>, beach-sketch @ <hash>`.
