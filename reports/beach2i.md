# Report beach2i

Status: done with concerns
Board commit: 1649bb4 (brief), 53638d4 (stills first), c808561 (the two suggestions), e566d66 (go for the rest)
Work commit: the commit that adds this report on `beach-sketch` (parent 6a98e17)
Files changed: `Tools/beach-sketch/swash-test.html`, `stills/break-first.png`, `stills/break-sheet.png`,
  `clips/break-45.mp4`, `clips/break-45-before.mp4`, `clips/break-40.mp4`, `clips/break-rows.json`,
  `clips/break-shore.json` (all under `Tools/beach-sketch/`), and this report.
Observed before editing: 577c8e8 at `?shore=0.714` (45 %). Waves are fed in as a bore that rises in 0.15 s, with foam
  and glow put in at the inflow edge. At this framing the bores light up only faintly, from about the top third down.

## What changed in the water

- **Unbroken in (Do 1).** Each wave comes in as a smooth swell: its rise starts flat and takes 0.9 s (at `?wave=1`).
  - Its peak height is the old bore's, wave by wave. The skew, crest variation and intervals are the same code and
    the same random draws, so the waves arrive at the same times as today's.
  - It carries 0.7 × the old bore's water. At 1.0 × the run-ups reached 13 to 20 % farther, because a swell that
    breaks late loses less on the way in than a bore that broke at the inflow edge. That is the swell tuned, not the
    shore.
  - No foam or glow is put in at the inflow edge.
- **Breaks where the depth says, in pieces (Do 2).**
  - A stretch breaks where its height (crest over the water just ahead) reaches 0.7 to 0.9 of the still depth, times
    its own threshold factor, and its face is steep.
  - The factor varies slowly along the shore, from 1 to 2.2, in pieces about 0.5 m long that change about once a
    wave. So one stretch breaks out in the deeper water while its neighbour rolls on dark and breaks closer in.
  - Foam just behind the face keeps a broken stretch breaking all the way in.
- **The break is the light (Do 3).** Out at sea only broken water lights up. The unbroken swell gets a tenth of the
  stirred glow and flashes: a dark band with a faint rising ridge and the odd sparkle.
  - A stretch that has just broken flashes: its front, and the wave's body up to 25 cm behind it, light up. The band
    is deep enough for the cells' 0.2 s ramp to follow.
  - The flash fades as the bore runs into the shallows, leaving a dimmer, flickering front all the way in.
  - Only water coming in flashes. The backwash running out into the next swell makes a steep front too.
  - On the beach face, everything is as before beach2i.

## The shore (Do 4): within 10 %

Measured at 45 %, seeds 7 and 12, 2 minutes each from the clip's start, today (577c8e8) against the new water, with
the same code and settings. All numbers are in `clips/break-shore.json`.

| | seed 7 today | seed 7 new | | seed 12 today | seed 12 new | |
|---|---|---|---|---|---|---|
| run-up reach, mean (m above the still water line) | 0.736 | 0.752 | +2.2 % | 0.656 | 0.667 | +1.7 % |
| run-up reach, highest | 1.125 | 1.175 | +4.4 % | 1.05 | 1.125 | +7.1 % |
| front speed, mean (m/s) | 0.391 | 0.401 | +2.6 % | 0.342 | 0.361 | +5.6 % |
| drain time, mean (s) | 3.79 | 3.53 | −6.9 % | 3.65 | 3.50 | −4.1 % |
| interval between run-ups, mean (s) | 8.55 | 8.52 | −0.3 % | 7.84 | 7.96 | +1.5 % |
| interval, 10th to 90th percentile (s) | 6.5 to 10.15 | 6.5 to 10.3 | | 6.6 to 9.1 | 6.75 to 9.05 | |
| run-ups counted | 277 | 279 | | 290 | 287 | |

How each number is read:

- **The wet edge:** the first point landward of 1.4 m where the water is under 1 mm deep. It is read down 20 columns
  (x 1.55 to 3.45 m), 20 times a second.
- **A run-up:** the edge rising at least 0.25 m from its lowest point. Its reach is the top above the still water
  line.
- **Front speed:** the edge's speed from 0.1 to 0.5 m above the still water line.
- **Drain:** the time from the top until the edge is 80 % of the way back down.
- **Rhythm:** the time between run-ups at a column.

## Where the waves break, and what lights up

Breaks per screen row at 45 %, over 2 minutes, seeds 7 and 12, are counted on the GPU (`__swash.onsetStart`, debug
only). Every row is in `clips/break-rows.json` and on the sheet's chart.

| | seed 7 | seed 12 |
|---|---|---|
| above the screen's top (still inside the sim) | 2 % | 2 % |
| by row 6 of 62 (10 % down) | 9 % | 9 % |
| half of the breaks by | row 16 (26 % down) | row 18 (29 % down) |
| 90 % by | row 21 (34 % down) | row 23 (37 % down) |
| below row 28 (about where the still water line is) | 0.01 % | 0.04 % |

- **Earlier than the brief's estimate.** The brief expected breaks in the top 10 to 15 %. Stretches at a factor of 1
  break there, but the varying threshold (the second still, approved) pushes the others farther in. That spread is
  what makes the pieces.
- **The break is the brightest light on screen.** The brightest cell per row over the 2 minutes is 2.1 to 3.0
  (seed 7) and 2.1 to 3.5 (seed 12) in the break rows (13 to 27), against 1.2 to 1.9 on the swash and beach face
  (rows 31 to 62).
- **Nothing lit above the break line except the swell's ridge and sparkles.**
  - A lit cell is one whose light without sparkles reaches 0.14, where the light glyphs start. 1.9 % (seed 7) and
    1.6 % (seed 12) of lit cell-samples had no broken water, and no wet beach face, under them in the last 4 s.
  - Nearly all of those are ridge light (1.8 and 1.5 %): the swell's soft rising ridge, which the brief keeps.
  - Leaving ridge light out, it is 0.13 and 0.06 %.
- **The inflow edge is dark.** Over 2 minutes and both seeds there is no foam within 0.5 m of it. Glow peaks at 0.02
  to 0.03, under a fifth of the light-glyph threshold.

## Clips and stills

- **Clips:** `clips/break-45.mp4` (19.9 MB), `clips/break-45-before.mp4` (today's water at the same framing, 12.9 MB) and
  `clips/break-40.mp4` (`?shore=0.779`, 20.6 MB). Each is:
  - 30.0 s, 1,800 frames, 60 fps, seed 7, true brightness;
  - x264 `-crf 16 -preset slow -tune animation`, yuv420p, 1800 × 1170 (padded by one row from 1169);
  - stepped and rendered every frame.
- **`stills/break-sheet.png`:** one wave (seed 7, about 24.3 s) at five moments (swell, the first stretch breaking,
  more stretches breaking farther in, the flashes, rolling in), at true brightness and lifted × 2.5, with the
  breaks-per-row chart for both seeds.
- **`stills/break-first.png`:** the second still, as the director saw it.
- **Watched:** I can't play a video in real time. I looked at the 45 % clip at 1 s steps through all 30 s, at the
  sheet's five moments of the 24.3 s wave, and at single frames of the 40 % clip. Each wave breaks in pieces at
  different distances, each piece flashing, then rolls in dimmer. Please play them at full speed.

## Checks

- **Shore within about 10 % at both seeds:** passed. The largest change is the highest single run-up at seed 12,
  +7.1 %.
- **No foam or glow at the inflow edge, nothing lit above the break line except sparkles:** passed, with the ridge
  light noted above.
- **Frame time** on Chrome headless (ANGLE Metal, Apple M5 Pro) at 1800 × 1169, DPR 2, seed 7, 45 %. Each measure is
  3 runs of 1,200 frames, the GPU flushed after each frame, measured twice:

  | | median | p95 | max |
  |---|---|---|---|
  | today | 2.0 ms | 3.8 ms | 4.1 to 4.2 ms |
  | new | 2.2 ms | 4.0 ms | 4.4 to 4.7 ms |

  The +0.2 ms is the breaking test's extra reads in the dye pass. The sim's size is unchanged.

## Rulings

- **"Height" counts the trough just ahead of the crest** (up to 7.5 cm, the backwash's setdown included), and the
  flash measures it up to 15 cm ahead so the wave's body counts too. Cost if wrong: the breaks would sit a little farther in.
- **The sheet's wave is seed 7's at about 24.3 s,** the same wave as the stills, so the two can be compared.

## Concerns

- **Breaks spread over the top third, not the top 10 to 15 %.** This follows from the pieces at different distances
  that the director approved. A smaller `K.brkVary` (now 2.2) would pull them up and make the pieces less distinct.
- **The 40 % clip is shown, not measured.** The rows and the shore were measured at 45 % only, as the brief asks.
- **The rise is slower:** the edge's rise from its lowest point to the top takes 7 % (seed 7) and 6 % (seed 12)
  longer. It isn't one of the four shore measures, but it shows the swell's gentler front.

## Suggestions

None.

## Noticed

- `crab.html` and `crab-body.html` load `swash-test.html`, so their water changes too.
- `?rise` and `?vol` are kept as tuning knobs. `__swash.onsetStart`/`onsetRead` (debug only) add up where waves
  break. `bench()` now also returns p95.
- The measurement and capture scripts are scratch tools, as in beach2h, and not committed.

Pushed and clean: yes (see the push line).
