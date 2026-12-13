# Report beach2k

Status: done with concerns
Board commit: f882d24 (brief)
Work commit: the commit that adds this report on `beach-sketch` (parent 1464977)
Files changed: `Tools/beach-sketch/swash-test.html`, `crab-body.html`, `crab-test.js`, `clips/dry-zoom.mp4`,
  `clips/dry-shore-20.mp4`, `clips/dry-zoom-side-by-side.mp4`, `clips/dry-zoom.json` (every number below, per row and
  per seed), `stills/dry-zoom-sheet.png` (all under `Tools/beach-sketch/`), and this report.
Observed before editing: 1464977. `?camera` took only 2 or 5. The crab was 15 cm at 900 pt/m, its burrow at
  x 2.45, y 2.9 m.

## What was built

- **Option 1, zoom out:** `swash-test.html?camera=2.8`. The page now takes 2.5 to 2.8 m. The view stays centred on
  the same shore (x 1.1 to 3.9 m), and by default the still water line sits 1.05 m above the bottom edge (`?shore`
  overrides). Only the metres per point change (643 pt/m): the world, the waves and the cells (13 × 18.9 pt) are the
  same code, as between cameras 2 and 5.
- **Option 2:** camera 2 with `?shore=1.04`. The still water line is 19.9 % from the top. No code change was needed.
- **The crab:** `crab-body.html?camera=2.8` makes the shell 15 × 2.8 / 2 = 21 cm in the world, so it is still 135 pt
  on screen. Everything else in the body is in shell widths and follows. Water drag, the leg stir and the burrow are
  unchanged.
- **The hold:** `crabTest.hangOut(855, 150)` (test file only) puts the crab 855 pt from the left and 150 pt up from
  the bottom, the same spot in both options. It faces the sea in its rest (hang-out) state, and nothing sets it off
  or sends it elsewhere.
  - Its rest goes on: the eyes turn, it settles lower, the legs shuffle, and it makes small turns.
  - In both clips it is in rest for all 30 s, with no startles. It ends where it started, and its drawn speed peaks
    at 0.035 m/s from the shuffles.
  - The burrow stays where it was, just below both framings. None of it is on screen: the bottom rows are
    pixel-identical to the swash test with no crab.

## Show

Over 2 minutes from the clip start (warm-up 136 s, as the clips), seeds 7 / 12. Rows are 2.93 cm (option 1) and
2.09 cm (option 2).

| | option 1 (2.8 m) | option 2 (camera 2, 20 %) |
|---|---|---|
| bottom band wet under 5 % of the time | 20.5 / 20.5 cm | 23.0 / 18.8 cm |
| wet under 1 % | 2.9 / 0 cm | 8.4 / 0 cm |
| bottom rows reading dry over half the time | 0 / 2.9 cm | 0 / 2.1 cm |
| bottom row: wet / reads dry | 0.9 % / 35 %, 1.1 % / 54 % | 0.3 % / 48 %, 1.2 % / 51 % |
| sea, always water (every cell, every sample) | 32.3 / 30.6 % of the screen | 4.8 / 4.8 % |
| sea, wet 99.9 % of the time | 33.9 / 33.9 % | 8.1 / 6.5 % |
| breaks above the screen | 0.3 / 0.2 % | 54 / 57 % |

- **From a 16 s warm-up** (the sand all dry at the start, beach2j's first window):
  - Option 1 seed 7 had bigger run-ups. Its wet-under-5 % band was 11.7 cm (seed 12: 26.4 cm). Breaks above the
    screen: 0.04 / 0.3 %.
  - Option 2: 14.6 / 25.1 cm, and breaks above the screen 55 / 38 %.
- **The wet share per row** for each option and seed is in `clips/dry-zoom.json`.
- **Clips** (seed 7, 30 s, 60 fps, 1800 × 1170, warm-up 136 s, x264 `-crf 16 -preset slow -tune animation`, BT.709):
  - `dry-zoom.mp4`: 17.2 MB;
  - `dry-shore-20.mp4`: 20.6 MB;
  - `dry-zoom-side-by-side.mp4`: 26.9 MB, 3604 × 1170, option 1 on the left, a 4 px divider, option 2 on the right,
    at the same moments.

  Every frame was stepped and rendered, then encoded once from a lossless capture. True brightness: the mp4s'
  average level is within 2 % of the capture's.
- **`stills/dry-zoom-sheet.png`:** both options at 2, 13 and 24 s, lifted × 2.5.
- **Watched:** I can't play video in real time. I looked at frames through the clips and at the sheet. Please play
  them at full speed.
- **Frame time** (Chrome headless, ANGLE Metal, Apple M5 Pro, 1800 × 1169 at DPR 2, seed 7; 3 runs of 1,200 frames,
  GPU flushed each frame, measured twice):

  | | median | p95 | max |
  |---|---|---|---|
  | option 1, 2.8 m | 2.5 to 2.6 ms | 4.3 ms | 4.6 to 4.9 ms |
  | beach2i (d15556d at 45 %) | 2.2 ms | 3.9 to 4.0 ms | 4.3 to 4.5 ms |
  | option 2 | 2.2 ms | 4.0 ms | 4.3 to 4.6 ms |

  Option 1 costs about 0.35 ms more. I didn't profile it. The likely cause is that each cell now averages about 2 ×
  as many sim texels.

## Checks run

- **Without the new camera option the page behaves as 1464977:** passed.
  - Compared, 20 s with every frame rendered: the swash test at its default, at `?shore=0.714`, at `?shore=0.97`
    (seed 12) and at `?camera=5`; the crab page (`?test=1&freeze=1`) at seed 7, and at seed 12 with a 136 s warm-up.
  - The picture's hash every second and the sim state at the end are identical to 1464977's, run twice each.
  - Without `freeze=1` two runs of the same version differ in their first second, because the live loop runs a few
    frames before a script can pause it.
- **The crab measures the same in points as in beach2g's clips:** passed.
  - Shell: 135 pt in both options, as in beach2g (0.15 m × 900 and 0.21 m × 643).
  - Still rest pose: both options paint 126 cells in a 25 × 10 box. The shell is 9 tiles wide and 8 rows tall. In
    beach2g's framing the pose paints 128 cells, 26 × 10, 9 by 8: the cells fall a little differently.
  - In the clips, measured in pixels (1 px = 1 pt): the crab's bright tiles cover 9,453 to 9,646 px, 317 to 318 px
    wide. In beach2g's `crab-life2-seedA.mp4`, hanging out at 33 to 50 s, they cover 9,170 to 9,762 px, 305 to
    331 px wide.

## Rulings

- **2.8 m, still water line 1.05 m above the bottom.** The brief's limits can't all be met between 2.5 and 2.8 (see
  Concerns). This framing meets the 20 cm band wet under 5 % and the breaks, and gets the sea closest to a third.
  - At 2.7 m (shore 1.07) the sea is 27 to 29 %. At 2.8 m with shore 1.07 the sea is 30.6 %, and the band reads dry
    a little more (bottom row 39 / 63 %).
  - Cost if wrong: one number, `ZOOM_SHORE`, and re-recording.
- **The crab is held in rest by the test file**, not with a still pose. The live rest looks more alive. It needs no
  page code: the hold replaces two of the mind's functions on the instance for the clip. Cost if wrong: re-record
  with `settle()`.
- **The crab's centre is 150 pt above the bottom**, so its hind feet just clear the bottom edge. From claws to hind
  feet it is 185 to 255 pt: 0.29 to 0.40 m at 2.8 m, 0.21 to 0.28 m at camera 2. The 20 cm strip is 132 pt (option 1)
  and 18.8 to 23 cm in option 2. So the hind legs are on the strip, the shell sits on its upper edge, and the front
  reaches into the swash.

## Concerns (for the director)

- **The strip is wet under 5 % of the time but does not read dry.**
  - Wet sand dries back over 2 to 3 minutes (the sim's τ of 120 s). A cell wetted even 1 % of the time stays dark,
    so the bottom row reads dry only 35 to 63 % of the time in either option.
  - Sand that reads dry most of the time starts about 1.03 to 1.09 m up the beach, where run-ups wet it at most 0.4 %
    of the time (`readsDryUpTheBeach` in the json).
  - For a 20 cm strip that reads dry, the screen's bottom needs to be about 1.3 m up the beach:
    - keeping the breaks (5 % or fewer above the screen) needs about 2.9 m;
    - also keeping a third of sea that is always water needs about 3.4 m.
  - With all three, the crab would be about 26 cm in the world.
- **The sea is 30.6 to 32.3 % always water**, just under a third. Counted as wet 99.9 % of the time it is 33.9 %.
- **Option 2 shows half the breaks above the screen** (54 to 57 %) and 5 to 8 % sea, as the framing implies.
- **The crab is bigger than the strip:** see the third ruling.

## Suggestions

- **suggestion:** if the director wants sand that reads dry, either widen the camera range to about 2.9 to 3.4 m or
  let the sand dry faster. Neither is built.

## Noticed

- At 2.8 m the view runs 15 cm past each end of the middle 2.5 m where the waves' angle is straight, so the skew
  starts to round off at the screen's edges. The world is unchanged; camera 5 shows all of it.
- Capture and measurement scripts are scratch tools, as in beach2h to 2j, and are not committed. Uploading PNG blobs
  failed after about 1,700 frames in headless Chrome; sending ArrayBuffers works.

Pushed and clean: yes (see the push line).
