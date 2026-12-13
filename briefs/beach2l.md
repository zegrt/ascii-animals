# Brief beach2l: the frame settled, sand dries slightly faster

Size: Content (the director: "ok slight faster drying tho", 2026-12-13)
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, from its tip 2c5c851. Commit and push only there.

## Why
The director chose option 1 from beach2k: the camera at 2.8 m wide, the still water line 1.05 m above the bottom,
the crab the same size on screen (21 cm in the world). The bottom strip is rarely wet but doesn't read dry, because
wet sand takes 2 to 3 minutes to dry back. The director wants it to dry "slight faster", not the 30 s proposed.

## Do
1. **The frame:** make `?camera=2.8` with its default shore the sketch's framing for the crab work: `crab-body.html`
   opens at it without parameters. `swash-test.html` keeps its own defaults.
2. **Drying:** wet sand dries back about 1.5 times faster (the sim's τ about 80 s instead of 120 s). Nothing else
   about the sand or the water changes. If a value nearby reads clearly better against the aim (the bottom strip
   reading dry most of the time), say so with numbers, but build about 80 s.

## Show
- One 30 s clip at the new framing, laptop size (1800 x 1169 pt), 60 fps, seed 7, warm-up as beach2k, `-crf 16`,
  true brightness, the crab hanging out as in beach2k: `clips/frame-final.mp4`. And
  `clips/frame-final-side-by-side.mp4`: beach2k's `dry-zoom.mp4` left, the new one right.
- Over 2 minutes at seeds 7 and 12: how much of the bottom strip reads dry over half the time, and the bottom row's
  share reading dry, against beach2k.

## Checks
- `swash-test.html` without parameters still opens at camera 2 as before; only the drying time differs.
- If you can't watch the clips at full speed, say so; the director will.

## Rules
Only `Tools/beach-sketch/` files, clips, stills and `reports/beach2l.md`. No new crab behaviour. No app code. Don't
launch the app or touch the wallpaper, ~/Applications or the app's defaults. No local paths, names or emails.

## Output and done when
Commit and push on `beach-sketch`; end with `report in: beach2l, <status>, beach-sketch @ <hash>`.
