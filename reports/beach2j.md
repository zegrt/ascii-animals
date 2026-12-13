# Report beach2j

Status: done with concerns
Board commit: 15a2863 (brief)
Work commit: the commit that adds this report on `beach-sketch` (parent d15556d)
Files changed: `Tools/beach-sketch/swash-test.html`, `clips/dry-berm-40.mp4`, `clips/dry-camera-25.mp4`,
  `clips/dry-side-by-side.mp4`, `clips/dry-options.json` (every number below, per row and per seed),
  `stills/dry-sheet.png` (all under `Tools/beach-sketch/`), and this report.
Observed before editing: d15556d. Without a berm, run-ups reach a median of 0.65 to 0.73 m up the beach and the
  highest reaches 1.18 m (seeds 7 and 12). At 40 % the screen's bottom is 0.78 m up, so the whole beach on screen is
  swash.

## A: the berm, camera at 40 % (`?shore=0.779&berm=1`)

- **The bed only.** The face steepens over the 0.3 m below the crest (to tan β 0.42 just under it). The crest's
  highest point is 0.56 m up on average. Behind it the top slopes back down at tan β 0.015.
  - The crest wanders slowly along the shore (0.52 to 0.60 m). It has beach cusps about 0.5 m apart: rounded bays
    and pointed horns, whose depth and spacing change over tens of seconds.
  - The dry sand behind the crest drinks a spill 16 × faster than the wet face, about 8 mm/s.
  - Nothing draws the ridge, and the sea, the breaking and the flash are the same code.
- **Where run-ups end** (seed 7 / 12):

  | | seed 7 | seed 12 |
  |---|---|---|
  | median | 0.45 m | 0.425 m |
  | 90th percentile | 0.575 m | 0.525 m |
  | highest | 0.75 m | 0.70 m |
  | median stop below the crest | 10 cm | 13 cm |

- **Spills over the crest:** 12.3 % and 7.0 % of run-ups (9.6 % on average). They go a median 5 cm past the crest, and
  at most 18 cm.
- **Dry band at the bottom**, over 2 minutes from the clip's start, then minutes 2 to 4 ("settled"):

  | | seed 7 | seed 12 | settled, seed 7 / 12 |
  |---|---|---|---|
  | never wet | 0 cm | 0 cm | 0 cm |
  | wet under 1 % of the time | 23 cm | 27 cm | 25 / 25 cm |
  | wet under 5 % of the time | 31 cm (24 %) | 34 cm (26 %) | 34 / 34 cm |
  | sand reads dry over half the time | 21 cm (16 %) | 17 cm (13 %) | 17 / 15 cm |

  - "Never wet" is 0 cm because the biggest spill touches a cell of the bottom row now and then (0.02 to 0.13 % of
    the time).
  - The bottom row reads dry 86 to 95 % of the time. Wet sand left by a spill dries back over about 2.5 minutes, as
    today.
- **Breaks above the screen:** 5.1 % and 4.8 % of breaks, the same as 40 % without the berm (5.1 / 4.6 %). At the
  approved 45 % it is 2 %.

## B: camera only at 25 % (`?shore=0.97`, the beach unchanged)

- **Run-ups:** as today. Median 0.73 / 0.65 m, highest 1.18 / 1.13 m, against the screen's bottom at 0.97 m.
- **Dry band:** never wet 0 cm. Settled, the band wet under 5 % of the time is 17 / 10 cm and the band wet under 1 % is
  0 cm. **No row reads dry**: the bottom row looks dry only 13 % of the time. Run-ups cover it 1 to 2 % of the time,
  which is often enough that the sand never dries back (it takes minutes).
- **Breaks above the screen:** 28 % and 23 %. Half of all breaks happen by row 3 to 5 of 62.

## Show

- **Clips:**
  - `clips/dry-berm-40.mp4` (12.7 MB) and `clips/dry-camera-25.mp4` (20.3 MB), each 1800 × 1170.
  - `clips/dry-side-by-side.mp4` (32.5 MB, 3604 × 1170): A on the left, a 4 px divider, B on the right, at the same
    moments.
  - All three: 30 s, 60 fps, seed 7, true brightness, x264 `-crf 16 -preset slow -tune animation`. Every frame was
    stepped and rendered, then encoded once from a lossless capture.
- **`stills/dry-sheet.png`:** A and B at two moments (lifted × 2.5), and the wet share per row for A, B and the
  approved 45 %.
- **Watched:** I can't play a video in real time. I looked at frames once a second through both clips, and at the
  sheet. Please play them at full speed.

## Checks run

- **Without `?berm` the page behaves as d15556d:** passed. At 45 % and 25 %, seed 7, over 20 s rendered every frame,
  the picture's hash every second and the sim state at the end are identical to d15556d's. The shader text and the
  bed are unchanged when the berm is off.
- **The water above the berm unchanged:** passed for the sea and the breaking, with a concern for the swash (see
  Concerns). Measured against 40 % without the berm, same seeds:
  - Breaks per row: 95 % fall above the still water line in both. Summed over all rows, the per-row difference is
    6 to 9 % of breaks.
  - Breaks above the screen: the same.
  - Lit share in the break zone (rows 0 to 18): within the run-to-run noise (−5 % to +21 % per row).
  - Sea depth: within 1 to 2 % at each sample, and 6 % just seaward of the still water line.
- **Frame time:** Chrome headless, ANGLE Metal, Apple M5 Pro, 1800 × 1169 at DPR 2, seed 7. Each figure is 3 runs of
  1,200 frames with the GPU flushed after each frame, measured twice.

  | | median | p95 | max |
  |---|---|---|---|
  | A (berm, 40 %) | 2.2 ms | 3.9 to 4.0 ms | 4.3 to 4.5 ms |
  | beach2i at 45 % / 40 % (d15556d) | 2.2 ms | 3.9 to 4.1 ms | 4.4 to 4.7 ms |
  | B (25 %) | 2.2 ms | 3.9 to 4.0 ms | 4.4 to 4.9 ms |

- **Measures:** as in beach2h (wet share) and beach2i (breaks, run-ups), 2 minutes from the clip's start, seeds 7
  and 12. How each is read is in `clips/dry-options.json` under `how`.

## Rulings

- **Clips start 2 minutes in (`warm=136`), not 16 s.**
  - On a fresh start all sand above the water is dry. In the first 30 s, B's bottom still shows sand no run-up has
    reached yet, which it then loses (bottom row reads dry 31 % early, 13 % settled).
  - Starting 2 minutes in shows each beach as it stays. The dry-look numbers are given for both windows.
  - Cost if wrong: re-record from 16 s, one command.
- **The spill rate is tuned as the share of all run-ups passing the crest.** It is 9.6 % across both seeds (12.3 % and
  7.0 %), for "about one in ten".
- **Faster soak on the berm's top** (16 × `K.KINF`, behind the crest only). At the face's rate, spills ran up to 17 cm
  over the top, so not "a little". This is a property of the bed: the berm's top is dry sand.

## Concerns (for the director)

- **On the berm the run-ups are shorter and dimmer.** They stop on the steep face at about 0.45 m instead of
  climbing 0.7 m. From about 10 cm seaward of the still water line inward, A has 25 to 35 % fewer lit cells than 40 %
  without the berm (face rows lit share 0.24 against 0.36, seed 7). The bright tiles running up the sand that B shows
  are mostly gone in A. This is the berm working, not a change to the water code, but the swash looks different.
- **The dry sand is only a little paler than wet.** At true brightness the dry band averages luminance 5.2 of 255
  against 3.9 for wet sand, with sparse grains up to 25. That is today's look, kept as the brief asks. It may read as
  dark more than dry. See Suggestions.
- **A gives a dry-looking band of 15 to 21 cm, near the aim of 20 cm, but not a never-wet one.** The biggest spills
  still wet a few cells of the bottom row, 0.02 to 0.13 % of the time. A higher crest or a lower camera would clear it.
- **B gives no dry-looking sand.** Its sand is wetted often enough that it never dries back, and a quarter of the
  breaks are above the screen.

## Suggestions

- **suggestion:** make dry sand a touch paler or grainier (today it is 5, 5, 6 with 15 % grain). This affects the look
  everywhere and is not built.

## Noticed

- `crab.html` and `crab-body.html` load `swash-test.html`. With no `berm` in their URL they are unchanged.
- Tuning knobs, used only with `?berm=1`: `?crest`, `?bermface`, `?bermback`, `?soak`. The debug-only helpers
  `bedRow()` and `bermLine()` (the crest line) are what the run-up and spill numbers use.
- The capture and measurement scripts are scratch tools, as in beach2h and beach2i. They are not committed.

Pushed and clean: yes (see the push line).
