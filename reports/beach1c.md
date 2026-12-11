# Report beach1c

Status: done with concerns
Board commit: f1b8d5a
Work commit: the commit that adds this report on `beach-sketch` (parent 4fca19c)
Observed before editing: the rewritten brief at f1b8d5a; beach-sketch at 4fca19c. The earlier beach1c work was
  never committed and is replaced.
Checks run: measure() at 60 and 30 fps on both cameras (table below); bench at 2560 x 1440; stills full, quarter
  size and greyscale; clip frames as listed under Watched.
Target check: Chromium (the preview browser) at the director's laptop size, 1800 x 1169, DPR 1; the app itself
  was not launched (sketch only).
Files changed: `Tools/beach-sketch/swash-test.html` (new, written from scratch, nothing from `beach.html`),
`Tools/beach-sketch/reference.md` ("Close up" added), `Tools/beach-sketch/clips/swash-camera2.mp4`,
`Tools/beach-sketch/clips/swash-camera5.mp4`, this report. Nothing outside the brief's files.

## What it is

One 1800 × 1169 screen, Dark, no panel. Open `Tools/beach-sketch/swash-test.html` in Chrome or Safari;
`?camera=2` (default) or `?camera=5`. Other parameters: `seed`, `fps=60|30|15`, `screen=WxH`, `debug=1`.

- **The sim (Do 3).** Shallow water on WebGL2: depth h plus velocity on a staggered grid, 6.25 mm cells over
  5 × 3.5 m (800 × 560), 8 substeps a frame. Gravity on the free surface, wet/dry faces, bottom friction, a little
  infiltration above the still-water line, vorticity confinement. The top edge is an open boundary (Flather) fed
  with wave pulses, each different (height 3 to 6 cm, length, alongshore shape, interval 6.5 to 9.5 s); whatever
  comes back leaves through it. The sheet runs up, thins, stops and drains on its own. No fallback was needed.
- **Dye.** Foam and glow are carried by the flow (MacCormack advection, as in the WebGL fluid demo and GPU Gems
  ch. 38). Foam piles up at the moving front and frays; glow is made where the water moves, strongest in the leading
  16 cm of a moving sheet, and fades about 0.35 s after it stops. Sparkles are flashes born in stirred water and
  stay where born (0.45 s each). Wetness stays on the sand and dries over minutes. Lace is a cell pattern carried
  on the flow (two advected layers, reset in turn and crossfaded).
- **Cells.** Every cell samples the sim by exact coverage of the sim cells under it (2.3 × 3.4 of them at camera 2,
  5.8 × 8.4 at camera 5). Each cell's light then eases toward that value, with a limit on how fast its lace and
  tile may come and go (more under Rulings).
- **The pointer (Do 5).** The finger goes into the sim as a moving obstacle that pushes the water aside like a bow;
  the wake comes from the fluid. In a moving sheet, flashes are born on the fluid's own wake ridges just behind the
  finger, so a loose V of sparks opens behind it and dies within half a second. On wet sand: a few sparks. On dry
  sand: nothing. The finger makes no foam and no glow, so there is no stroke of light.
- **Scale sheet (Do 2).** At the top of the file: camera table, thing / size / speed at both cameras, and what the
  sim measured.

## Reference (Do 1)

`reference.md`, "Close up": eight Commons pictures and one film, three texts, what makes it read, and the numbers
with sources. Field speeds 2 to 5 m/s, run-up shorter than backwash, sheet thinning (Coastal Wiki); the stop at the
top and the slowing of one run-up by the last backwash (Hoernemann 1967); holes growing with age (Benbow 2015);
periods 5.7 to 8.5 s (Commons film). My estimates: small-swash front 1 to 1.5 m/s, run-up 1 to 2 s, drain 2 to 4 s,
run-up 0.5 to 1 m, holes 2 to 8 cm, slope 0.08. All nine Commons pages and the three text links answered 200 on
2026-12-11.

Measured in the sim at x 2.5 m: bore 4.7 cm deep at about 0.5 m/s at the shoreline, run-up 0.83 m in about 2.3 s,
drain 2 to 2.5 s as a 1 mm film at about 0.3 m/s.

## Clips (Do 6)

`clips/swash-camera2.mp4` (5.9 MB) and `clips/swash-camera5.mp4` (3.6 MB). Both 26 s, 1560 frames, 60 fps, H.264.
The frames are rendered one by one in Chromium from the deterministic sim (seed 7, 16 s warm-up, scripted pointer
`?script=1`), so the clip runs at exactly 60 fps of sim time; the encode is padded to 1800 × 1170 because H.264
needs an even height (one black row at the bottom). The scripted finger crosses an arriving sheet (about 1 to 2 s),
a draining one (6 to 7 s), wet and dry sand between waves (13 to 14.5 s), the third sheet (17.8 to 19.3 s) and the
fourth (25 s). Sheets arrive at about 2, 9.3, 17.2 and 24.7 s.

## Watched

What I could look at, said plainly: I can't play a video in real time. I looked at the encoded mp4s as one frame
a second (26 frames each, both cameras), at runs of consecutive 60 fps frames from the mp4 around a moving front,
at full-size crops around the finger, and at stills at full size, a quarter size and in greyscale
(`look.viewing-size`). Please play them at full speed; I have not seen them move.

- Four cycles per clip, each different in reach, shape and timing. A sheet arrives as a soft lit band across the
  screen, slides up, breaks into lobes and lace as it slows, stops, and drains back in V-shaped fingers; the light
  goes as it stops, and the screen is near black with a few sparks until the next one. Camera 5 shows the same
  cycle smaller, with the sea at the top.
- Consecutive frames: the front slides through the cells and sparks rise and fade over several frames; nothing
  pops.
- The finger: a loose V of sparks behind it in a moving sheet, faint lighter water around it, no line. On sand,
  a few scattered sparks, no trail.
- Greyscale: the moving band is the one bright read; drained frames go near black; sand is quiet.
  Quarter size: the band reads as a soft light band, the lace as texture.

## Checks

Smoothness as measured in beach1b: `__swash.measure(fps, 26)` from a fresh load each run, final code, 1800 × 1169,
seed 7, from 16 s, scripted pointer on. A jump is a one-frame change bigger than half of that cell's swing.

| camera | fps | jumps a second | flicker | cells that swing | cells changing per frame (mean / p90 / max) |
|---|---|---|---|---|---|
| 2 | 60 | 0 | 0.5 % | 7,774 of 8,556 | 12 % / 26 % / 34 % |
| 2 | 30 | 0 | 0.6 % | 7,775 | 18 % / 34 % / 43 % |
| 5 | 60 | 0 | 0.2 % | 3,629 | 6 % / 12 % / 15 % |
| 5 | 30 | 0 | 0.3 % | 3,628 | 10 % / 16 % / 21 % |
| 2 | 15 | 8.5 | 0.5 % | 7,642 | 24 % / 45 % / 57 % (20 s, before the wake sparks) |

Energy: "changing" counts any cell whose drawn light moves by more than half a level out of 255, so it is strict.
While a sheet moves (the p90 to max columns) a quarter to a third of the cells change each frame at camera 2 and
12 to 15 % at camera 5. I didn't measure the calm stretches on their own.

Frame time at 2560 × 1440, DPR 2 (5120 × 2880 canvas, 197 × 76 cells), Apple M5 Pro through ANGLE Metal, sim plus
draw with the GPU flushed each frame: camera 2 median 2.3 to 2.5 ms, p90 2.7 ms; camera 5 median 5.5 ms, p90
6.9 ms (its cells cover 50 sim cells each). One 156 ms frame is the flush after 480 unflushed test steps, not a
frame the page draws.

## Rulings

- **Cell light eases, with a speed limit on lace and tiles.** The first build jumped 461 times a second at camera 2:
  the front (500 pt a second, half a cell a frame) and thin wave crests lit and unlit cells in one frame. Each cell's
  light now eases toward the sim (40 ms up, 100 ms down) and its lace and tile may change by at most 5 a second
  (a tile takes 0.2 s to come on). Cost if wrong: the light trails the water edge by a few cm, and thin crests no
  longer show.
- **The glow lights the leading 16 cm of a moving sheet, not a thin rim.** A rim 2 rows deep passes a cell faster
  than a jump-free tile can come on; it came out brightest where the water stopped, the opposite of the brief.
  Cost if wrong: a soft band where the director may want a crisper line.
- **The wake shows as sparks on the fluid's own ridges.** Drawn ridge light gave a crisp V, but it was the thin
  fast line that jumps. Cost if wrong: the V is looser than before.
- **Inflow foam only while a bore arrives**, so camera 5's top edge no longer drips.

Suggestions: none built.

## Concerns

- The sim's front is slower than the field (0.5 m/s at the shoreline against 1 to 1.5 m/s estimated): shallow water
  on a 6 mm grid with friction loses the fast thin tip. The run-up length and times are in range.
- The bright front is a band about 4 to 6 rows deep at camera 2, not a line. Under the no-jump rule a crisper line
  can only come from a slower front or a coarser camera.
- Wet sand is barely darker than dry (the colours differ by 3 levels); the drying shows weakly.
- At 15 fps there are still 8.5 jumps a second; the brief asks for 60 and 30.
- At camera 5 a faint row of lace marks the top edge when a big bore arrives.

Noticed: none outside the task.
Pushed and clean: yes, `beach-sketch` pushed; no local changes besides this task's files.
