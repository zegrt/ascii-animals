# Brief beach2e: four small fixes on the crab

Size: Content (small fixes; the director's "yewah fix the stuff", 2026-12-12)
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, from its tip 7d7e777. Commit and push only there.

## Why
The manager's check of beach2d (`clips/crab-body-v3.mp4`, the v3 stills and strips) left four small things. The
director: "yewah fix the stuff". Behaviour and life come in the next round; don't start them here.

## Do
Change only what fixes each; keep everything else as at 7d7e777.
1. **Burst:** a trailing leg still streaks into a long run of `-` for a few frames (v3 strip, 23.07 to 23.08 s). No
   leg in the burst should be longer on screen than at a walk at any frame.
2. **Front edge:** between the eyes and the tucked claws the front reads as a loose band of bare `. ' , :`. Make the
   front read as one clean edge: the shell's rim, the two claws and the eyes, with no scatter between them.
3. **Raised arms** in the rise and the threat stance read dotted (loose bare glyphs along the arm). They should read
   as solid limbs from the shell to the claw.
5. **The dash is too fast to read** (correction 2026-12-12, the director: "also its fast motion in v3 was not
   readable like too fast"). At 1.43 m/s the crab crosses about 1.6 cells a frame. Slow the burst's top speed to
   about 0.5 to 0.7 m/s (under a cell a frame at 60 fps) and stretch it in time so it covers about the same
   distance; keep the ease in, the skid and the dead stop. It should still read as a dash, clearly faster than the
   walk, with the legs visibly cycling. Report the speed you chose.
4. **Shell's back right** runs too dark (`S X` and `8` in the groove). Keep the shading, lift the darkest end so the
   shell stays pale like the photos; the groove stays visible.

## Checks
- The burst: the longest leg on screen per frame, walk against burst, v3 against v4.
- The burst's top speed and cells crossed per frame, v3 against v4, and a 12-frame strip of the dash, v3 above v4.
- Stills at viewing size, v3 beside v4: walking, the threat stance, and the front edge at 0°, 90° and 225°.
- `cellKinds`: 0 other. A clip frame against the page's at 2x. Frame time at 2560 x 1440.

## Output
Clip `clips/crab-body-v4.mp4` (same script and seed, encoded as v3), `stills/crab-body-v4-poses.png`,
`stills/crab-v3-v4-compare.png`, `reports/beach2e.md`. Only `Tools/beach-sketch/` files and the report. No app code;
don't launch the app or touch the wallpaper, ~/Applications or the app's defaults. No local paths, names or emails.
Commit and push on `beach-sketch`; end with `report in: beach2e, <status>, beach-sketch @ <hash>`.
