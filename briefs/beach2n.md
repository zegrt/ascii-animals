# Brief beach2n: claws apart from the body, digging in without a pop

Size: Content (the director, 2026-12-13, after beach2m's clips)
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, from its tip 3453c7e. Commit and push only there.

## Why
The director: "its claws and bosddy need more distinction also its coming out of burrow is fine but it pops ehen it
goes it". The heave out stays as it is. Everything else from beach2m stays.

## Do
1. **Claws read as their own parts.** At viewing size the claws merge into the shell. Make each claw read apart
   from the body, the spiders' way (tiles, bare glyphs, no fades, no blur): a clear break between claw and shell
   (a dark joint or a gap of a cell), and the claw distinct in tone or glyph from the shell, so the outline reads as
   body plus two claws, not one block. Keep the claw-led outline, the size and the lit dome.
2. **Digging in without a pop.** Going in should read as sinking, never as the body vanishing between two frames.
   Over about 1.5 to 2 s: the legs work and fold in, sand glyphs cover the body from the edges inward cell by cell,
   the shell gets smaller in steps of a cell at most per few frames, until only the eyes are up. No frame where many
   body cells disappear at once. Measure it: the largest drop in drawn body cells between two frames, before and
   after.

## Show
- `stills/crab-claws.png`: the crab at rest, alert and walking, before and after, viewing size, true brightness and
  lifted x 2.5.
- Clips, true brightness, 10 to 15 s: `clips/crab2n-dig.mp4` (the same dig scene as beach2m, after) and
  `clips/crab2n-dig-side-by-side.mp4` (beach2m left, new right). One 15 s walking and feeding clip,
  `clips/crab2n-feed.mp4`, for the claws in motion.

## Checks
- The largest per-frame drop in drawn body cells while digging in, before and after.
- Frame time and the mind unchanged within noise.
- If you can't watch the clips at full speed, say so; the director will.

## Rules
Only `Tools/beach-sketch/` files, clips, stills and `reports/beach2n.md`. No app code. Don't launch the app or touch
the wallpaper, ~/Applications or the app's defaults. No local paths, names or emails.

## Output and done when
Commit and push on `beach-sketch`; end with `report in: beach2n, <status>, beach-sketch @ <hash>`.
