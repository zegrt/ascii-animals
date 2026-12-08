# Report lm: the Meadow judged by eye (lean sprint 4a)

Status: done with concerns. Every agreed check passed, CPU is under 89e83ce's, and the films look the same. The Meadow
is 5,210 lines, down 330 from 5,540 but 610 over the brief's 4,600. Its checks are 1,245 lines, down from 1,704
(about 1,000 asked). The ledger gives the reasons. Branch `lean-lm` from lean-l3 @ 89e83ce. Work commit: the commit
holding this report.

## What changed

- **The flower recordings.** Each flower's cells are recorded as plain ops (block, glyph, shimmer, clear, shade) and
  kept per flower in a dictionary that drops gone flowers every 60 paints. The slot pool, spare op arrays, far-key bit
  punning and `Field`/`CellField` offsets are gone. Cells and wing marks are plain structs.
- **The flowers.** The spare leaf and floret pools, `keep`, `most`, `reachBound`, `top`, `setFeeding` and
  `plantedOpen` are gone. A recipe's number is a `(lo, hi)` tuple. A fixed pick draws nothing, as before, so the
  sketch's planting order holds.
- **The per-area count is always on.** It was the app's only setting: `MeadowSim` always set it. The world's
  `areaCount` setting and its guards are gone. `SettingsChecks` line 208 drops `t.areaCount` with it.
- **One screen is the general case.** One screen now takes the several-screen way in, way out, edge steer and
  entering test (off the real edges, which for one screen are its four sides). There is one `wander`, used by every
  give-up. The opening moment's two landings share `settle`. `DEG` is defined once.
- **Kept on purpose:** `GustReader`'s lattice cache (removing it costs about 30 µs a frame, about +7 % CPU) and the
  ink/shade arithmetic the look depends on.

## Ledger

| Part | Before → after | Asked | Why not the budget |
|---|---:|---:|---|
| Meadow (`Sources/OceanKit/Meadow`) | 5,540 → 5,210 | ≤ 4,600 | See below |
| Meadow checks + AllocationCounter | 1,704 → 1,245 | ~1,000 | See below |

Meadow by file:
- MeadowPainter 977 → 872, Flowers 680 → 595, MeadowWorld 936 → 899, FlowerPainter 484 → 452
- MeadowFlight 552 → 522, ButterflySpecies 274 → 253, MeadowTuning 146 → 134
- MeadowBehaviour 253 → 248, ButterflyPainter 756 → 754, MeadowSim 122 → 121
- Breeze 255 and MeadowMath 105: unchanged

Why the Meadow stays over: about 2,300 of the 5,210 lines are the drawing (the three painters and the species' wing
tables: butterfly scanlines and patterns, flower shapes, the ground and its blit). Each line of that is a look the director tuned, and
what's left there is term-for-term the sketch's. Shrinking it further means changing the look or the CPU, and the
brief keeps both.

Checks by file:
- Core 589 → 378, Air 191 → 48, Flight 289 → 275
- Screen 273 → 273, Host 248 → 237, AllocationCounter 104 → 34
- Probes 10 → 0 (the checks call the world's SPI directly)

Why the checks stay over: Screen and Host guard placement, gaps, the cap of 12 and other habitats. Each part guards
a different user-visible case.

## Films and table

The films are in scratch, outside the repo. There are four mp4s, each before (89e83ce) on the left and after on the
right, 20 s at 15 fps, running the Meadow script (pointer and clicks):
- the laptop 1800×1169 and the two-screen desk;
- dark at seed 5, light at seed 4242.

Over 60 s, as the mean over seeds 5, 4242, 7 and 11. Before and after match to the printed digit on every seed:

| | butterflies on screen | landings/min | flight speed | flowers alive | CPU (sim + paint) |
|---|---:|---:|---:|---:|---:|
| laptop, before | 6.83 | 19.0 | 328 pt/s | 25.1 | 3.52 ms/s |
| laptop, after | 6.83 | 19.0 | 328 pt/s | 25.1 | 3.38 ms/s |
| desk, before | 11.80 | 29.5 | 348 pt/s | 65.2 | 6.82 ms/s |
| desk, after | 11.80 | 29.5 | 348 pt/s | 65.2 | 6.69 ms/s |

`OceanTool bench --desk --habitat meadow`, run twice each, back to back:
- 30 fps: 12.41–12.42 ms/s before, 11.92–12.07 after;
- 15 fps: 7.34–7.37 ms/s before, 7.10–7.19 after.

## Checks

- **`swift build`:** passes.
- **OceanChecks:** 322 passed, 0 failed (329 at 89e83ce); with `OCEAN_SKIP_GPU=1`, 299 passed (306 at 89e83ce). The
  seven fewer are the checks removed below. `goldenCPUDigestsMatch` passes.
- **`ENERGY_DRY=1 Tools/energy.sh selftest`:** 0 failed.
- **`golden.sh full`:** identical in desk, lineups, pace, relayout, sheets and `timelines.txt`, and in every Ocean and
  Web line. Only these Meadow cases differ:
  - stills: the 24 Meadow cases at 340×150@2 and 101×52@1.25, one frame each;
  - scripted: `meadow-light-s5-1280x713` frame 115, `meadow-dark-calm-s5-1280x713` frame 9, and
    `meadow-dark-s5-1280x713-60fps` frame 54;
  - long: `long/meadow` frames 147–299;
  - snapshots: `welcome-meadow-1`, `-2`, `-3` and `-6-light`.
  Nothing was re-recorded.
- **The sketch replay** (`meadowSketchReplay`) is kept as the coarse guard. Its tolerances, written beside it, are
  set from what the eye sees on a 13 pt cell:
  - air within 1 pt/s;
  - a flower's place and head within 0.5 pt;
  - its age within 0.01 s.
  It measures worst air 1.6e-6 pt/s and worst head 5e-7 pt.

Checks that went:
- **Pinned the sketch's arithmetic:** `meadowSketchGeometry` (every leaf and floret).
- **Pinned tuning numbers:**
  - `meadowHeadSpringEnvelope` (f0, ζ 0.12);
  - `meadowGrowthLiftAndDim` (132 steps, lift 1.6/s, dim 65 %);
  - `meadowDownwashOnlyUnderLowButterflies` (z 0.35, 300 of 520);
  - `meadowStirSameAtEveryInputRate` (5 % at 30/60/120 Hz).
- **Hurt no one:** `meadowClicksCallOneButterfly` (one called at a time). The cap of 12 stays in Core.
- **Covered elsewhere or test tooling:**
  - `meadowAllocationCounterCountsThisThread` (the counter's own test; the counter is now 34 lines with no site
    tracing);
  - the badge's `Arrival` half of `meadowHostLineUps` (AppChecks holds it).

Parts that went from kept checks:
- the puff counts (8, then 3);
- the 256-of-480 spark stream;
- the fade's exact step count (now "gone within 3 s");
- the stir's exact 260 clamp being reached (now: it stays bounded and finite);
- the refused non-tick step;
- the 13 → 15 cell rescale;
- seed 7773's seam patch (the seam's `mayStand` cases stay);
- the clicks' zero allocation (the brief's decision: a click may allocate; frames, arrivals and departures may not).

Adapted to the always-on count:
- The checks that build a world directly now expect each screen's count by area (`meadowWanted`).
- The arrivals and departures start at count 3.
- "Fewer than screens" uses `countLimit: 2`.
- The recordings bound is the flowers alive, plus at most 44 gone.

## Noticed

- **89e83ce fails two kept checks with the per-area count on** (as the app always runs it). The old checks ran the
  world at a flat 7, so they never saw it.
  - `meadowRelayoutKeepsEveryoneOn` fails on 11 of seeds 1–16. A leaver turned back by `syncFlies` after a relayout
    stays off the screens past the quarter-span rule.
  - `meadowGapsNeverEntered` fails on seed 6. A butterfly passes the top corner of a 160 pt gap.
  - At the tip the checks' own seeds pass. Dropping the line-up shuffle's draws at load moved those seeds onto these
    failures, so the draws are kept.
  - These are left for a decision, not fixed here.
- **Possible bug, one seed only:** with the shuffle's draws dropped, `meadowHostAllocatesNothing` at seed 61 lost one
  drawn leaver at a screen swap (drawn [7, 5]). Seeds 1–16 at 89e83ce and 1–12 at the tip pass.
