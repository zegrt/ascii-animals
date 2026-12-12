# Brief beach2d: polish the crab's parts and its motion

Size: Content (polish on the approved body and drawing; the director's "ok" 2026-12-12)
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, from its tip d17bb49. Commit and push only there.

## Why
The director on beach2c: "mm nice good direction, ofc refinement in the behavior and life and a a poilish pass on
the underlying elemtns and the visuals", then "dbblchk then ok", then "also motion needs work". This round is the
polish of the parts and the motion of the moves the crab already has. Behaviour and life (the burrow cycle,
foraging) come next, in their own round.

The manager's double check of `clips/crab-body-v2.mp4` and the v2 stills:
- The shell is one even field of `:` tiles (`;t%` only along the back-right edge), so it reads as a block.
- Flat leg segments mix `- _ ¯` cell by cell, so they read as broken dashes.
- Walking (12 frames in a row from 3.0 s): the legs reshuffle their glyphs nearly every frame, even planted ones, so
  the legs shimmer instead of stepping.
- Burst (23 to 23.4 s): the legs stretch into long streaks of `------` behind the body.
- Rising into the threat stance: the claws come up as scattered bare glyphs before they read as claws.
- Tucked claws at rest: a row of bare `: : .` along the front edge, not two claws.

## Do
Keep the body, gait timing, headings, script, brightness and the sharp drawing (tile, bare glyph or empty; legs as
strokes on dim tiles; no blur). The spec is still `docs/plans/2026-12-12-crab-fundamentals.md`.
1. **Shell:** the carve follows the dome's light across the whole ramp (`: ; t % S X 8 #`): lit at the top left,
   shaded toward the back right, the faint groove carved as a darker band, the rim a touch lighter. Part A4's shell
   (`stills/crab-lit.png`) is the reference for range.
2. **Legs:** each segment is one stroke drawn as a stable line of cells from joint to joint, its glyph chosen by the
   segment's angle alone: a flat segment is all `-`, never mixed with `_ ¯`. Joints a little darker.
3. **Tucked claws:** two pale lumps of tiles at the front under the eyes, the big one clearly bigger, readable at
   rest at every heading.
4. **Motion of the existing moves,** judged frame by frame:
   - Walk: a planted leg's cells hold still between steps and change only when a joint moves to another cell; the
     alternating groups read as steps, not shimmer.
   - Turns: the same.
   - Burst: the legs stay close to the body and cycle fast; no long streaks.
   - Threat: the claws rise as claws (tiles with edge glyphs) all the way up.
   - **Not linear** (correction 2026-12-12, the director: "also like movement felt linera"): the body never glides at
     a constant speed or turns at a constant rate. Its speed surges with each step group and dips between; starts
     build over a step or two and stops settle with a small lean past and back; turns ease in and out; the path
     bends a little instead of running on a ruler line. Keep the script's beats and timings.
5. **Clip** `clips/crab-body-v3.mp4`, same script and seed, encoded as v2. **Stills** `stills/crab-body-v3-headings.png`,
   `crab-body-v3-poses.png`, and `stills/crab-walk-strips.png`: 12 frames in a row from 3.0 s, v2 above v3, and the
   same for the burst from 23.0 s.

## Checks
- Leg cells that change while their foot is planted, per second in the walk: v2 against v3.
- Body speed and turn rate over the walk and the turns, as a small plot, v2 against v3: v3 should pulse with the
  steps and ease at starts, stops and turns.
- Every crab cell is a tile, a bare glyph, a leg cell, an eye or empty (`cellKinds`): 0 other.
- A clip frame against the page's frame at 2x: they match.
- Frame time at 2560 x 1440.

## Rules
Only `Tools/beach-sketch/` files, the clip, the stills and `reports/beach2d.md`. No app code. Don't launch the app or
touch the wallpaper, ~/Applications or the app's defaults. No local paths, names or emails in files or commits.

## Output and done when
Commit and push on `beach-sketch`; end with `report in: beach2d, <status>, beach-sketch @ <hash>`.
