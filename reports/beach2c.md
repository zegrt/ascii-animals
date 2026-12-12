# Report beach2c: the crab drawn sharp, the way the spiders are drawn

Status: done with concerns
Board commit: fd930b0 (the brief `briefs/beach2c.md`; spec: the look section of `docs/plans/2026-12-12-crab-fundamentals.md`)
Work commit: the commit that adds this report on `beach-sketch` (parent 87551b3)
Files changed: `Tools/beach-sketch/crab-body.html` (painter only), `Tools/beach-sketch/clips/crab-body-v2.mp4`,
  `Tools/beach-sketch/stills/crab-body-v2-headings.png`, `crab-body-v2-headings-grey.png`, `crab-body-v2-poses.png`,
  `crab-body-v2-poses-grey.png`, `crab-sharp-compare.png` (new), this report. `swash-test.html`, `crab.html`, the
  v1 clip and the v1 stills are unchanged.
Observed before editing: the brief, the board row, the fundamentals look section (Legs and Edges lines), the spider
  painter (`WebPainter.swift`: `drawSpider` body pass, `legLevel` and `legBlock`, `StrokeAcc.add`, `strokeGlyph`), the
  beach2b report, `crab-body.html` at 87551b3 rendered at 3.3 s and 28.8 s (coverage-faded tiles, three-frame blur),
  A4's `stills/crab-lit.png` and its painter in `crab.html` (carve ink 27, 29, 36 at full strength).
Target check: headless Chrome (Metal WebGL) at the laptop size, 1800 x 1169 pt; clip at DPR 1, stills at DPR 2 (saved
  at 144 dpi so they open at point size); bench at 2560 x 1440, DPR 2. The app was not launched.

## What changed (painter only; body, gait, headings, threat stance, brightness and the script are as at 87551b3)

- **Body cells** (shell, arms, palms, fingers, eye stalks), sampled at 12 points a cell plus the centre, as
  `drawSpider` does with 5. Each cell is one of these:
  - a solid lit tile, where the centre is covered and at least 0.6 of the cell. The glyph is carved from `: ; t %`
    by the light, in the family's carve ink at full strength, as dark as A4.
  - a bare pale glyph with no tile, where 0.1 to 0.6 is covered: `: ;` from 0.4 up, `' . ,` below, placed by where
    the cover sits in the cell. It is dimmer than a tile (0.72 to 0.9 of the level), as the spiders' edges are.
  - empty.
- **Legs:** strokes one cell wide, as the Web's legs. Each segment walks its long axis a cell at a time, and the glyph
  follows it (`/ \ | - _ ¯`, the spiders' `lineGlyph`). The glyph is a pale 153 of 255 at `?crab=1`, as pale as the
  shell's highlight (about 155); the lower leg is ×0.92. It sits on a dim tile at 0.3 of the glyph's level (the
  spiders' legBlock / legLevel is 0.34 / 1.12). Knee cells are ×0.8. The foot's cell has the glyph alone, no tile.
  The body is drawn over the legs, as the spiders' is.
- **Eyes:** one whole cell each, the cell under the eye's centre: a pale tile (the stalk) with a near-black `●`. An
  eye lowered into its groove is a dark `=`. There are no half beads.
- **No motion blur:** the painter draws the body as it is this frame. The blur, the geometry blending and the
  per-frame shape buffer are removed.
- Accents as before (an orange spot on the shell, a purple one on the big palm), as a coloured carve on a tile.
- `crabClip.cellKinds(secs)`: the check below.

## Checks

- **Every crab cell a tile, a bare glyph or empty** (`cellKinds(36)`: every cell of the crab's box in every frame
  of the 36 s clip at 60 fps, read from what the painter hands the shader). Over 2,160 frames and 921,755 cells:
  - 660,909 empty;
  - 109,165 tiles;
  - 71,235 bare glyphs;
  - 76,126 leg cells (a stroke glyph on the dim leg tile);
  - 4,320 eyes;
  - **0 other** (no partial tile, faded glyph or crossfade).
- **Clip frame against the page's frame at 2x:** they match.
  - Frames 197 (walk), 1398 (burst) and 1727 (threat) of the clip, against the PNG frames the page drew, side by
    side at 2x and at 4x: the glyphs, tile edges and carving look the same.
  - Over the crab's box the mean difference is 1.2 to 2.3 levels of 255.
  - The only visible difference: the two coloured accent glyphs are slightly soft. This is 4:2:0 colour, needed for
    the file to play in QuickTime and browsers.
  - Whole clip against the page frames: PSNR 43.2 dB on average, 41.0 at the worst frame.
  - Encode: x264 `-crf 12 -preset slow -tune animation -pix_fmt yuv420p`, 5.2 Mbit/s, 23 MB (v1 was 2.8 Mbit/s).
    `-crf 16` (3.3 Mbit/s) also matched at 4x; I took 12 for margin.
- **Smoothness, for the record** (the beach2b measure on the crab's cells; jumps and blinks a second):

  | Part of the clip | 60 fps jumps | 60 fps blinks | 30 fps jumps | 30 fps blinks |
  | --- | --- | --- | --- | --- |
  | Walk (0 to 6 s) | 381 | 43 | 361 | 97 |
  | Turns (6 to 22 s) | 226 | 32 | 205 | 61 |
  | Burst and freeze (22 to 26 s) | 337 | 147 | 272 | 95 |
  | Threat and settle (26 to 36 s) | 186 | 14 | 172 | 23 |

  - The same at 60 fps with `?hold=0` (no hysteresis, see Rulings): walk 397 / 69, turns 252 / 46, burst 352 /
    162, threat 206 / 21. A second run of that build gave walk blinks 60 against 69: the measure reads the
    luminance of the whole box, water included, so it varies a little from run to run.
  - Whole screen at 60 fps over 6 s of the walk: 380 jumps a second, flicker 0.0024, 8.0 % of cells change per
    frame.
  - These numbers are far above v1's (walk 1.5 jumps at 60 fps) by construction. A jump is a cell changing by over
    half its swing in a frame, and every sharp cell now changes whole. Nothing was blurred or faded to bring the
    numbers down.
  - Most blinks left in the walk are moving feet, a tip one cell per frame.
- **Frame time at 2560 x 1440, DPR 2** (median and 90th percentile, ms):
  - water alone: 2.4 and 2.5;
  - walking: 2.6 and 2.8 (v1 3.6 and 4.5);
  - turns: 2.6 and 2.8;
  - burst: 3.0 and 3.7 (v1 5.5 and 7.8);
  - threat: 2.7 and 2.9.

  The first frame after a jump in the script costs about 175 ms (stepping the sim to that time), as in beach2b.
- Looked at at viewing size: the stills, `crab-sharp-compare.png` (A4, v1 and v2 at the same walking moment,
  3.3 s, for v1 and v2), and 2x crops of the clip.

## Rulings

- **Hysteresis on body cells** (`?hold=0` turns it off). Without it, edge cells flipped between empty, bare glyph and
  tile every frame as the bob and the sway moved cover back and forth over a threshold. In the 60 fps walk that was
  about 60 one-frame flips a second (88 empty → bare → empty and 106 tile ↔ bare in 4 s). Now:
  - a tile stays a tile down to 0.5 cover, with the centre half covered;
  - a bare cell needs 0.68 to become a tile;
  - a bare glyph stays down to 0.06 cover and needs 0.14 to appear;
  - `:` and `.` switch at 0.32 and 0.46;
  - a tile keeps its carve glyph within 0.2 of a step.

  Each cell is still one sharp thing. Walk blinks at 60 fps went from 69 to 43, threat from 21 to 14. If wrong, the
  spiders don't do this and a hard edge lags by up to a sixth of a cell. `?hold=0` shows the difference.
- **Arms are carved by light, like the palms,** not with a line glyph. The brief puts arms with the body cells, and
  line glyphs in tiles were A4's rows of `-`.
- **The leg's dim tile uses the hook as it is:** the block's strength is 0.3 at the glyph's level. On dark sand that
  is the spiders' ratio. Over lit water a little of the water shows through the leg's tile. This keeps
  `swash-test.html` unchanged.
- **The clip is 1800 x 1170,** the page's 1169 rows padded by one black row at the bottom (H.264 needs an even
  height). No scaling, as in v1's size.

## Concerns

- **Motion now changes cells whole**, at both frame rates (see the table): walking, a cell steps from empty to glyph
  to tile. The director judges this by eye in `clips/crab-body-v2.mp4`.
  - At 30 fps the walk has 97 blinks a second. Feet and claw tips about one cell wide jump a cell per frame.
- **The burst** moves the whole crab one to two cells a frame. It is sharp, not smeared, and reads as steps.
- **Tucked claws are still subtle.** At rest they read as a row of bare `: : .` glyphs along the front edge, not as
  claws (as in v1). The raised claws in the threat stance read as tiles with edge glyphs.
- **Legs at diagonals** run one cell per row or column, so a 45° leg is a chain of cells touching at their corners
  (`\ \ \`), as the spiders' legs are. Steep legs read as dotted.
- Seen only at camera 2, seed 7.

Suggestions: none built.
Noticed: none.
Pushed and clean: see the last line of the run (pushed to `beach-sketch`).
