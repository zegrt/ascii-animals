# Report beach2d: polish the crab's parts and its motion

Status: done with concerns
Board commit: 90a2421 (the brief `briefs/beach2d.md` with the "not linear" correction; spec:
  `docs/plans/2026-12-12-crab-fundamentals.md`)
Work commit: the commit that adds this report on `beach-sketch` (parent d17bb49)
Files changed: `Tools/beach-sketch/crab-body.html` (painter, body motion, two checks), `clips/crab-body-v3.mp4`,
  `stills/crab-body-v3-headings.png`, `crab-body-v3-poses.png` (and their `-grey` versions, as for v2),
  `stills/crab-walk-strips.png`, `stills/crab-body-v3-motion.png` (the plot for the new check), this report.
  Nothing outside the Files.
Observed before editing: `crab-body.html` at d17bb49 rendered at 0.8, 3.0, 23.2 and 26.6 to 28.8 s, plus 12 walk
  frames from 3.0 s. Every point in the manager's check showed up: the shell an even field of `:`, legs mixing
  `- _ ¯`, legs reshuffling every frame, the burst's `------` streaks, the claws rising as loose glyphs, and the
  tucked claws a row of `: : .`. Also read A4's `crab-lit.png`, and `WebPainter.swift` (`StrokeAcc.add`,
  `lineGlyph`, `drawSpider`).
Target check: headless Chrome (Metal WebGL) at 1800 x 1169 pt; clip at DPR 1, stills at DPR 2; bench at
  2560 x 1440, DPR 2. The app was not launched.

## What changed
- **Shell:** the carve now runs across the whole ramp `: ; t % S X 8 #`, driven by the dome's slope toward the
  light: `:` at the top left, `t % S` toward the back right, `X` at the back-right edge. The groove is about 2.8 steps
  darker (`8` where it falls in shade), and the rim is about 1.4 steps lighter. The tone is unchanged.
- **Legs:** each joint (hip, knee, foot) sits in one cell and keeps it until it is 0.2 of a cell past that cell's
  edge. Each segment is the straight line of cells between its two joints' cells, with one glyph from the angle of
  that line: `-`, `/`, `\` or `|`. `_` and `¯` are gone. The knee is ×0.8 and the tip keeps the glyph alone.
- **Tucked claws:** two palms in front of the shell, the big one 0.40 × 0.35 W and the small one 0.27 × 0.24 W,
  with a gap between them. They are a touch paler, and their rims are carved darker so they stand apart from the
  shell.
- **Threat claws:** bigger palms and fingers, and arms 0.068 W thick (was 0.05), so the claws are tiles from the
  start of the rise to the top.
- **Burst:** while running, the legs fold in (reach −20 %). A foot lands at most a third of a leg ahead. A planted
  foot left a third of a leg behind (half a leg when walking) steps at once, out of turn.
- **Not linear:**
  - the push toward the commanded speed builds and fades through a short lag (0.08/√acc s), so starts build and
    stops ease out;
  - a lean spring (13 rad/s, damping 0.42) carries the body a little past each stop and back;
  - the body surges with each step group and dips at the handover: ×(1 ± 0.45) at a walk, mean 1, half that when
    running;
  - turns ease in through the same kind of lag and pulse at 0.6 of the surge;
  - walking bends off the line by up to about 0.2 rad (much less when running);
  - the bob is in time with the steps.

  The script, its beats and its seed are unchanged. The crab is within 2 cm of v2's spot at 6, 22, 26 and 36 s.

## Checks
- **Planted legs' cell changes a second in the walk** (`crabClip.plantedLegs(1, 5, fps)`, 1 to 6 s; the same code
  ran on beach2c's page with the `geom`, `KIND` and `GLY` getters added):

  | | v2 | v3 |
  | --- | --- | --- |
  | 60 fps, no joint changed cell (the shimmer) | 150 | 24.8 |
  | 30 fps, no joint changed cell | 74.6 | 12.4 |
  | turns, 6 to 22 s, 60 fps, no joint changed cell | 80.1 | 22.4 |
  | 60 fps, all changes | 237 | 222 |

  - In v3, every change left with the joints still is the body's edge glyphs passing over a leg's root
    (48 removed, 65 added in 5 s), or the measure giving a cell to the neighbouring leg (28). Glyph changes: 0.
  - All changes barely drop because the body walks about 14 cells a second, so a planted leg's hip and knee must
    cross cells. They now change only then.
- **Speed and turn rate** (`crabClip.trace()`, plotted in `stills/crab-body-v3-motion.png`):
  - Walk speed, mean and spread (sd): 0.196 ± 0.055 m/s against v2's 0.199 ± 0.018. It pulses once per step
    (0.13 to 0.28). It builds in an S curve from 1.3 s, and the stop leans past and back (a 0.03 m/s rebound at
    5.6 s).
  - Turns: the rate eases from 0 and pulses with the steps (peaks about 210°/s against v2's smooth 130), then
    settles with a small reverse.
  - Burst speed: 1.43 m/s mean, against 1.45.
- **Burst legs:** hip to foot, in cells: 90th percentile 8.2 (v2 9.9), longest 9.8 (v2 11.3). At a walk: 8.5 and
  9.7. No leg in the burst is longer than at a walk.
- **cellKinds(36):** 2,160 frames, 956,192 cells:
  - 667,959 empty;
  - 119,384 tiles;
  - 83,038 bare glyphs;
  - 81,491 leg cells;
  - 4,320 eyes;
  - **0 other**.
- **Clip frame against the page's frame at 2x:**
  - Frames 197, 1398 and 1727, side by side at 2x: the glyphs and tiles look the same.
  - Over the crab's box: mean difference 1.6 levels, PSNR 40.5 to 41.3 dB.
  - Whole clip in RGB, every 10th frame: 43.2 dB on average, 41.0 at the worst frame (v2: 43.2 and 41.0).
  - Encoded as v2: x264 `-crf 12 -preset slow -tune animation -pix_fmt yuv420p`, 1800 x 1170, 60 fps, 5.3 Mbit/s,
    24 MB.
- **Frame time at 2560 x 1440, DPR 2** (median and 90th percentile in ms, two runs, v2 in brackets):
  - walk: 2.7 and 2.9 (2.7 and 2.8);
  - turns: 2.7 and 2.8 (2.7 and 2.8);
  - burst: 3.4 to 3.7 and 3.9 to 4.5 (3.5 and 3.9);
  - threat: 2.7 and 3.0 (2.7 and 3.0);
  - water alone: 2.5 and 2.7.

  The longest single frame in every stretch, for both versions, is the first frame after a jump in the script
  (40 to 180 ms).
- Looked at, at viewing size: the stills, `crab-walk-strips.png`, eight headings at rest, and the rise held at
  0.3 to 1.

## Rulings
- **The glyph comes from the line of cells, not from the true segment:** the angle is that of the two joints'
  cells. The glyph then always matches the staircase drawn and changes only when a joint changes cell. Hysteresis
  is 0.1 rad at the band edges. If wrong, a long leg near 28° can read `-` while it looks a little steep.
- **A light body edge still covers a leg.** I tried keeping the leg where the edge glyph is light (`. ' ,`).
  Changes rose from 220 to 254 a second, so I took it out.
- **The walk's surge is ±45 %,** so at the handover the body nearly stops (0.03 m/s) before the next push. This is
  the "dips between" of the brief. If it reads as stop-go, set `surgeA` to 0.3.

## Concerns
- **The groove is faint.** At most headings it reads as a deeper band in a gradient, not as a separate line.
- **The small claw in the threat stance is narrow:** two tiles wide on its palm and one on each finger, against
  the big claw's three to four.
- **Turn-rate peaks** reach about 1.6 times v2's. The director judges by eye whether the turns feel stepped or
  jerky.
- Most of what still changes on a planted leg is the hip and knee crossing cells as the body moves. That is
  correct, but the director judges it by eye in the clip.
- Seen only at camera 2, seed 7.

Suggestions: none built.
Noticed: none.
Pushed and clean: see the last line of the run (pushed to `beach-sketch`).
