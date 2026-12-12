# Report beach2f

Status: done with concerns
Board commit: c27f94a (brief), corrections 2080565 and dab641b
Work commit: see the push line (the commit that adds this report)
Files changed: `Tools/beach-sketch/` only: `crab-body.html` (the live page), `crab-mind.js` (new, the mind),
`crab-test.js` (new, test only), `swash-test.html` (the read-back hook), clips and logs in `clips/`, three stills in
`stills/`.
Observed before editing: 98f1bde. A 36 s clip script drove the crab, and the frame ignored the pointer. There was no
burrow and no water coupling. A flat middle leg made a run of 7 or more `-` in 0.16 of walk frames and 0.17 of dash
frames.

## What was built
- **The mind** (`crab-mind.js`, 377 lines, 320 without comments): a weaver-style state table.
  - 12 states: rest, forage, home, startle, freeze, step back, flee, watch, hide, peek, threat, tumble. Each row
    gives the duration, how nerves stretch it, the life bits, the priority and the height.
  - The page's "What sets off what" table, as `REACT` (usual and nervous/late).
  - Nerves rise with each startle or scare and decay with τ = 45 s. Habituation to a slow, near cursor.
  - Seeded noise drives everything; no script. The old clip script is `crabTest.clipMode()` in the test file.
- **The water reaching the crab:**
  - One 32 × 32 texel window, read back asynchronously (PBO plus fence, picked up a frame or more later, never
    waited on). It is 40 cm wide, reaches 68 cm seaward and 12 cm behind.
  - From it the mind gets depth and flow under the body, the water's edge, glow flashes, and how soon a run-up
    arrives.
  - Drag above the grip pushes the crab; well above it tumbles it (spun, legs splayed, sliding down). The wet shell
    has a sheen that dries over 8 s.
- **The burrow:** a dark hole with a lit inner wall, a rim, and a fan of thrown-out sand seaward. The crab goes in:
  the shell shrinks and darkens, then only the eyes are drawn. The eyes peek up out of the hole, then it comes out.
- **The live cursor:** the page's pointer reaches the crab through the frame; `crabTest` scripts it for clips.
- **Still frame:** `crabLife.settle()`. Within 0.3 m of home (or hidden) it rests at the mouth; otherwise it
  crouches where it is. Both settles tried landed at the mouth: `stills/crab-life-settle.png`.
- **The flat middle leg:**
  - The middle legs show more knee (bend 0.72 against 0.45).
  - A flat run picks `¯ - _` by where the true line crosses each cell, with hysteresis.

## Checks
- **Clips** (v4: x264 `-crf 12 -preset slow -tune animation -pix_fmt yuv420p`, 1800 × 1170, 60 fps):
  - `clips/crab-life-seedA.mp4` (seed 7) and `clips/crab-life-seedB.mp4` (seed 12): 120 s, unscripted. The scripted
    cursor crosses far and slow at 28 s and near and fast at 74 s.
  - Scenes, seed 7:
    - `crab-scene-late-wave`: freeze, dash uphill, rest, forage.
    - `crab-scene-tumble`: tumble, flee, watch.
    - `crab-scene-cursor-rush`: freeze, run home, watch, freeze, hide.
    - `crab-scene-cursor-between`: freeze, flee, then the threat stance facing the cursor; it backs off sideways and
      forages again.
    - `crab-scene-burrow-cycle`: flee, watch, hide, peek, watch, home, rest; then a second hide and peek.
- **Logs:** `clips/<name>.log.json` for every run, each with:
  - state changes with time, place and nerve;
  - startles and scares per minute;
  - drawn speed per sim frame and per drawn frame.

  The 30 and 15 fps runs have logs only.

  | Run | Startles / min | Scares / min | Drawn peak, m/s (sim / drawn frame) |
  |---|---|---|---|
  | A 60 fps | 5.0 | 0.5 | 0.65 / 0.65 |
  | B 60 fps | 6.0 | 0.5 | 0.65 / 0.65 |
  | A 30 fps | 4.5 | 1.5 | 0.631 / 0.556 |
  | B 30 fps | 6.0 | 1.0 | 0.65 / 0.65 |
  | A 15 fps | 2.5 | 1.0 | 0.368 / 0.351 |

  Waves, both seeds at 60 fps: 10 step backs against 3 to 5 freeze-and-dashes per 2 minutes.
- **Speed rule:** the drawn body never passes 0.65 m/s at 60 or 30 fps. At 15 fps the top speed is 0.22 m/s, so the
  flee is a scuttle (drawn peak 0.35); it never dashes. The largest step per drawn frame is 0.75 cells at 60 fps and
  1.3 to 1.5 at 30.
- **Flat leg** (`legRuns(36)`): frames with a run of 7 or more `-`:
  - clip script 0, walk 0, dash 0.006, life 0 (beach2e: 0.16 and 0.17);
  - flat runs of 7 or more cells of `¯ - _` mixed: walk 0.045, dash 0.047.
- **Cell kinds** (`cellKinds`): 60 s of life, 3,600 frames, 912,407 cells. The clip script, 36 s, 891,834 cells.
  **0 other** in both: every cell is empty, a tile, a bare glyph, a leg or an eye.
- **Jumps and blinks a second** (`measureCrab`):
  - clip script, walk 0 to 6 s: 441 / 67.2 (beach2e 416 / 50.8). The middle legs' knee accounts for all of the
    rise: with bend 0.45 it is 416 / 51.0, with 0.6 it is 434 / 56.8.
  - threat, 26 to 36 s: 46 / 2.6 (beach2e 187 / 12.7).
- **Wet sheen:** in the tumble, the wet crab's brightest cell is 153 to 190; the brightest foam in the same frames
  is 195 to 231.
- **`swash-test.html` alone:** byte-identical to the frames saved before editing (seed 7, DPR 1, 6 frames, 120 steps
  apart).

## The lean budgets (page section 8)
- **Frame time, 2560 × 1440, DPR 2** (synchronous bench with the GPU flushed, median / p90 in ms):

  | | Water alone | Crab: rest | Crab: walk | Crab: dash | Crab: life |
  |---|---|---|---|---|---|
  | 60 fps | 2.44–2.56 / 2.57–2.65 | 2.56–2.70 / 2.73–3.73 | 2.60–2.76 / 2.84–3.49 | 2.60–2.72 / 2.82–4.19 | 2.52–2.77 / 2.76–3.81 |
  | 30 fps | 3.30–3.32 / 3.45–3.51 | 3.53–3.54 / 3.78–4.09 | 3.55–3.63 / 3.78–4.30 | 3.52–3.54 / 3.76–3.88 | 3.40–3.59 / 3.59–3.87 |
  | 15 fps | 5.13–5.29 / 5.36–5.45 | 5.38–5.43 / 5.65–5.73 | 5.35–5.37 / 5.69–5.72 | 5.33–5.38 / 5.57–5.65 | 5.38–5.44 / 5.63–5.71 |

  - Medians add 0.1 to 0.3 ms everywhere: **met**.
  - p90 is within +0.5 ms in 9 of the 12 runs at 60 fps. In one earlier pass, the first bench after the rAF timing
    went over: rest 3.73, dash 4.19, life 3.81 (+1.1 to +1.6). A repeat of three back-to-back runs per motion had
    every p90 at 2.73 to 3.10. It did not reproduce; the cause is unknown.
- **The mind and the read-back, CPU per drawn frame** (5 µs timers, cross-origin isolated):

  | | Mind (per sim step) | Read-back (per sim step) | Per drawn frame |
  |---|---|---|---|
  | 60 fps | 0.026–0.037 ms | 0.089–0.104 ms | 0.12–0.14 ms |
  | 30 fps | 0.017–0.024 ms | 0.060–0.063 ms | 0.16–0.17 ms |
  | 15 fps | 0.008–0.013 ms | 0.029–0.036 ms | 0.15–0.17 ms |

  All under 0.2 ms: **met**.
  - In Chrome each buffer read is a round trip to the GPU process, about 0.45 ms, whatever the size. So the window is
    read 15 times a second at 60 fps, 10 at 30 and 5 at 15; the mind needs no more.
  - The painter is extra to this: 0.43–0.51 ms mean for a full paint. The body is 0.016–0.045 ms.
- **At rest it costs less:** over 300 frames at rest, 102 were full paints and 198 redid only the eye box. In life
  (resting at the mouth) it was 85 full and 215 eyes only. Mean paint at rest is 0.26–0.29 ms against 0.51 walking.
  **Met.**
- **No garbage** (V8 heap sampling, bytes a frame, after the JIT has optimised the code, 20,000 frames):

  | | Crab: page and painter | Mind | Read-back |
  |---|---|---|---|
  | rest | 113 | 2 | 4 |
  | walk | 104 | 57 | 4 |
  | dash | 89 | 72 | 4 |
  | life | 44 | 22 | 3 |

  - **Close, not zero.** Before this work the page made 150 KB a frame.
  - In the first minute or so, while V8 tiers up, it is 0.6 to 2.5 KB a frame.
  - The rest is V8 boxing doubles at a few calls it does not inline: `P()`, `fore()`, the hook's `(t, dt)`.
  - Zero would mean passing those through typed arrays by hand. That is mechanical and changes nothing visible; it
    is not done.
  - The read-back's 4 B is the WebGLSync object each read needs; WebGL has no way round it.
  - The water's own code makes about 2 KB a frame; that is not mine and is not touched.
- **Small read-back:** 32 × 32 texels (every 2nd across, every 4th down), RGBA float, 16 KB, asynchronous. **Met.**
- **Size:** the mind is 377 lines and table-driven: **met**.
  - The live page is 854 lines against 944 at 98f1bde, and now also holds the burrow, the water coupling, the hookup
    and the pointer.
  - Moved to `crab-test.js` (319 lines, loaded only with `?test=1`): the clip script (`clipMode`), capture and
    stills (`run`, `strip`, `still`), `measureCrab`, `cellKinds`, and the new measures and scenes.
  - Removed: the motion-blur notes, `plantedLegs`, `trace`, and the old scripted pointer.
- **Portable:** plain state and numbers. The mind has no browser calls, and the read-back is one async window read.

## Seed A, beat by beat (`clips/crab-life-seedA.mp4`)
- **0 to 18 s:** it forages down the wet band, startling now and then. Three run-ups get a calm step back uphill,
  then it edges down again behind the drain. Reads as hungry and wary.
- **18.5 s:** a run-up catches it picking: freeze, dash uphill to the mouth, watch, hide (23 to 34 s), peek, watch,
  out and rest. Reads as a fright, then caution.
- **28 s, the far, slow pass:** it is in the burrow, so nothing shows. Bad luck of the seed; the eyes-follow case
  does not appear in this run.
- **46 to 53 s:** forage, a startle, a step back from a run-up; then water at the mouth and it ducks in for 2.3 s.
- **53 to 70 s:** run-ups reach the mouth twice (53.2 and 62.3 s), and each time it ducks in, peeks, watches and
  comes out. The intent reads (keep dry), but with the 23 s cycle it is the same loop three times in 50 s: see
  Rulings.
- **74.5 s, the near, fast pass:** it is resting at the mouth and dives straight in. It hides 9 s, peeks, watches
  and comes out. Reads as a real scare.
- **96 s:** resting at the mouth, a startle, then in again for 2.6 s.
- **107 to 120 s:** forage again, a step back, startles. It ends foraging.

## Rulings
- **Room uphill at this camera:** almost none. Over 4 minutes (seeds 7 and 12, x 1.55 to 3.5), the highest run-up
  per column reaches 2.52 to 2.73 m; the screen's bottom is 2.60 m. The lowest columns, at x 2.3 to 2.6, top out
  around 2.53 to 2.55.
  - So the burrow is at y 2.555, at x 2.45. The biggest run-ups still reach it, and the crab ducks in.
  - The crab resting at the mouth has its back cut by the screen's bottom edge.
  - Moving the hole up would mean far more wave-ducks; moving it down is off screen.
  - If wrong: the director may want the camera or the screen bottom changed, which is outside this brief.
- **Run-up deceleration measured, not assumed:** this sim's run-ups at 0.3 to 0.45 m/s climb about 0.4 m. So the
  mind predicts reach with 0.25 m/s², not 0.6; with 0.6 nearly every wave caught it late. If wrong: more or fewer
  calm step backs; one constant.
- **Caught late while picking:** with eyes and claws down it feels a run-up only within 0.6 s, against 1.4 s
  otherwise. That is where its freeze-and-dashes come from.
- **Kept the knee bend (0.72) at a cost in blinks:** 67 against 51 a second in the walk. Bend 0.45 brings the long
  flat leg back (flat runs of 7 or more in 25 to 30 % of frames); 0.6 is between (13 %, 57 blinks).
- **Allocation stopped short of zero** (above): look and readability over the last 100 B a frame.
- **Seed A's mouth loop (53 to 74 s):** left as is, and flagged. Run-ups reaching the hole are the cause.

## Suggestions
- `suggestion`: after a wave-duck, skip the watch and go straight to foraging, so repeated ducks don't read as one
  loop.
- `suggestion`: a camera or framing change with a real dry band above the swash, which the burrow needs.

## Noticed
- `crab-life-seedA.mp4` is 91 MB and seedB 72 MB at the v4 settings. GitHub warns above 50 MB and refuses above
  100 MB. Clips are committed without LFS, as before.
- The water page's own per-frame garbage (about 2 KB: `Object.entries` in `run()`, the uniform closures) and the
  paused page's rAF loop still rendering. Out of scope.

Pushed and clean: yes (see the push line).
