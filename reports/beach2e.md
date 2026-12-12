# Report beach2e: four small fixes on the crab, and a slower dash

Status: done
Board commit: 3413148 (`briefs/beach2e.md` with the correction, Do item 5: the dash too fast to read)
Work commit: the commit that adds this report on `beach-sketch` (parent 7d7e777)
Files changed: `Tools/beach-sketch/crab-body.html`, `clips/crab-body-v4.mp4`, `stills/crab-body-v4-poses.png`,
  `stills/crab-v3-v4-compare.png`, `stills/crab-dash-v3-v4.png` (the 12-frame dash strip the new check asks for), this
  report. Nothing outside `Tools/beach-sketch/`. No app code; the app was not launched.
Observed before editing: `crab-body.html` at 7d7e777, rendered.
- The burst at 23.00 to 23.20 s: the long run of `-` is the left middle leg lying flat, 7 to 8 cells. The same leg is
  just as long at rest at 23.00 s, before the burst. The crab crossed about 2 cells a frame.
- Held poses at 0°, 90° and 225°: a band of `' . , :` between the eyes, where the tucked palms stood 0.6 to 1 cm in
  front of the rim. Between the two claws, a gap of about 1.2 cells.
- The rise and the stance at 26.7 to 29.6 s: arms broken into tiles and bare glyphs.
- The shell: `S X 8` at the back right.
Target check: headless Chrome (Metal WebGL) at 1800 x 1169 pt: clip at DPR 1, stills at DPR 2 (saved at 144 dpi);
  bench at 2560 x 1440, DPR 2. v3 is the page at 7d7e777, served the same way.

## What changed
1. **Burst legs:** no leg change of its own. The run's looks (legs folded in by 20 %, a straight line, a lighter
   surge, quicker steps out of turn) were keyed to 0.5 to 1.4 m/s, so they would have missed the new dash. They now
   follow one `running(speed)`, 0 at 0.3 m/s and 1 at 0.58 m/s. The walk (0.2 m/s) is unchanged.
2. **Front edge:** the tucked palms moved back about 1 cm, so they overlap the shell's rim (big wrist u 0.59 to
   0.50 W; small 0.56 to 0.50 W). The small palm now tucks just under the big one at the midline (wrist v 0.39 to
   0.25 W, width 0.24 to 0.28 W; its length is still 0.27 against the big one's 0.40). Tucked, the palms are rounded
   boxes (exponent 3.2, like the shell), easing back to the A3 oval as the claws rise.
   Painter: a cell the body covers by 80 % or more is a tile even when its centre misses (72 % to stay one). That
   only happens in a notch between two parts.
3. **Raised arms:** while the claws are up (claw > 0.3), each arm has a spine. It is the 4-connected line of cells
   from shoulder to elbow to wrist, each joint held in its cell as the legs' joints are. Every spine cell the body
   touches is a solid tile.
4. **Shell:** past `t`, the dome's shade climbs at half the rate, so the back right is `%` at most. The groove adds
   1.8 steps on top, capped at `S`. The darkest tile level was lifted from 0.46 to 0.54 of the shell's tone.
5. **Dash:** a commanded 0.62 m/s for 1.15 s (was 1.6 m/s for 0.45 s); acc 6.5 (was 16), skid acc 5.5 (was 14).
   - It covers 0.736 m against v3's 0.739 m.
   - Ease in, skid and dead stop are kept. The freeze starts at 24.35 s (was 23.6 s).
   - The freeze's two eye beats move 0.4 to 0.5 s later, to 24.7 and 25.4 s, so they still fall inside it.
   - The run's surge is a third of the walk's (was half), so the drawn speed stays under a cell a frame.

## Checks
Scripts are in the run's scratch folder; each reads only crabClip's getters, so the same code ran on v3 and v4.

| | v3 | v4 |
| --- | --- | --- |
| Dash drawn speed, p90 / max (m/s) | 1.74 / 1.99 | 0.70 / 0.83 |
| Cells crossed a frame, p90 / max | 2.01 / 2.28 | 0.81 / 0.96 |
| Longest leg on screen (cells, its two segments' lines), dash p50 / p90 / max | 10 / 10 / 11 | 9 / 10 / 11 |
| Longest leg, walk 1 to 6 s, p50 / p90 / max | 9 / 10 / 11 | 9 / 10 / 11 |
| Hip-to-foot reach as a share of the leg, dash p50 / p90 (walk 0.78 / 0.91) | 0.65 / 0.94 | 0.67 / 0.85 |
| Frames with a run of 7 or more `-`, dash (walk 0.16) | 0.15 | 0.17 |
| Raised arms 26.5 to 31.5 s: shoulder joined to wrist edge to edge by solid cells | 11 % | 99.5 % |
| Raised arms, joined at least corner to corner | 65 % | 100 % |
| Front, claws tucked, 0.3 to 22 s: bare glyphs between two solid cells, per frame | 4.36 | 1.85 |
| Front: light bare glyphs `. ' ,` per frame | 6.08 | 2.61 |
| Crab jumps / blinks a second, walk 0 to 6 s | 461 / 53.3 | 416 / 50.8 |
| Crab jumps / blinks a second, threat 26 to 36 s | 211 / 14.8 | 187 / 12.7 |

- **Dash speed:** commanded 0.62 m/s. Drawn, it runs 0.5 to 0.7 m/s, surging with the steps. The 0.83 peak is in
  the first 0.3 s, where the lean spring and the walk-sized surge overlap the build-up. Steps come every 0.1 s a
  group.
- **Strip:** `stills/crab-dash-v3-v4.png`, 12 frames of the dash in a fixed window, v3 above v4. v4 moves about
  two-thirds of a cell a frame, with the legs folded and cycling. v3 jumps about two cells a frame.
- **Burst legs:** no leg in the dash is longer on screen than the walk's longest at any frame (11 = 11). A flat
  middle leg still makes a 6 to 8 cell run of `-` in both the walk and the dash.
- **Front, per heading (v4):** 1.4 to 2.5 a frame, against 3.6 to 5.1 in v3.
- **Jumps and blinks:** `measureCrab` from a fresh load.
- **cellKinds(36):** 2,160 frames, 939,134 cells:
  - 663,108 empty;
  - 126,000 tiles (v3 119,384);
  - 62,709 bare glyphs (v3 83,038);
  - 82,997 leg cells;
  - 4,320 eyes;
  - **0 other**.
- **Clip against the page at 2x:**
  - Frames 197, 1398, 1420 (the dash) and 1727, side by side at 2x: the glyphs and tiles look the same.
  - Over the crab's box: mean difference 1.7 levels, PSNR 39.9 to 40.6 dB.
  - Whole clip in RGB, every 10th frame: 43.2 dB on average, 41.0 at the worst frame (v3: 43.2 and 41.0).
  - Encoded as v3: x264 `-crf 12 -preset slow -tune animation -pix_fmt yuv420p`, 1800 x 1170, 60 fps, 5.3 Mbit/s,
    24 MB.
- **Frame time at 2560 x 1440, DPR 2** (median and 90th percentile in ms, two runs, v3 in brackets):
  - walk: 2.7 and 2.9 (2.7 and 2.9);
  - turns: 2.7 and 2.8 (2.6 to 2.7 and 2.8);
  - dash: 2.9 and 3.6 to 3.7 (3.3 to 3.4 and 3.8);
  - threat: 2.7 and 2.9 (2.7 and 2.9).

  The longest single frame is again the first one after a jump in the script, the same in both versions.
- **Stills:** looked at, at viewing size. `stills/crab-v3-v4-compare.png` has v3 beside v4: walking, the front at
  0°, 90° and 225°, and the threat stance. `stills/crab-body-v4-poses.png` is the six poses.

## Rulings
- **The streak was not a longer leg.** By every measure the burst's legs were no longer than the walk's, in v3 too.
  The run of `-` is a middle leg lying flat, about as long as at rest. It read as a streak because the dash jumped
  two cells a frame. I fixed it through the slower dash and the folded legs, not by shortening a leg on its own. If
  the director still sees a streak, the next move is to shorten the flat middle legs in the run.
- **The run's looks moved with the speed** (`running()` from 0.3 to 0.58 m/s). Without this, the 0.62 m/s dash would
  have walked with the full ±45 % surge and the wander. If wrong, the dash may read as a fast walk; the cost is the
  same one constant to change.
- **The tucked claws are about 1 cm shorter in front,** and the small one sits closer in. That is the cost of one
  clean front edge. They still read as two lumps through the big palm's carved rim.
- **The groove** stays about two steps darker everywhere, so it is still faint, as in v3.

Suggestions: none built.
Noticed: none.
Pushed and clean: see the last line of the run (pushed to `beach-sketch`).
