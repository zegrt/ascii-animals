# Report beach1e

Status: done with concerns
Board commit: 2d02667
Work commit: the commit that adds this report on `beach-sketch` (parent 0664271)
Observed before editing: the brief at 2d02667; beach-sketch at 0664271, the swash test as beach1d left it. In the
  v2 clip the drain was nearly dark: foam on the thin film died within a second or two of the top, and the glow
  needs speed, which the slower drain no longer had. Unbroken water arrived dark, so a low wave barely showed.
Checks run: measure() at 60 and 30 fps at camera 2 (and 60 fps at camera 5 as a guard); bench at 2560 x 1440; the
  pace re-read from the sim; the new clip frame by frame through three full waves; stills at full size and in
  greyscale, mid-drain next to the same moments in v2; the light in the drain measured from the clips (beach1c, v2,
  v3).
Target check: Chromium (the preview browser) at the director's laptop size, 1800 x 1169, DPR 1; the app itself was
  not launched (sketch only).
Files changed: `Tools/beach-sketch/swash-test.html`, `Tools/beach-sketch/clips/swash-camera2-v3.mp4` (new), this
  report. The old clips are kept as they were.

## What changed

The angle, peel, foam by breaking, `?wave`/`?drain`, the sand texture and the smoothing are beach1d's code.

- **Lace that slides back (Do 1).** Foam on the thin film at the top of the run-up (under about 1 cm of water) now
  lasts 5 s instead of 2 to 3, and loses less to the constant fade. It rides the drain back down, so it streaks,
  opens into holes and thins as it goes. Nothing is drawn on top: it is the same foam, kept alive longer.
- **Glow at the slower pace (Do 2).** For water going back down the sand above the still water line, the glow's
  speed is divided by `drain` (0.6), so the draining film lights up as it did at beach1c's pace. The gain is
  unchanged. Water coming in, and anything below the still water line, is as before.
- **A wet sheen (Do 3).** Sand the water has just left stays a little lighter (towards the film's colour) and fades
  back to wet sand over about 4 s. It only exists on the beach face, above the still water line. It adds a fifth
  of a step to the cell's light, so at most the first glyph step; thin foam is always brighter.
- **A ragged edge, in the sim (Do 4).** The beach face now has shallow runnels, about 2.5 mm deep, made of three
  waves along the shore (22, 14 and 9 cm apart) that bend and drift slowly. They are added to the bed once a frame,
  so the water itself runs ahead in tongues where the sand is lower and lags where it is higher, and the pattern
  changes from wave to wave. They fade out below the still water line. No drawing change.
- **A faint glow on every wave (Do 5).** On the sand, the front of unbroken water now glows at 30 % of the white
  water's glow (beach1d: 10 %), so every wave shows its edge coming in. Broken stretches are as bright as before.
- **The pointer (Do 7).** The scripted pointer was re-timed: it now crosses the first sheet while it runs up, then
  that sheet's drain, and the third sheet as it arrives.

## Measured pace

Unchanged by the runnels. The twelve run-ups of beach1d's table (four waves at x 2, 2.5 and 3 m), read the same
way: run-up 22.2 s in total (beach1d 22.2 s), drain 35.05 s (35.0 s), reach 5.98 m (5.97 m).

## Clip (Do 7)

`clips/swash-camera2-v3.mp4` (4.4 MB): 26 s, 1560 frames, 60 fps, H.264, padded to 1800 x 1170 as before. Same
seed and warm-up; rendered frame by frame from the sim. The pointer, read from the sim under it:

- 3.4 to 4.0 s: through the first sheet as it runs up, 19 to 26 mm deep.
- 6.25 to 8.25 s: across its drain, 1 to 3 mm, going back at 0.13 to 0.19 m/s.
- 18.25 to 20 s: through the third sheet as it arrives, 15 to 31 mm deep.

## Watched

I can't play a video in real time. I looked at the clip's frames at 0.2 s steps through each arrival and 0.4 s
steps through each drain, three full waves (about 2.5, 9.5 and 17.5 s), and at greyscale stills
(`look.viewing-size`). Please play it at full speed.

1. **Wave 1, arriving about 2.8 s.** A low wave. The whole front shows now: a dim lit edge across the screen, with
   two grey-lit clumps where it breaks. The edge is ragged, a few cells of tongues. The drain (4.6 to 8 s): the lace
   breaks into diagonal streaks and holes and slides back up the screen, thinning; behind it the sand stays a
   lighter grey for a few seconds and goes dark in tongues as it dries. The screen is near dark by 8.5 s.
2. **Wave 2, arriving about 9.4 s.** Breaks in three or four stretches with dimly lit water between them. At the
   top of the run-up the front is clearly tongued (11.0 to 11.2 s). The lace slides back in broken lines
   (11.4 to 12.6 s), then the film goes back in fingers with dark sand showing between them, the sheen fading
   behind (12.6 to 14.6 s).
3. **Wave 3, arriving about 17.4 s.** The steepest angle; it peels right to left. The unbroken left part comes in
   as a faint lit edge, the right part breaks bright. The drain is the busiest: lace in loops and holes from 19.8 s,
   sliding back and thinning until about 23 s, the lighter sand behind it until about 24 s.

- **Greyscale:** the drain reads as grey lace over a dark-grey film; the dried sand behind is near black.
- **Mid-drain next to v2, at 12.6 s and 20.8 s:** v2 is a dark film with a few scattered glyphs; v3 has the lace
  streaks, more lit glyphs across the film and the lighter sand behind.

**The light in the drain,** measured from the clips. The measure is the whole frame's brightness above its own
background (8-bit grey, averaged over the frame), so it counts lace, glow and sheen together:

| | beach1c | v2 (beach1d) | v3 |
|---|---|---|---|
| wave 2: brightest moment | 7.7 | 4.3 | 3.7 |
| wave 2: the 4 s after it | 3.1 | 2.5 | 2.9 |
| wave 3: brightest moment | 9.7 | 7.2 | 6.4 |
| wave 3: the 4 s after it | 5.1 | 4.7 | 5.5 |

So the drain now carries about as much light as at beach1c, and stays below the arrival. Wave 1 is left out: the
clip starts inside the previous wave's drain.

## Checks

Smoothness, `__swash.measure(fps, 26)` from a fresh load each run, final code, 1800 x 1169, seed 7, from 16 s,
scripted pointer on:

| camera | fps | jumps a second | flicker | cells changing per frame (mean / p90 / max) |
|---|---|---|---|---|
| 2 | 60 | 0 | 0.2 % | 8 % / 15 % / 25 % |
| 2 | 30 | 0 | 0.2 % | 13 % / 20 % / 31 % |
| 5 | 60 (12 s) | 0 | 0.1 % | 3 % / 6 % / 6 % |

A little more changes per frame than at beach1d (7 / 14 / 24 % at 60 fps), from the lace moving through the
drain.

Frame time at 2560 x 1440, DPR 2, camera 2: median 2.5 ms, p90 2.7 to 2.8 ms, max 3 to 6.4 ms over three runs of
300 frames (beach1d: 2.3 ms median). The bed pass is the extra.

## Rulings

- **The runnels are in the bed, not in the inflow.** A bed that varies makes the tongues where the water is
  thinnest, which is where the edge is, and it lets them shift over time. Cost if wrong: they are on the face only;
  the inflow is unchanged.
- **The faint glow and the drain's speed scaling only apply above the still water line.** With these and the sheen
  on everywhere, the dim shallows gave cell jumps at 30 fps (2 in 26 s); keeping all three to the face removed them.
  The brief's "moves over the sand" is the face anyway.
- **The sheen lives in the wet value above 1**, so the sim carries it and the drawing only reads it. It is limited
  to the beach face for the same reason.
- **The foam fed at the run-up's front is beach1d's.** Raising its floor to show unbroken waves made foam
  everywhere and lit every front fully, which undid the pieces. The faint glow does that job instead.
- **The pointer was re-timed,** as Do 7 asks; the keys after 8.6 s are unchanged.

Suggestions: none built.

## Concerns

- **One clump in wave 1's drain** (5.6 to 6.6 s, left of centre) is a dense patch of grey tiles about 8 cells
  wide, more a blob than lace. It is probably foam the pointer churned at 3 s, carried up and left on the film.
- **The sheen may read as water.** It takes the thin film's colour, so the lighter sand behind the drain could look
  like the film lasting longer rather than sand that is wet. Whether it reads as one or two steps needs the
  director's eye at full speed.
- **The drain's light measure is the whole frame,** not the glow alone; the lace does part of the work.
- **The arrivals are a little dimmer than v2** in that measure (3.7 against 4.3, 6.4 against 7.2). The runnels
  change the flow, so the waves are not identical; by eye the arrivals look the same.
- Camera 2 is the only camera watched through a whole clip.

Noticed: nothing new outside the brief. (Camera 5 still shows the skew turning round, as in beach1d.)
Pushed and clean: yes, `beach-sketch` pushed; no local changes besides this task's files.
