# Report beach1d

Status: done with concerns
Board commit: 7268628
Work commit: the commit that adds this report on `beach-sketch` (parent 865e3b0)
Observed before editing: the brief at 7268628 (with Do 4, "a bit slower"); beach-sketch at 865e3b0, the swash
  test as beach1c left it. The incoming wave was fed along the whole top edge nearly in phase and arrived as a
  straight band, and foam was made evenly along every front.
Checks run: measure() at 60 and 30 fps at camera 2 (and 60 fps at camera 5 as a guard); bench at 2560 x 1440; the
  front's angle and the run-up and drain times read from the sim; the new clip frame by frame through four arriving
  waves; stills at full size, 1:1 crops and greyscale.
Target check: Chromium (the preview browser) at the director's laptop size, 1800 x 1169, DPR 1; the app itself was
  not launched (sketch only).
Files changed: `Tools/beach-sketch/swash-test.html`, `Tools/beach-sketch/clips/swash-camera2-v2.mp4` (new), this
  report. The old clips are kept as they were.

## What changed

Only the incoming wave and the pace. The run-up, stop, drain, lace, glow, pointer, smoothing and sand are the same
code as beach1c.

- **At an angle, in the sim (Do 1).** Each wave is fed in along the top edge with a delay that rises across the
  beach: one side of camera 2's view gets it 0.8 to 1.6 s before the other, either way round, picked per wave.
  The delay is a rounded triangle along the 5 m edge, so it is straight across the middle 2.5 m that camera 2 sees
  and turns round out of view. The shallows bend the wave round as it comes in (refraction, from the sim), so it
  arrives at 5 to 15 degrees at the shoreline and peels along the shore.
- **In pieces, in the sim (Do 1).** The wave's height already varied along the crest; it now varies more (a few
  broad swells and finer ripples, never below 15 %). Read from the sim, the face of one bore drops 13 to 36 mm
  along a single crest.
- **Foam by how hard it breaks (Do 2).** Foam is made where the surface drops steeply across the bore's face along
  the flow (2 to 4 cm over 3.75 cm: a tall stretch breaks, a low one doesn't), times the water's speed, in clumps
  (a slow noise along the crest that drifts up the beach), so it comes in thick in places and thin or missing in
  others and trails streaks behind. Foam at the run-up's leading edge is now fed only where that water is already
  churned. The foam fed in at the top edge comes only from the tallest stretches.
- **The glow follows the white water.** The leading-edge glow (beach1c's 16 cm band) is full where there is any
  foam and down to a tenth where there is none, so an unbroken stretch arrives as dark water. The glow from moving
  water in general is unchanged.
- **Variety in the band (Do 3).** Comes from the above: foam amount varies along the front, so the tiles' glyph
  density and the lace vary with it. No drawing change.
- **A bit slower (Do 4).** `?wave=0.8&drain=0.6` are the defaults; both take 0.3 to 1.5.
  - `wave` scales gravity by wave², which plays the same water slower (speeds x wave, times / wave); the incoming
    pulses are stretched to match.
  - `drain` adds friction to water going back down the beach face only: bottom friction x (wave/drain)² for the thin
    film and a drag of 2 x (wave/drain - 1) per second for the thicker water. At wave = drain there is no extra.

## Measured pace

Twelve run-ups (four waves at x 2, 2.5 and 3 m), the defaults against the same waves at `?wave=1&drain=1`, read
from the sim's wet edge:

| | wave=1 drain=1 | defaults | ratio |
|---|---|---|---|
| run-up speed (reach / time to the top) | 0.34 m/s | 0.27 m/s | 0.79 x |
| run-up reach (total of 12) | 6.66 m | 5.97 m | 0.90 x |
| drain time (top to 80 % back, total of 12) | 22.5 s | 35.0 s | 1.56 x as long |
| drain speed | | | 0.58 x |

Only the backwash friction was tuned by measuring (two tries; squared friction alone gave 1.3 x as long). By eye
in the clip the water still behaves as water: the sheet slides up, slows, stops, and drains in fingers. The drain
is now the longest part of the cycle.

## Clip (Do 6)

`clips/swash-camera2-v2.mp4` (3.2 MB): 26 s, 1560 frames, 60 fps, H.264, padded to 1800 x 1170 as before. Same
seed, warm-up and scripted pointer as beach1c. Rendered frame by frame from the sim, so it runs at exactly 60 fps of
sim time.

## Watched

I can't play a video in real time. I looked at the encoded mp4 at 0.1 s steps through each arriving wave (30 frames
a wave, four waves), at 12 consecutive 60 fps frames around a moving front, at three run-ups at full width, at a
1:1 crop and at greyscale stills (`look.viewing-size`). Please play it at full speed.

How each front arrives (clip time, angle at the shoreline from the sim):

1. **About 2.5 s, 5 degrees, left side first.** A low wave. It comes in as a dark edge with a faint glow; only the
   left 40 % breaks, in two or three grey-lit clumps with plumes trailing behind. The right side runs up as dark
   unbroken water.
2. **About 9.5 s, 7 degrees, right side first.** It breaks in two stretches with a dark gap about a quarter of the
   screen wide between them; the left stretch is a long ragged white patch, the right one thicker with plumes.
3. **About 17.5 s, 12 degrees, right side first.** The steepest skew; it visibly peels from right to left. It
   starts as scattered clumps along the face and thickens on the right as it runs up, with streaks behind it; the
   left part arrives as a thin lit edge.
4. **About 25.5 s, 8 degrees,** only its start is in the clip (it ends at 26 s).

- Consecutive frames: the clumps slide through the cells and grow or fade over several frames; nothing pops.
- Greyscale: the broken stretches are the bright read and the gaps go near black, so the pieces still separate
  without colour. At 1:1 the white water mixes dense and sparse tiles, lace and loose sparks; no strip of identical
  tiles.
- Compared with the beach1c clip: the lit water is the same tone, but there is less of it, because unbroken stretches
  are now dark.

## Checks

Smoothness, `__swash.measure(fps, 26)` from a fresh load each run, final code, 1800 x 1169, seed 7, from 16 s,
scripted pointer on:

| camera | fps | jumps a second | flicker | cells changing per frame (mean / p90 / max) |
|---|---|---|---|---|
| 2 | 60 | 0 | 0.2 % | 7 % / 14 % / 24 % |
| 2 | 30 | 0 | 0.2 % | 11 % / 18 % / 30 % |
| 5 | 60 (12 s) | 0 | 0.1 % | 3 % / 5 % / 6 % |

Fewer cells change per frame than in beach1c (camera 2 at 60 fps: 12 / 26 / 34 %), because less of the water is
lit and the cycle is slower.

Frame time at 2560 x 1440, DPR 2, camera 2: median 2.3 ms, p90 2.4 to 2.6 ms, max 3.5 ms, the same as beach1c.

## Rulings

- **The skew is a rounded triangle along the edge, not a straight ramp.** The sim wraps round at the 5 m edges, so
  a delay that rises one way must come back somewhere. I put the turn outside camera 2's view. Cost if wrong:
  camera 5 sees each crest as a broad bow (under Noticed).
- **The leading-edge glow follows the foam.** The brief asks for unbroken stretches to arrive dark, and the beach1c
  glow lit every moving front alike. Where there is any foam the glow is as before. Cost if wrong: weak waves now
  light the screen less than in beach1c (wave 1 in the clip is mostly dark).
- **Slower by gravity and backwash friction, not by a clock.** Scaling gravity keeps the water's shapes and only
  slows them. The drain gets extra friction only while water runs back down the face. Cost if wrong: the run-up
  also reaches 10 % less far, and the thin film lingers a little longer on the sand.
- **The scripted pointer is the same as beach1c, as the brief says, so the crossings moved.** The waves now arrive
  later and slower. The finger crosses a draining film at 6 to 7 s and the third sheet while it is arriving at
  17.8 to 19.3 s (16 to 23 mm deep under the finger), as before. But at 0 to 2 s it is on a 1 mm film; the first
  sheet does not reach it, and the fourth has not reached it by 25 s. I did not re-time the keys.

Suggestions: none built.

## Concerns

- The first crossing of the pointer now happens on a film, not an arriving sheet (above). Re-timing four keys
  would fix it, if the director wants the old choreography.
- Some waves are mostly unbroken (wave 1 in the clip). That is the brief's "dark, unbroken water", but a run of low
  waves would make the screen quiet for a while. The height range is unchanged from beach1c.
- The angle varies with the random pick: across seven waves in a 60 s run I read 3 to 15 degrees at the shoreline, one under 5.
  I raised the smallest skew after that run; the four in the clip are 5 to 12 degrees.
- Camera 2 is the only camera measured through a whole clip.

Noticed: camera 5 (`?camera=5`) sees the whole 5 m edge, so it shows the skew turning round: each crest comes in as
a broad bow rather than a straight slant. Out of scope; the camera is now 2 m.
Pushed and clean: yes, `beach-sketch` pushed; no local changes besides this task's files.
