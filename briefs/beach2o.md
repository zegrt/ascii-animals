# Brief beach2o: the claws, just a different shade

Size: Content (the director, 2026-12-13)
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, from its tip 3ef6432. Commit and push only there.

## Why
beach2n set the claws apart with the legs' dim tile and a joint opened in the shell. The director: "nope maybe just a
diff shade". The digging in from beach2n stays.

## Do
1. **Undo the claw change:** no joint, no legs' look. The claws drawn as in beach2m (carved tiles like the shell,
   the same shape, size and poses).
2. **A different shade only:** the claw cells in their own colour, different enough from the shell to read as claws
   at viewing size and true brightness, still sand and bone tones, never cyan. Make three candidates, for example a
   warmer, deeper tan; a paler cream (like a ghost crab's pale claws); a greyer bone.
3. Pick the default yourself, the one that reads best as claws at true brightness, and keep the others behind
   `?claws=` for the director.

## Show
- `stills/crab-claw-shades.png`: rest, alert and walking, beach2m and the three shades, viewing size, true brightness
  (and one lifted row only if it helps), on dry sand and over lit water.
- Then stop: `report in: beach2o, stills, beach-sketch @ <hash>`. Clips come after the director picks.

## Checks
- `?claws=0` (or whatever names beach2m's look) draws exactly beach2m's claws.
- Frame time unchanged within noise.

## Rules
Only `Tools/beach-sketch/` files, stills and `reports/beach2o.md`. No app code. Don't launch the app or touch the
wallpaper, ~/Applications or the app's defaults. No local paths, names or emails.

## Output and done when
Commit and push on `beach-sketch`; end with `report in: beach2o, stills, beach-sketch @ <hash>`.

## After the stills (the director: "bone", 2026-12-13)
Make `bone` the default (keep `tan` and `cream` behind `?claws=`). Then a short clip, 15 s, true brightness, walking
and feeding with a run-up reaching it: `clips/crab2o-bone.mp4`. Commit, push,
`report in: beach2o, <status>, beach-sketch @ <hash>`.
