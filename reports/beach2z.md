# beach2z · One crossing

Board 08ba869, step 1 only from 7fd837d. Local work on t3/beach2z-natural-crossings.
The 6.3 Video Understanding control showed a partially visible manta at zero and
the crab under the wave at 4 s. The scripted page remains available without `visits=1`.

[Right, seed 7](../Tools/beach-sketch/crab-body.html?manta=1&visits=1&seed=7&dpr=1&ui=0) ·
[right MP4](../Tools/beach-sketch/clips/beach2z-right.mp4) ·
[Left, seed 13](../Tools/beach-sketch/crab-body.html?manta=1&visits=1&seed=13&dpr=1&ui=0) ·
[left MP4](../Tools/beach-sketch/clips/beach2z-left.mp4).

Only crab-body.html and swash-test.html changed in the sketch, plus these two new clips.
The swimmer owns the seed stream, stroke times, paired poses and distance history.
Every 12 ticks a separate 32 × 32 synchronous depth survey checks the projected
disc and wing envelope against the fixed bed with a 3 mm allowance for runnels.
The route follows a broad seeded arc with a filtered turn away from shallow water.
No shadow or change to the crab, light, fin shape or 3.4 m camera.

## Checks and limits

- Same-origin Chrome, append `&freeze=1`, set `crabLife.S.hook.sense.wait=true`,
  capture frame zero then call `stepFrame()` and `render()` on that S once per frame.
  Unadjusted canvas, one pad row, 60 fps, five seconds after force ends.
- Compared seed 7 PNG and whole-water SHA-256 with 7fd837d for solo manta
  (2.8 m, shore 0.3), crab alone and scripted combined. All matched at seconds
  0–9 and frame 599. Live crab sensing remains asynchronous.
- Seed 7 replay matched at 25 PNG and water checkpoints through frame 1409.
  Right then left, visible frames 48–1075 and 61–1093. Force ended at 1083
  and 1100 with no subsequent calls or glyphs. Tail steps stayed below 5.77 mm,
  no missing columns, forward speed 0.190–0.346 m/s, peak bank 6.31°.
- No dry coverage through the surges. Minimum cell depth 29.5 and 27.6 mm.
  Both tips reversed repeatedly, minimum tip depths 102/38 and 33/106 mm.
  Raw water across a larger bounding box including offscreen travel stayed
  above 22 mm. Seed 12 at 1800 × 1100 crossed with 27.7 mm minimum cell depth.
  At 1800 × 1012 the margins leave too little room and the visit skips.
- 6.3 Video Understanding showed empty water above the crab at zero, folding
  wings and trailing light near 10–14 s, then tail alone around 16.8 s.
  The last patches are faint against the incoming wave at 18–20 s.
  ffprobe and framemd5 counted 1383 and 1400 distinct consecutive frames,
  1800 × 1170, 18,632,595 and 21,521,597 bytes.
- Headless Chrome 159 on M5 Pro ran live at 60 fps, median interval 16.7 ms,
  p95 17.5/17.4 ms. Preloaded 1× playback took 23.052/23.335 s with 0/1
  reported drops. Restarting during load reported two drops each.

Done with the playback caveat above. Local commit only, archived dependencies
untracked. Awaiting director review. No further behavior or publication.

## Correction 1 · Short screens

Board 79adf66, work cad9612 on beach2z. At 1800 × 1012, cffc98e skipped both
seeds with zero force and glyphs. In `swash-test.html`, the 49 cm clearance
now starts at the simulation inflow. Where the old arc would be narrower
than 6 cm, the route uses the 6 cm nearest the safe shallow limit. The centre
ran 32–37 cm below the top at 1012. Only the far wing cropped. Framing,
crab, light, stroke, thrust, wing survey and depth checks are unchanged.

I used 15 cm of potential visible span as the cutoff, one sixth of the full
span. With 69 cm of beach, the best case is screen height in metres minus
1.08 m. Both seeds skipped at **651 px and below** (tested 651) and swam at
652, where only a wing flashes into view as it unfolds.

[Right 7](../Tools/beach-sketch/crab-body.html?manta=1&visits=1&seed=7&screen=1800x1012&dpr=1&ui=0) ·
[MP4](../Tools/beach-sketch/clips/beach2z-169.mp4) ·
[Left 13](../Tools/beach-sketch/crab-body.html?manta=1&visits=1&seed=13&screen=1800x1012&dpr=1&ui=0) ·
[MP4](../Tools/beach-sketch/clips/beach2z-169-left.mp4).
Same synchronous capture as above, no padding or brightness adjustment.
Video Understanding showed clear starts, cropped tips above the crab at
8.9 s, opposite trailing wakes at 13.3 s and clear water by 20 s.
ffprobe and framemd5 verified 1379 and 1397 unique consecutive frames at
1800 × 1012, 60 fps, 18,377,027 and 20,915,610 bytes respectively.

| Height | Seed | Visible frames | Force off | Min cell / tip A / tip B (mm) |
|---|---|---|---|---|
| 1012 | 7 | 49–1072 | 1079 | 27.6 / 99.2 / 29.3 |
| 1012 | 13 | 61–1091 | 1097 | 26.2 / 30.2 / 96.9 |
| 1125 | 7 | 48–1073 | 1080 | 26.8 / 102.2 / 34.4 |
| 1125 | 13 | 61–1091 | 1098 | 25.9 / 31.4 / 103.0 |
| 1169 | 7 | 48–1075 | 1083 | 29.5 / 102.1 / 37.5 |
| 1169 | 13 | 61–1093 | 1100 | 27.6 / 32.7 / 105.7 |

All six runs crossed the surges with no dry glyph, missing column, stall,
or residual force or glyph after exit. Tail steps stayed below 5.77 mm and
forward speed stayed within 0.190–0.346 m/s. Preloaded 1× Chrome playback
took 22.986 and 23.285 s with zero dropped frames on the right and one on the left.
Both tips reversed at least nine times. Minimum raw depth in the larger
survey box including offscreen travel was 15.2, 21.6 and 22.4 mm by height.

At each height, seed 7 replay matched all 25 PNG and whole-water SHA-256
pairs (every 60 frames from 0 through 1380, plus 1409). At 1169, both seeds
also matched cffc98e at all 25 checkpoints. Seed 7 solo manta, crab alone
and scripted combined matched cffc98e and 7fd837d at the 11 original checkpoints.
Live Chrome 159 on M5 Pro completed all six visits at 60 fps, median
16.7 ms. Right/left p95 was 17.5/17.2 ms at 1012, 17.5/17.1 at 1125
and 17.1/17.0 at 1169. Done, awaiting director review.

## Step 2 · Stroke and glide, then ambient water

[Original beside propulsion](../Tools/beach-sketch/clips/beach2z-propel.mp4) ·
[Speed and wing phase](../Tools/beach-sketch/clips/beach2z-speed.png) ·
[Run A](../Tools/beach-sketch/crab-body.html?manta=1&visits=1&seed=7&screen=1800x1169&dpr=1&ui=0&water=propel)

The left panel is the seed 7 rightward clip from 8b99b16. The right is the
new swimmer with ambient drift disabled. Both use the original 1800 × 1169
view, a pad row and a label above. The comparison ends with the shorter
recording, 4.75 s after A stops forcing. The camera, fin deformation, light
and crab are unchanged. The host only forwards the visit water selector.

The 0.40 s rise starts 0.91 s after each inner fold. A half cosine drives
the rise and exponential drag takes speed back to 0.180 m/s. Scaling the
area of each pulse preserves the old 31 units/s × period plus 42 units of
travel. Across four complete beats the largest mean speed difference from
8b99b16 was 0.00016 m/s. The cadence still comes from the same seeded
3.72–4.28 s intervals. The swimmer turns toward the next route point over
0.95 s and held its bearing exactly on all four glides. Live depth below
15 mm can interrupt a glide.

At 60 Hz, centre displacement yielded peaks of 0.326, 0.342, 0.332, 0.323
and 0.337 m/s at 1.23, 5.42, 9.15, 13.15 and 17.43 s. That is 1.79–1.90×
the preceding glide minimum. At each peak both tips averaged about
0.24 m/s downward. Maximum downward velocity of the paired trailing edges
at radius 60/75 followed by 0.12–0.15 s. Each push adds an aft impulse to
the moving strips. At near-peak impulse in still water, mean axial velocity
at those strips relative to unforced water was −0.19 to −0.24 m/s across
both directions, all 25 samples pointing back.

### Matched water tests

The default visit keeps the normal seeded waves. Still and current tests
suppress incoming waves. East and west relax offshore velocity toward
±0.046 m/s in the water solver, including during warm-up. Each row uses
seed 7, synchronous capture as above and five seconds of wake after exit.
Mean speed is alongshore over the active crossing. Heading is positive
toward land.

| Water | Clip | Mean m/s | Centre x at 10 s (m) | Heading at 10 s |
|---|---|---:|---:|---:|
| [Still](../Tools/beach-sketch/crab-body.html?manta=1&visits=1&seed=7&screen=1800x1169&dpr=1&ui=0&water=still) | [MP4](../Tools/beach-sketch/clips/beach2z-still.mp4) | 0.248 | 2.016 | −1.1° |
| [Against](../Tools/beach-sketch/crab-body.html?manta=1&visits=1&seed=7&screen=1800x1169&dpr=1&ui=0&water=west) | [MP4](../Tools/beach-sketch/clips/beach2z-against.mp4) | 0.205 | 1.600 | +4.4° |
| [With](../Tools/beach-sketch/crab-body.html?manta=1&visits=1&seed=7&screen=1800x1169&dpr=1&ui=0&water=east) | [MP4](../Tools/beach-sketch/clips/beach2z-with.mp4) | 0.292 | 2.429 | −7.4° |
| [Breaker](../Tools/beach-sketch/crab-body.html?manta=1&visits=1&seed=7&screen=1800x1169&dpr=1&ui=0&water=breaker) | [MP4](../Tools/beach-sketch/clips/beach2z-breaker.mp4) | 0.258 | 2.161 | +2.1° |

The existing 32 × 32 survey reads live depth and the companion solver's
depth and velocity together every 12 ticks. That solver starts with a GPU
copy at entry, sees the bed, waves and legs, and omits fin forces. This costs
an extra water solve during the visit. No full-grid readback or crab slots
are used for behavior. The swimmer averages a strip 0.32–0.87 m ahead,
filters it with a 0.9 s time constant and limits entrainment to 0.060 m/s
alongshore and 0.027 m/s across shore. It adds this drift to water-relative
propulsion and anticipates part of it when aiming the next stroke. Turning
off fin forces in the test harness reproduced the complete motion traces
exactly in still water and breakers (1,097 and 1,055 active steps).

### Step 2 checks

| Height | Seed | Visible frames | Force off | Min cell / tip A / tip B (mm) |
|---|---|---|---|---|
| 1012 | 7 | 59–1040 | 1047 | 29.6 / 87.8 / 24.4 |
| 1012 | 13 | 51–1145 | 1155 | 24.9 / 27.1 / 91.9 |
| 1125 | 7 | 59–1042 | 1050 | 30.0 / 88.3 / 27.9 |
| 1125 | 13 | 51–1150 | 1159 | 28.5 / 30.0 / 92.7 |
| 1169 | 7 | 59–1047 | 1056 | 31.0 / 92.1 / 34.2 |
| 1169 | 13 | 50–1159 | 1169 | 33.0 / 35.3 / 95.9 |

All six default crossings cleared the breakers without dry coverage, gaps,
stalls or residual force or glyphs. Both tips reversed at least 11 times.
The largest tail step was 6.35 mm. The wider raw-depth box including
offscreen travel stayed above 16 mm. The A, still, against and with captures
also had continuous wet coverage, with minimum cell depths of 33.4, 28.0,
26.0 and 30.6 mm. At each height, seed 7 replay matched all 25 pairs of
PNG and water SHA-256 hashes through frame 1409. Full water reads were
test instrumentation only.

Solo manta, crab only and scripted combined matched 7fd837d and 8b99b16
at all 11 original PNG and water checkpoints. The visit-only shader
expression keeps the scripted force calculation byte-for-byte intact.

Video Understanding showed both panels clear at the start and trailing
light at 8.33 and 12.50 s. At 10 s the following current had carried the
manta well beyond the opposing-current position. In the breaker clip a
crest passed the crab at 10.71 s and the manta was gone by 17.86 s.
In still water faint patches remained at 22.73 s. The five-second wake
window shows fading, not complete extinction. The crab sees different
water in the four tests, so its movements can diverge.

ffprobe and framemd5 verified 60 fps with consecutive timestamps and
unique decoded frames throughout. Comparison, still, against, with and
breaker contain 1,383, 1,398, 1,631, 1,234 and 1,356 frames. The largest
is 31,416,077 bytes. Capture used local files with no listening port.

Live headless Chrome 159 on M5 Pro completed both default visits at
1800 × 1169 and 60 fps. Median frame interval was 16.7 ms in both
directions, p95 16.9 ms right and 17.5 ms left. Slower GPUs remain
untested. Step 2 complete, awaiting director review.

## Step 2, correction 1

The [comparison](../Tools/beach-sketch/clips/beach2z-propel.mp4) and
[plot](../Tools/beach-sketch/clips/beach2z-speed.png) replace the earlier
Step 2A pair. Both panels use seed 7 with drift disabled, 474b5f6 on the
left and the correction on the right. Video Understanding showed both
crossings and clear water after exit. All 1,398 decoded frames were unique
and consecutive at 60 fps, true brightness, 35,921,974 bytes.

Speed rises for 1.50 s from the outer fins’ reversal, peaking as their
downward motion slows. The coast sheds speed early and a small upstroke
push softens the slowdown. Acceleration reaches zero at both joins.
Five peaks measured 0.288–0.307 m/s, 1.35–1.44× the 0.214 m/s minimum.
Distance per beat and cadence are unchanged. Four complete beats differed
from 474b5f6 by at most 0.00020 m/s in sampled mean speed. Steering timing,
drift, appearance, framing and crab code are unchanged.

At 1800 × 1169 with drift, seeds 7 and 13 cleared at frames 1056 and 1169.
Minimum glyph and two tip depths were 30.8 / 94.9 / 36.6 mm and
33.0 / 35.8 / 104.1 mm. Each tip reversed at least 11 times. Maximum tail
step was 5.92 mm. No dry overlap, gaps, stalls or residual glyphs or force.
Both replays matched all 25 image and water hash pairs. Solo manta, crab
only and scripted combined matched 7fd837d and 474b5f6 at all 11 checkpoints.
Live headless Chrome 159 on M5 Pro completed both crossings at 60 fps,
median 16.7 ms and p95 17.3 / 17.4 ms. Other GPUs remain untested.

## Restart · Bank into the turn (16 December 2026)

[Matched comparison](../Tools/beach-sketch/clips/beach2z-turn.mp4) ·
[Opposite crossing](../Tools/beach-sketch/clips/beach2z-turn-left.mp4)

Play at 1×. Watch **12.35–14.50 s** on the right of the comparison.
The near wing leads, the disc rotates through 11.76° and the filament
follows the curve. The left panel is e5411cd. Both use the same seed 7
waves with current drift disabled. The leftward crossing uses seed 13
with live drift. Watch **9.30–11.45 s** as it crosses the middle.

Reproduce from the sketch directory on each revision at 1800 × 1169.

- [Comparison](../Tools/beach-sketch/crab-body.html?screen=1800x1169&manta=1&visits=1&seed=7&dpr=1&ui=0&water=propel)
- [Leftward](../Tools/beach-sketch/crab-body.html?screen=1800x1169&manta=1&visits=1&seed=13&dpr=1&ui=0)

Only the visit steering changed. The outer downstroke starts a 2.10 s
roll using the existing wing phase and projection. Yaw starts 0.25 s later
and integrates a squared sine over 1.90 s. In the highlighted rightward
turn, roll peaked at 7.21° at 13.40 s, angular speed peaked at 12.38°/s
at 13.55 s and returned to zero by 14.50 s. A low depth survey can still
override the turn. Filtering that correction through roll and then yaw
removed a rate jump at 9.40 s in seed 7 with drift. The tail still samples
the actual root path by distance. Stroke speed, current sampling, wake,
rendering and crab code are unchanged.

6.3 Video Understanding covered the drone comparison, previous propulsion
pass and both exports. The turn blends into the glide and the opposite
crossing leaves clear water behind the tail. Both BT.709 exports preserve
brightness at 60 fps. Decoded frame hashes and timestamps showed 1,399
and 1,471 unique consecutive frames (35,697,711 and 23,377,581 bytes).

With drift disabled, framewise speed differed from e5411cd by less than
8 × 10⁻¹⁴ m/s over common frames for each seed. With drift, the changed
path samples slightly different currents. On the leftward pass the 5.05°
bank at 10.35 s led peak yaw of 6.25°/s at 10.50 s. The final steering
traces for both exports matched the captured trajectories.

| Height | Seed | Exit frame with drift | Minimum glyph / tip A / tip B depth (mm) | Largest tail step (mm) |
| --- | --- | --- | --- | --- |
| 1169 | 7 | 1057 | 30.5 / 92.4 / 30.9 | 5.76 |
| 1169 | 13 | 1171 | 34.5 / 36.3 / 104.6 | 5.38 |
| 1012 | 7 | 1047 | 23.7 / 89.1 / 24.7 | 5.74 |
| 1012 | 13 | 1155 | 23.8 / 23.7 / 96.2 | 5.42 |

No dry overlap, tail gaps, stalls, residual glyphs or post-exit force.
Both tips reversed at least nine times. All four replays matched all 25
image and water hash pairs. Solo manta, crab alone and scripted combined
matched e5411cd at all 11 checkpoints at 1169.

Live headless Chrome 159 on M5 Pro completed all four crossings at 60 fps.
Median frame interval was 16.7 ms. For seeds 7 and 13 the 95th percentiles
were 17.5 and 17.4 ms at 1169, 16.8 and 17.3 ms at 1012. Other GPUs and
seeds remain untested.
