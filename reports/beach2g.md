# Report beach2g

Status: done with concerns
Board commit: fc8fdff (brief), correction ab8dbf4 (the crab hangs out too)
Work commit: see the push line (the commit that adds this report)
Files changed: `Tools/beach-sketch/` only: `crab-body.html`, `crab-mind.js`, `crab-test.js`, `swash-test.html` (a framing
parameter only), clips and logs in `clips/`, stills in `stills/`.
Observed before editing: e012e86. At this camera the run-ups reached the screen's bottom edge (2.52 to 2.73 m against a
bottom at 2.60). The burrow sat on that edge, read as two lobes, and the crab hid or peeked 20 to 35 % of the time.

## What was built
- **The dry band, by framing:** the swash test takes `?shore` (metres of beach from the screen's bottom up to the still
  water line). The crab page passes 1.43, so the view starts at y 1.73 and the bottom is at 3.03 m. The sim is
  untouched: its still water line, bed and waves are the same, and only where they sit on the screen moves.
- **The burrow** (`burrowCells`), at x 2.45, y 2.90, radius 7 cm (the shell's width):
  - a round black opening, its outline from 4 × 4 samples a cell;
  - a crest of dim lit tiles on the light side (top left), with loose bright sand beyond it, and shade on the far side;
  - a fan on one side only, seaward and a little to the right, densest at the lip, its light side brighter;
  - three to six sand balls (`●`) round the fan's edges.

  The fan has a `fresh` amount: +0.1 per load flung, settling back to 0.3 over minutes (τ 150 s). Its cells are redone
  only in a box round the burrow, and only when `fresh` moves by 0.04.
- **The mind** (`crab-mind.js`):
  - **Rest is now hanging out:** 10 to 24 s at the mouth or on the dry sand (or it walks up there first). Its eyes turn
    1.5 x slower, it settles lower over 5 s, now and then gives one eye a wipe, and keeps the leg shuffles and small
    turns.
  - **New states:** dig (in the hole, sand flicked out), haul (out with a load held under the body), fling (the load
    thrown on the fan with a kick of that side's legs, the grains skidding out), wander (legs along the dry band) and
    groom (each eye wiped in turn, the eye folding down, then the mouth).
  - **The choice:** `choose()` picks by five wants (food, upkeep, look about, clean, sit), never the same twice
    running. Feeding trips are the old forage.
  - **Unchanged:** reactions, nerves and the REACT table, except shorter hides (Rulings).
- **The body:**
  - the load is a clump of dim grainy tiles at the back corner on the burrow's side;
  - the claw rises to the eye when grooming;
  - a pool of 16 thrown grains.
- **Tests:** `crab-test.js` logs time per state, the shares (hanging out, busy, hidden or peeking, reactions), water
  ducks and flings. It adds `scene('dig')` and `burrowStills()`.

## Checks
- **Reach, 240 s per seed, `?shore=1.43`** (`clips/dry-band-reach.json`): the highest run-up per column, x 1.55 to
  3.45, is 2.50 to 2.725 m for both seeds. The top is 2.725, 30.5 cm above the bottom (3.03).
  - At the burrow's column (2.45) the top is 2.55, which is 28 cm below the hole's lip.
  - Resting at the mouth, the crab's cells span rows 46 to 59 of 62, so it is fully on screen
    (`stills/crab-life2-settle.png`).
- **Time per state** (`clips/crab-life2-seed*.log.json`):

  | Run | Hang out | Busy | Hidden or peeking | Reactions | Water ducks | Startles / scares |
  |---|---|---|---|---|---|---|
  | A, 120 s | 31 % | 62 % | 0 % | 7 % | 0 | 14 / 0 |
  | B, 120 s | 42 % | 52 % | 0 % | 6 % | 0 | 10 / 0 |
  | A, 360 s | 38 % | 49 % | 5 % | 8 % | 0 | 36 / 2 |
  | B, 360 s | 34 % | 52 % | 5 % | 9 % | 0 | 28 / 2 |
  | A, 120 s, 30 fps | 35 % | 41 % | 13 % | 12 % | 0 | 9 / 2 |
  | A, 120 s, 15 fps | 41 % | 49 % | 4 % | 5 % | 0 | 8 / 1 |
- **Burrow stills** at viewing size, in colour and grey. Each strip runs: empty, peeking, digging (in), hauling the
  load, flinging. The files are `stills/crab-burrow.png` and `-grey.png`, and the zooms `crab-burrow-zoom.png` and
  `-zoom-grey.png`. In grey it reads as a round dark hole with a lit crest on one side and sand fanned on one side.
- **Clips** (x264 `-crf 16 -preset slow -tune animation`, 1800 × 1170, 60 fps):
  - `crab-life2-seedA.mp4`: 46.7 MB;
  - `crab-life2-seedB.mp4`: 36.2 MB;
  - `crab-scene-dig.mp4`: 11.5 MB, three loads, then a scare at the mouth, hide, peek and back to digging.

  All are under 50 MB. Beats for seed A are in `stills/crab-life2-seedA-beats.png`.
- **Speed rule:** the drawn peak is 0.633 to 0.65 m/s at 60 fps and 0.65 at 30. At 15 fps it is 0.39 (sim frames) and
  0.36 (drawn frames), with no dash.
- **`cellKinds(60)`:** 1,397,484 cells, **0 other**.
- **`swash-test.html` alone** (no `?shore`): byte-identical to e012e86, 6 frames, 120 steps apart, seed 7, DPR 1
  (SHA-256 of the pixels).

## Seed A, beat by beat (`clips/crab-life2-seedA.mp4`)
- **0 to 7 s:** a startle, a short sit, then it digs: in the hole with sand flicked out, out with a load, a fling on
  the fan.
- **7.7 to 26 s:** down to the wet band to feed. It steps back from two run-ups (startled once), edging down after the
  drain, then walks home.
- **28 s, the far, slow pass:** it is walking home and settling at the mouth. The code turns the eyes toward a pointer
  within 0.8 m that is moving; I did not measure this separately.
- **29.7 to 52.6 s:** hangs out at the mouth for 23 s, broken by two small startles: eyes turning, settled low, a leg
  shuffle, an eye wipe. Then a groom.
- **54.7 to 73 s:** feeds again; a startle, step backs from run-ups.
- **74.5 s, the near, fast pass:** it is wandering in the wet band. It freezes 1.5 s, then carries on. It was not
  nervous (0.35), so there was no run home.
- **74 to 86 s:** wanders up the band with startles, then goes home.
- **89 to 106 s:** three loads: dig, haul, fling, each time back to the mouth, with startles in between. The fan grows.
- **106 to 120 s:** hangs out at the mouth.

## The lean budgets (page section 8)
- **Frame time, 2560 × 1440, DPR 2** (median / p90 in ms, two benches each):

  | | Water alone | Crab: rest | walk | dash | life |
  |---|---|---|---|---|---|
  | 60 fps | 2.45–2.58 / 4.01–4.14 | 2.65–2.81 / 4.04–4.38 | 2.67–2.85 / 3.92–4.34 | 2.73–2.77 / 4.20–4.24 | 2.63–2.80 / 4.19–4.30 |
  | 30 fps | 3.34–3.37 / 5.12–5.18 | 3.64–3.70 / 5.33–5.42 | 3.59–3.71 / 5.27–5.39 | 3.63–3.66 / 5.31–5.40 | 3.51–3.71 / 5.28–5.39 |
  | 15 fps | 5.31–5.41 / 7.14–7.26 | 5.53–5.64 / 7.36–7.43 | 5.49–5.61 / 7.25–7.35 | 5.46–5.58 / 7.35–7.39 | 5.54–5.57 / 7.33–7.40 |

  - Medians add 0.1 to 0.35 ms: **met**.
  - p90 adds at most 0.3 ms. The water alone's p90 is higher today than in beach2f (4.0 against 2.6): the machine is
    noisier, not the crab.
- **Mind and read-back, CPU** (ms per sim step):

  | | Mind | Read-back | Per drawn frame |
  |---|---|---|---|
  | 60 fps | 0.021–0.035 | 0.068–0.089 | about 0.12 |
  | 30 fps | 0.016–0.019 | 0.047–0.063 | about 0.16 |
  | 15 fps | 0.008–0.010 | 0.025–0.032 | about 0.16 |

  Under 0.2 ms: **met**.
- **At rest it costs less:** at 60 fps, 99 full paints and 201 eye-only paints in 300 frames. Mean paint is 0.24 ms
  at rest against 0.38 to 0.48 moving. **Met.**
- **No garbage** (heap sampling, 20,000 frames after 3,000 warm, bytes a frame):
  - this build: body 81 to 341, mind 86 to 157, read-back 4;
  - **e012e86 measured the same way today:** body 214 to 293, mind 72 to 138.

  So it is the same "close, not zero" as beach2f, from V8 boxing doubles at calls it does not inline. beach2f's
  smaller figures came from a different run setup. The new code adds no per-frame allocation: it uses fixed pools
  and typed arrays.
- **Small read-back:** 32 × 32, unchanged. **Met.**
- **Size:** the mind is 464 lines, 400 without comments; the weaver is 391. That is a little over "about the weaver"
  with 17 states, and it stays table-driven. The page is 981 lines with the burrow, load and grains, and the test file
  is 352.
- **Portable:** plain numbers. The grains and fan are fixed pools.

## Rulings
- **Dry band by framing, not by moving the sim's shoreline.** It keeps the approved water byte-identical. Moving the
  shoreline toward the inflow edge would make the inflow shallower and change the waves.
  - Cost, and the same either way: the still water line is now 13 cm above the screen's top. The top of the screen is
    the swash zone (bores and lace arriving), no standing sea. A 1.3 m screen cannot hold the sea, about 1.1 m of
    run-up and 30 cm of dry sand.
  - If wrong: change `Y_SHORE` instead, or the camera.
- **Shorter hides, to meet the hidden check:** hide is 1.5 to 5 s (nerve × 0.6), was 3 to 10 (× 1.2). Peek is 1.2 to
  3 s, was 1.5 to 4. If wrong: the burrow cycle is shorter than beach2f's.
- **Hanging out tuned to about a third:** its want grows at 1/4 s and the spells last 10 to 24 s. The 2-minute runs
  land at 31 and 42 %, 6 minutes at 38 and 34 %.
- **Scares in the 2-minute clips: none.** Every new choice shifts the seeded stream, and both seeds' 2 minutes came out
  with no scare. Over 6 minutes there are 2 per seed (0.33 a minute); the scare rate in the code is unchanged.
  - So the clips show no burrow cycle. The dig scene shows a scare at the mouth, hide and peek.
  - If wrong: raise the random scare's rate (one constant), or pick a different scripted near pass.
- **The fan points seaward and 17° right,** so the crab resting at the mouth does not cover all of it.

## Suggestions
- `suggestion`: when a haul is interrupted, drop the load as a spill of grains (today it simply goes).

## Noticed
- The beach2f scene clips (`crab-scene-late-wave` etc.) use the old framing and burrow, and were not re-recorded (not
  in this brief).
- The 60 fps p90 of the water alone has risen to about 4 ms on this machine since beach2f. Same code, so the cause is
  likely the machine.

Pushed and clean: yes (see the push line).
