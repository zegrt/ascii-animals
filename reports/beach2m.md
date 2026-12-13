# Report beach2m

Status: stage 1 (stills) done, with concerns. Stopped for the director, as the brief says. Stage 2 not started.
Board commit: 8661133 (brief)
Work commit: the commit that adds this report on `beach-sketch` (parent a263c2a)
Files changed: `Tools/beach-sketch/crab-body.html`, `crab-mind.js` (one field), `crab-test.js`,
  `stills/crab-dug-in.png`, all under `Tools/beach-sketch/`, and this report.
Observed before editing: a263c2a. `crab-body.html` opens at 2.8 m. The crab's only way down is the burrow, now just
  below the frame: it sinks into a black hole there. Nothing marks the sand except the burrow's fan. Feet only light
  the water (`HOOK.stir`).

## What was built (stage 1)

- **Digging in where it stands:** a new `dug` amount on the body, driven by `cmd.dug`.
  - Going down takes about 1.2 s. The body gets smaller and dimmer, the legs fold in, and a foot flicks out a grain or
    two every few frames.
  - Once it is down, only the eye stalks stay up, in full light at their usual place.
  - The heave out takes about a third of a second and throws grains all round.
  - Nothing in the mind drives it yet; that is stage 2. The stills use a puppet: `crabTest.puppet`, a script in place
    of the mind's choices, for stills only.
- **Sand marks:** everything the crab does to the sand, one cell each (glyph, level, strength, birth time).
  - All marks are drawn in glyphs with no shadow, so no mark is ever black.
  - Each fades out over 30 s; at 30 s it is gone (a hard limit).
  - Water deeper than 2 mm running over a mark clears it.
  - Cells are redone 4 times a second, only in the box round live marks, and at once where a mark is made.
- **What the marks look like:**
  - **Dug in:** a low hump over the body. Its edge toward the light (top left) is churned and lit (`: ;`); the far
    edge is sparse and dim; the top is a little denser than plain sand. Sand is kicked out round it, more to the
    sides.
  - **The pit:** a shallow hollow with a loose, sparse floor. The wall facing the light (the far side, bottom right)
    is lit and dense. The near wall is in shade, sparse but never empty. A heaped rim is lit on its outer face toward
    the light, with a scatter beyond.
  - **Prints:** a foot set down on wet sand leaves one dot (`· . ,`) in the glow's colour (the sparkles' colour at
    half). It glints as the foot lands, settles to a faint glow within about 2 s, then fades with the rest. This is
    the page's "sparkling prints that fade". The colour uses a free accent slot; the shader is unchanged.
- **Knowing the sand is wet:** a per-cell time when the water last covered each cell, filled from the window the crab
  already reads back (no new GPU read). Sand covered less than 90 s ago counts as wet, matching beach2l's 96 s to
  read dry. A foot prints only there, and only once it has moved 1.2 cm from its last print.

## The still: `stills/crab-dug-in.png`

Seed 7, 2.8 m camera, 1800 × 1169 pt at 2×, warm-up 136 s, one run. Three rows (dug in at 5.9 s; 1.5 s after the
heave at 7.75 s; prints at 36.1 s). Each row has the full frame at true brightness, then a 560 × 320 pt crop at
viewing size, at true brightness and lifted × 2.5.

- **Dug in:** on the strip, 15 cm above the bottom edge. Two eyes on stalks, a lit edge of churned sand along the top
  and left, sparse sand on top.
- **After the heave:** the pit reads as a ragged oval of sand glyphs; the crab is one and a half bodies along the strip.
- **Prints:** a run-up reached the path at 26.9 s and drained by 30.6 s. The crab ran down, walked 40 cm across and
  on past. 53 prints were made, and they read as a band of faint cool dots behind it, clearly apart from the warm dry
  grain.

## Checks run

- **No black at the dig:** mean brightness per cell (0 to 255, true brightness), at the dig against plain strip sand
  in the same rows (78 cells each):

  | Frame | Dig: min / median / max | Plain sand: min / median / max |
  |---|---|---|
  | Dug in | 4.0 / 4.8 / 61 | 4.0 / 4.0 / 4.4 |
  | Pit | 4.0 / 4.6 / 9.2 | 4.0 / 4.0 / 4.4 |

  No cell at the dig is darker than plain sand.
- **Nothing stays past about 30 s:** after the scene the marks were counted every 0.5 s. All were gone at 64.1 s, about
  30 s after the last print (at about 34 s); none were left at 40 s after the prints shot.
- **Repeatable:** a second run gave byte-identical frames (dug, pit, prints).
- **The live page unscripted:** 90 s at seed 12, mind as before, rendered every other frame: no errors.
  `cellKinds(10)`: 187,481 crab cells, 0 other. The test now counts marks as their own kind (19,564 mark cells), since
  faded sand under the crab's box would otherwise count as other.
- **Target:** headless Chrome (WebGL, Metal), not the app. I looked at the frames and crops, not motion.
- **Not checked:** marks cleared by water (the code is in, but no frame shows it); frame time (that is stage 2's budget
  pass; marks cost one box redraw 4 times a second).

## Rulings

- **Prints are drawn in the glow's colour, not as pale sand:** pale sand dents read as loose grain in the first try.
  The page asks for sparkling prints. Cost if wrong: one line.
- **Wetness comes from the crab's own water window,** so it only knows sand it has seen wet: the window is 40 cm wide
  and reaches 68 cm seaward. For feeding after a drain that is the sand it walks on. Cost if wrong: stage 2 adds
  wetness to the read-back.
- **The burrow and the old mind are left as they are,** to be replaced in stage 2 (life for the frame).

## Concerns

- **The dug-in hump is faint:** at true brightness it reads mostly as two eyes and a lit edge of sand. A denser, more
  uniform hump read as a flat rectangle of glyphs, so I kept it light. Your call on how much hump.
- **The unscripted page makes a lot of prints:** 588 in 90 s with today's mind, which forages on wet sand a lot. Stage
  2's feeding rhythm will change this; I'll measure it there.

## Suggestions

None.

## Noticed

- The scratch tools are not committed, as in beach2h to 2l: the save server, the headless driver, the crop, the
  sheet and the brightness check.

Pushed and clean: yes (see the push line).
