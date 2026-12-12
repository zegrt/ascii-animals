# Report beach2b: the crab as one body, in motion

Status: done with concerns
Board commit: 2f68cee (the brief `briefs/beach2b.md`; spec `docs/plans/2026-12-12-crab-fundamentals.md`)
Work commit: the commit that adds this report on `beach-sketch` (parent 915923c)
Observed before editing: the brief and the spec on main; the Web's spider body and gait (`Spider.swift`: one body
  read by sim and painter, feet planted in the world, sprung heading, weight shift); `crab.html` (A to A4) as the
  record of what not to do; the swash test's hooks, smoothness measure and bench; beach-sketch at 915923c.
Checks run: the crab-only smoothness measure over the whole clip at 60 and 30 fps, by part; the swash test's own
  whole-screen measure at 60 fps; frame time at 2560 x 1440 (DPR 2); loudness against the water across the clip;
  the swash test without a host compared pixel by pixel with 915923c; the stills and clip frames looked at, at
  viewing size and in greyscale.
Target check: Chromium (the preview browser) at the director's laptop size, 1800 x 1169 pt; clip at DPR 1, stills
  at DPR 2 (saved at 144 dpi so they open at point size); bench at 2560 x 1440, DPR 2. The app was not launched.
Files changed: `Tools/beach-sketch/crab-body.html` (new), `Tools/beach-sketch/swash-test.html` (an inert hook, see
  Rulings), `Tools/beach-sketch/clips/crab-body-v1.mp4`, `Tools/beach-sketch/stills/crab-body-headings.png`,
  `crab-body-headings-grey.png`, `crab-body-poses.png`, `crab-body-poses-grey.png` (new), this report.
  `crab.html` is unchanged.

## What's built

- **One body.** `crab-body.html` holds one crab object that the script moves and the painter reads every frame:
  position, a sprung heading (the spiders' steer), body height, a rise into the threat stance, eight legs (hip, knee,
  foot) with the feet planted in the world, two arms with claws (the big one on its right), two eye stalks (eyes up
  or down, each looking on its own). 15 cm shell at the 2 m camera: about 10 cells by 5 rows, about 27 cells across
  with the legs.
- **Feet.** A foot moves only when it steps. Two alternating groups (L1 R2 L3 R4, R1 L2 R3 L4) step in lock step on
  one clock, for walking, turning and running alike. The clock quickens with speed and with how fast the outer feet
  sweep round in a turn. A foot lands ahead of its rest spot by what the body covers meanwhile, so leading legs reach
  out and pull and trailing legs fold and push. At rest, a foot left out of place is tidied, one group at a time. In
  a skid the planted feet slide and dig in. Freezing mid-step puts a raised foot straight down (0.05 s). Worst
  planted-foot error over the clip: 0.46 of a leg length.
- **Weight.** The body leans toward its planted feet (the spiders' weight shift), bobs with the gait, and sits
  low. The burst eases in over about a quarter second, skids, and stops dead.
- **The look.**
  - Shell: a rounded square a little wider at the front, lit as a dome from the top left, a faint groove bowing
    across the back, the rim a touch lighter.
  - Legs and arms: broad lit blocks as pale as the shell, darker at the joints, tapering to a point. Edge cells show
    the line glyph for that segment's angle (`- \ | /`, with `¯ - _` for where a flat line runs in the cell), so
    leg cores are plain blocks. Joints carve a little. Rows of `-` don't appear.
  - Eyes: dark beads `●` on pale stalks, drawn by how much of the bead covers each cell, so an eye between two
    cells reads as one bead crossing over.
  - Accents: an orange spot on the shell, a purple one on the big palm, none cyan.
  - The shadow: a soft patch cast down and right, moving further out as the crab rises.
  - `?crab=` sets brightness (1 is mine: the shell's highlight cell is about 150 of 255); the page also has a brightness slider (`?ui=0` hides it).
- **Threat stance.** It rises on the back legs (tilted 30°, so shorter from above, nearer the camera), and the claws
  go up and open (the big one's gap about 44°), facing the pointer. The shape follows the director's A3 claw-led
  outline.
- **Feet stir the glow.** Each landing stirs the swash test's glow and sparkles where the sand is wet. Dry sand
  stays dark.

## The clip (`clips/crab-body-v1.mp4`, 36 s, 60 fps, 1800 x 1170, true size, camera 2, seed 7)

| Clip time | What happens |
| --- | --- |
| 0 to 6 s | Walks sideways to its right at 0.2 m/s, eyes looking about. |
| 6 to 22 s | Turns through the full circle in eight 45° steps, 2 s each, holding each heading (diagonals included). Each hold has a short sideways shuffle. |
| 22 to 23 s | Stands. |
| 23 s | Bursts left: about 0.45 s of hard acceleration, a skid. |
| about 24 to 26 s | Frozen: only the eyes move (one dips and comes back). |
| 26 to 31 s | Squares up to a scripted pointer (the arrow in the clip) coming from the water side: rises into the threat stance and tracks it as it moves. |
| 31 to 36 s | Settles back, turns to face the water, a small step. |

Stills are frames from this clip (same script, drawn as the clip draws them), cropped at viewing size:
`stills/crab-body-headings.png` (0°, 45° ... 315°) and `stills/crab-body-poses.png` (walking, burst, freeze, rising,
threat, settled), each with a `-grey` copy.

## How it's judged

- **True size:** passed. The shell is 15 cm at 900 pt/m: about 135 pt, 10 cells by 5 rows on the 13 x 19 pt grid.
- **Reads as a crab at every heading at viewing size:** passed, by eye on the headings sheet. A wide pale shell,
  eight jointed legs, two eyes at the front corners. At 90° and 270° the crab is tall and narrow rather than wide,
  and that is what it is.
- **Nothing breaks up at diagonals:** passed for the walk and the held headings (45°, 135°, 225°, 315°). The shell
  stays solid, and the legs run as `/` and `\` blocks without gaps. The threat stance was only made facing about 0°
  to 33° off the water (see Concerns).
- **The legs read as limbs:** passed, by eye. They read as broad pale limbs with darker knees and pointed ends, the
  glyphs following each segment. The leading pair reaches while the trailing pair folds.
- **Motion has weight:** my judgement only; the director should watch the clip at full speed. The body stays low
  with a small bob, the feet stay planted, and turns go step by step. The burst eases in, skids and stops dead, and
  the freeze is complete.
- **No cell flicker as it moves:** passed at 60 fps; at 30 fps the walk still shows jumps (concern). Numbers are
  below. "Blinks" counts real flicker: a cell stepping one way and straight back the next frame. "Jumps" are the
  swash test's measure (a cell changing by over half its whole swing in one frame); here they mostly count fast
  limbs arriving.

  Per second, on the crab's cells only:

  | Part of the clip | 60 fps jumps | 60 fps blinks | 30 fps jumps | 30 fps blinks |
  | --- | --- | --- | --- | --- |
  | Walk (0 to 6 s) | 1.5 | 0 | 14.7 | 0 |
  | Turns (6 to 22 s) | 3.4 | 0.13 | 3.8 | 0.44 |
  | Burst and freeze (22 to 26 s) | 45.5 | 13 | 53.3 | 7.8 |
  | Threat and settle (26 to 36 s) | 6.5 | 0.1 | 12 | 0.5 |

  - Whole screen at 60 fps (the swash test's own measure, 6 s of the walk): 1 jump/s, flicker 0.0015, 8.6 % of
    cells change per frame.
  - The burst's jumps all fall in its half second, while the crab crosses one to two cells a frame.
  - The threat's jumps cluster at 26 s (turning to face the pointer and rising) and at 31 s (claws coming down).
  - Before the fixes in Rulings, the walk at 60 fps had 12.5 jumps and 4.2 blinks a second, and the whole screen had
    70.8 jumps a second.
- **Loudness against the water:** my call that it's quiet enough; the director should judge with `?crab=`.
  - The crab's brightest cell over the clip is 142 to 152 of 255; its 90th percentile is 130 to 142.
  - Arriving foam peaks at 147 to 180, so the crab sits below the brightest water.
  - Between waves the water's brightest cell is only 15 to 50, so there the crab is the brightest thing on screen.
- **Frame time at 2560 x 1440, DPR 2** (median and 90th percentile):
  - Water alone: 2.4 and 2.7 ms.
  - With the crab walking: 3.6 and 4.5 ms.
  - In the burst: 5.5 and 7.8 ms.
  - In the threat: 3.3 and 4.0 ms.

  The painter is JavaScript sampling about 1,300 cells, a sketch and not how the app would do it. The first frame
  after a jump in the script costs more (that is how the measure gets there, not playback).

## Rulings

- **The crab runs inside the swash test through a hook.** The brief allows only `Tools/beach-sketch/` files, and the
  ground must be the approved sim, so `swash-test.html` gained a hook. It does nothing without a host page:
  - a host may set a step and a draw callback;
  - three overlay textures are drawn over the cells only when a host turns them on;
  - foot stirs feed the glow and sparkle terms, behind a branch;
  - nine glyphs are added at the end of the atlas, so existing indices are unchanged.

  Checked: frame 120 of the swash test alone against 915923c. The two match except 31 of 33.7 million channel
  values in 9 cells, each off by 1 level. The cause is the wider glyph atlas rounding texture coordinates. The old
  file is deterministic run against itself.
- **Leg cores are plain lit blocks,** with line glyphs only on edge cells and carving only at joints, as the Web's
  spiders do. This answers "never rows of `-`".
- **One trot clock for all locomotion.** Stepping by distance alone left feet over a leg length behind in the
  burst and in turns.
- **Each knee always bends to its own side** (front pairs forward, back pairs back). Choosing "whichever is further
  out" flipped legs to their mirror bend from one frame to the next, a source of whole-cell jumps.
- **Soft edges and a fixed sample pattern.** Edges are soft over one sample's spacing, and the shape below shows
  through a soft edge. Blur samples sit at fixed offsets in the middles of equal slices, whatever their count.
  Thin leg tips pivoting through a cell had been popping between sample points, and the blur's centre moved when
  the sample count changed. Together these took the walk at 60 fps from 4.2 blinks a second to 0.
- **Motion blur with a three-frame shutter** (50 ms at 60 fps, 100 ms at 30 fps). At 30 fps this took the walk from
  65 jumps and 10.5 blinks a second to 14.7 and 0. It doesn't change the 60 fps clip.
- **Fingers are shaded as area, not line.** Tucked claws drawn as lines read as a row of dashes.
- **The pointer comes from the water side,** so the threat stance faces roughly up the screen, where its outline
  was approved.
- **Brightness 1** puts the shell's highlight at about 150, a step under the arriving foam.

## Concerns

- **30 fps walk: 14.7 jumps a second.** Claw tips and leg ends about a cell wide move half a cell per frame at
  30 fps, so a cell comes up and goes within three frames. Nothing blinks. A longer shutter would smear the walk.
- **The burst jumps** (45 to 53 a second during its half second), and blinks 8 to 13 a second at the same time.
  The crab moves faster than the grid can follow smoothly; it should look like a dash, but the director should
  judge.
- **The threat stance was only seen facing about 0° to 33° off the water.** At a diagonal the raised claws overlap
  the eyes and front legs and read messier. This is untested in the clip.
- **Tucked claws are subtle.** At rest they read as pale bulges at the front corners rather than clearly as claws.
- **An eye at a cell boundary** shows as two half-grey beads for a frame or two as it crosses.
- **Between waves the crab is the brightest thing on screen** (see Loudness). That may be right for a pale crab on
  a dark beach, or `?crab=0.8` may sit better.
- Seen only at camera 2, seed 7.

Suggestions: none built.
Noticed: nothing outside the brief.
Pushed and clean: `beach-sketch` pushed; no local changes besides this task's files.
