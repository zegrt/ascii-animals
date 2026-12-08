# Review lm

Reviewed commit: f0d9274a92470cdcff768ac859916f3d8faad31d

[Brief](../briefs/lm.md) · [Step back](../docs/plans/2026-11-30-lean-sprints.md#step-back-2026-12-08)

## Findings

No regression met the fix-round threshold for normal use.

## Verification

- `Tools/golden.sh full` matched Ocean, Web and the timelines byte for byte. Meadow differences (CPU and PNG) were the 24 warm-8 stills at 101×52 and 340×150, `long/meadow` frames 147–299, and one frame each in `scripted/meadow-{dark-calm,light}-s5-1280x713` and `scripted/meadow-dark-s5-1280x713-60fps`. Welcome snapshots differed at Meadow steps 1, 2, 3 and light 6. All four base captures matched their recorded hashes. Side-by-side inspection showed differences in the animated Meadow behind the same Welcome content.
- Back-to-back `OceanTool bench --desk --habitat meadow`, repeated in reverse order, used 12.42–12.44 → 11.97–12.04 ms CPU/s at 30 fps and 7.38–7.39 → 7.17–7.18 at 15 fps. Whole-process CPU also fell in both pairs.
- Compared offscreen laptop and two-screen desk stills at seed 4242 in dark and light. Read the Swift changes against the sketch's species, wing beats, flight, landings, growth, breeze, stir and click paths. The six 60-second pointer-and-click runs (laptop and desk, seeds 1, 42, 4242) matched at the reported precision for on-screen centers, flight speed and flower counts. They had 11–21 new flower landings and 1–2 pointer landings each. The desk held at most 12 butterflies.
- OceanChecks passed 322 with GPU and 299 with `OCEAN_SKIP_GPU=1`, including the retained sketch replay and both stock screen checks. The dry energy selftest passed. Changing the open-flower limit to 13 in a scratch checkout made `meadowClicksBounded` fail with “13 clicked flowers open”. The unmodified check passed.

## Noticed

- **Relayout.** Replayed the kept 48-round schedule with seeds 1–32 and area-scaled counts at both commits. The immediate position assertion failed on 27 seeds at the tip and 23 at the base. At each tip seed's first failure, `syncFlies` had recalled a still-departing butterfly already beyond the edge. Seed 1, round 2 put one center 259 pt outside, and it returned after 173 ticks (2.88 s), the longest observed tip recovery. A desk → laptop → desk reconnect reproduced no stranded flyers in 32 seeds.
- **Gap corners.** The kept scenarios failed at both commits on exactly seeds 4, 6, 17, 20, 23 and 29. Each first failure was the chord between two successive approach positions, less than 4 pt long, clipping a corner. Both sampled endpoints were outside the gap. The 160 pt cases clipped the near corner of one display. The stock seeds pass and miss these cases.
- The removed checks covered some visible behavior, including one butterfly answering a click, feeding brightening and visit dimming, low-wing downwash, and consistent stir across input rates. The corresponding production paths remain, and the head-motion, growth, stir and cap checks passed. Clicks now allocate on demand. Meadow source is 5,210 lines against the 4,600 target.
