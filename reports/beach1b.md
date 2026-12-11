# Report beach1b: water studies for the black beach sketch

Status: done with concerns (the concerns: B's backwash streaks barely read at this cell size; C's halo is a soft
fringe, not a strong change; my motion checks were screen recordings captured at about 30 fps, so the 60 fps
judgement rests on those plus the frame-by-frame measurement below, not on a 60 Hz capture)
Board commit: d9163bc (main: brief beach1b)
Commit: the last commit on `beach-sketch` (this report is in it), from d12db65

## 1. Reference

`Tools/beach-sketch/reference.md`: 12 Wikimedia Commons pages, URLs only, one line each. Nine are by day (drone
top-downs of breaking waves, swash and run-up, a backwash, surfers for scale, beach cusps at Napatree Point), three
by night (red tide and bioluminescent surf, all oblique). I found no free top-down night image; the note says so,
and I did not cite news drone films I had not watched. It ends with "What makes water read from above": foam as a
mass, the lobed rim, lace, the run-up sheet, backwash streaks, cusps, light falloff, and where it stays dark.

## 2. The base fix

- **Tint steps.** The sea, the run-up sheet and the sand are now mixed by coverage in each cell: the waterline is
  taken at each column's left and right quarter, so a cell the shore crosses gets the share of each it holds, and
  the sheet's coverage comes from how far into the cell its front has run. Wet and sheen are set the same way. A
  fixed ±0.5-level dither per cell breaks the 8-bit bands in the dark gradients. The hard rectangular steps on the
  sea and the wet band are gone in all three studies.
- **Motion by coverage.** Foam lives in a field finer than the cells (2 × 3 samples a cell); a cell shows the mean
  of its samples, so a front moving through a cell brightens it gradually instead of switching it on. Tiles and
  glyphs fade in and out; the lace glyphs crossfade into carved tiles; twinkle is a slow sine on 35 % of cells, not
  an on/off re-roll; glyphs are anchored in the world. A carved glyph can only get sparser while its tile brightens
  and holds while it fades, so the ramp glyphs don't churn frame to frame.
- `?study=0` gives the old stage 1 drawing untouched, for comparison.

## 3. The studies

One frozen moment on one 1800 × 1169 screen in Dark: seed 21, an ordinary wave (size 0.65 of a big one) breaking
at 643.9 s with the previous wave's swash still running up. The stills are taken at 644.2 s (the break) and 1.5 s
later. Each study changes one thing.

- **A, foam as mass** (`a-break.png`, `a-later.png`). Lit tiles inset 1 pt with dark carved glyphs, in the glow
  colour, brightest at the front of the bore, fraying into lace behind it. The bore's foam band is (22 + 26 × size) pt deep, ±45 % by
  noise, with a ragged back edge; the front is lobed (lobes 80–150 pt wide). The run-up rim is scalloped and runs further
  in the bays of the cusps (bays about 190 pt apart, reaching 22 pt landward). Foam fades as F/2 s plus 0.12 a
  second, so thin foam goes first and leaves a Worley lace (holes about 48 pt, threads about a cell). A break
  grows in over 0.6 s instead of appearing at once.
- **B, A plus a flow field** (`b-…`). The foam and the spark glow are carried by a velocity field: the bore's push,
  the run-up sheet's velocity (with backwash rills), and curl-noise eddies scaled by turbulence the bore leaves
  behind (decaying over 2.2 s), plus a light undertow. Advection is semi-Lagrangian with a MacCormack correction,
  clamped so it can't overshoot. In motion the foam smears seaward on the backwash and curls; in the still the
  difference from A is small (a softer, more torn lace behind the front).
- **C, A plus light falloff** (`c-…`). The bright foam throws a soft halo: two Gaussian blurs of the bright part
  (about 1 and 2.5 cells), tinting the ground and lighting sparse `·` and `:` around the foam. It reads as a fringe
  of light on the sea and wet sand around the band, strongest under the brightest front.

## 4. Smooth motion, before and after

**How measured.** `__beach.measure(fps, 20)` (in `?debug=1`) steps the sim deterministically, renders each frame,
and reads every cell's mean luminance. A **jump** is a one-frame change bigger than half of that cell's whole swing
over the 20 s (cells that never swing by 12 levels are left out), so a cell that fades in over several frames
never counts and one that switches on does. **Flicker** is the rms of the screen's total light around a 0.3 s
moving average, as a share of the mean. Seed 21, 1800 × 1169, from 43.1 s, a fresh load for each run, final code.

| | fps | jumps a second | flicker | cells that swing |
|---|---|---|---|---|
| Stage 1 (`study=0`) | 60 | 58.6 | 11.2 % | 487 |
| | 30 | 55.9 | 12.7 % | 481 |
| | 15 | 50.5 | 11.0 % | 463 |
| A | 60 | 0 | 2.5 % | 754 |
| | 30 | 0 | 3.1 % | 754 |
| | 15 | 1.8 | 2.6 % | 754 |
| B | 60 | 0 | 2.4 % | 757 |
| | 30 | 0 | 3.0 % | 757 |
| | 15 | 1.5 | 2.6 % | 755 |
| C | 60 | 0 | 2.4 % | 829 |
| | 30 | 0 | 3.0 % | 829 |
| | 15 | 0.5 | 2.5 % | 829 |

Why stage 1 felt like stop motion even at 60 fps: its jumps are almost all glyph swaps (1,167 of 1,173 at 60 fps),
not tiles. Crests moving 22–46 pt/s on 19 pt rows jump a whole row every 0.4–0.9 s, the `¯ - _` glyph
inside a row steps every 0.14–0.29 s, and the glow glyphs re-rolled 8 times a second. None of that depends on the
frame rate, which is why 60 fps didn't help. The remaining jumps at 15 fps in the studies are cells under a break
onset, where a frame is 67 ms and the foam brightens by more than half its range in one frame; at 60 and 30 fps
there are none.

## Watched

All in a Chromium preview tab and headless Chrome, panel hidden.

- **Stills** (all six, final code): at full size (3600 × 2338, the 1800 screen at 2×), full-resolution crops of the
  shore for each study, a greyscale sheet of all six (the foam stays the clear lightest area, the sand the darkest,
  C's halo shows as a soft fringe), and the sheet scaled to 390 px wide (phone-ish: the band survives as a ragged
  light line with the break visible as a brighter dash).
- **Motion**: each study recorded live for about 12 s at 60 fps then about 12 s at 15 fps (the 1800 screen fitted
  into a 1512 × 982 window, device pixel ratio 2). I looked at half-second frame sheets for the arc (break → bore →
  lobed foam reaching the sand → lace → drawn back) and at strips of consecutive frames of the foam band for
  stepping. A was recorded twice, before and after the glyph latch (before it, the ramp glyphs churned; after it,
  they settle). After the latch, nothing steps at 60 in any study; at 15 the foam updates every 67 ms but grows
  and fades by coverage, and only break onsets brighten in a single frame. The recorder captures at about 30 fps,
  so I could not see 60 fps frame to frame; the measurement covers that.
- **The rest of the screen** stays calm: the sea above the swell line and the dry sand change only by the swell
  lines drifting and the fixed, slow twinkle.

## Frame time

In-page time (`performance.now` around the sim steps and drawing, the stats line; it doesn't include the GPU's
compositing). 2560 × 1440 at device pixel ratio 2 (76 × 197 cells), 5 s each, live:

| | 60 fps | 30 fps | 15 fps (4 steps a frame) |
|---|---|---|---|
| Stage 1 | 0.9 ms (max 1.8) | | |
| A | 1.8 ms (max 2.6) | | |
| B | 3.4 ms (max 6.5) | 6.5 ms (max 9.9) | 10.9 ms (max 12.0) |

B costs about 2.4 ms a sim step at 2560 × 1440, almost all of it the flow (advecting the 2 × 3 foam field with the
MacCormack correction). At the 1800 screen it was 1.05 ms a frame at 60 and 3.1 ms at 15; C was 0.6 and 0.7 ms.
In the app this would be a compute pass, not CPU work.

## How to open it

`Tools/beach-sketch/beach.html`, served or opened from disk. The panel's first group, **Water study**, has a chip
for Stage 1 · A · B · C (default A), and `?study=0|a|b|c` sets it. To redo a still:
`?study=a&panel=0&still=1&seed=21&screen=1800x1169&defaults=1&freeze=1&warm=644.2` and add `&after=1.5` for the
later frame (`screen=` fits a fixed screen into the window, `freeze=1` pauses, `still=1` hides the panel and its
toggle, `after=` steps on that many seconds). `?debug=1` exposes `window.__beach.measure(fps, secs)`.

## Noticed

- B's backwash streaks are weak at a 13 × 19 pt cell: the rills smear the foam but rarely make a line you can read.
  They might need their own glyphs (`'` or `|` along the flow) to show.
- The glyph latch is a trade-off: it stops churn but means a tile's glyph reflects its brightest moment, so a fading
  tile keeps a sparse, bright-looking glyph until it drops below a quarter.
- The flow (B) and the halo (C) work per screen; foam doesn't cross a screen edge on a desk of several screens.
- Light theme is only lightly adapted for the studies; I judged everything in Dark.
- The swell lines out at sea are still the stage 1 dashes (now drawn by coverage across two rows). They didn't
  change in this task.
- The cusps are faint on the near-black sand; you see them mostly through where the run-up reaches.
- No top-down night reference exists in the free set; the night look is inferred from oblique bioluminescence
  photos.
- The still moment needed a natural short gap between two waves; seed 21 at 644.2 s was the first I found, by a scan.

No app code was touched, the app wasn't launched, and no web images are committed.
