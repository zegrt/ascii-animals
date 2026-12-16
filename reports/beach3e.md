# beach3e · Reflections in open water

Done, awaiting director review. Board 58a0e1d, work 03d1275. Transplant swash-test.html, the two linked clips and this report onto 136b221. Local commits only, unchanged archive files untracked.

Before editing, 6.3 Video Understanding showed scattered points above the wash at 1:00–1:08 in the unattended recording and a manta entering from the left around 2:12. Both live base views had little upper-water movement between waves. In the tide cell shader, the free-surface slope over 7.5 cm bends two scales of reflected light. Current offsets the finer ripples. Reflections fade over the shoal and share the existing glyph easing. Foam and glow count toward the reflection limit so bright crests keep their own light. No change to the ground or simulation.

## Playback

[High](../Tools/beach-sketch/crab-body.html?manta=1&visits=1&repeat=1&seed=7&screen=1800x1169&dpr=1&ui=0&tide=1&tideStart=600) · [Low](../Tools/beach-sketch/crab-body.html?manta=1&visits=1&repeat=1&seed=7&screen=1800x1012&dpr=1&ui=0&tide=1&tideStart=0). Serve over HTTP. Both clips use high, freeze=1, synchronous sensing and one stepFrame and render per frame. Original brightness and speed, one padding row. Checked both with 6.3 Video Understanding and FFmpeg. Consecutive 60 fps timestamps, no adjacent duplicate frames.

- [Quiet comparison](../Tools/beach-sketch/clips/beach3e-quiet.mp4) · 8 s, 480 frames, 13.94 MB. Base left, revision right, seconds 2–10 without a visit. Watch the top centre at 2–6 s at native size.
- [Crossing](../Tools/beach-sketch/clips/beach3e-crossing.mp4) · 24 s, 1440 frames, 19.96 MB. Called the manta at 2 s. The wings remain distinct at 9–15 s and the water clears again by the end.

## Checks

Upper third of raw canvas, averages at 0.5, 1, 1.5 and 2 s before the call. Green channel on a 0–255 scale, base → revised. Dark and lit columns measure percentages of pixels.

| Height and tide | Mean | Dark ≤5 | Lit >24 |
|---|---:|---:|---:|
|1169 high|4.48 → 4.78|90.37 → 88.47|0.17 → 0.72|
|1169 low|5.11 → 5.41|69.75 → 68.21|0.25 → 0.81|
|1012 high|5.31 → 5.57|61.21 → 59.90|0.14 → 0.61|
|1012 low|6.39 → 6.63|34.30 → 33.51|0.25 → 0.72|

- Across all 480 comparison frames, 11–16% of the upper 20 rows of glyphs gained over 20 green levels at their brightest changed pixel. The largest per-frame change in that gain had median 4 and p95 14. No changes below pixel row 715.
- All four views over 1200 steps, sampled every 30. Crab and manta centres matched, as did SHA-256 prefixes for pixels from 35 px seaward of the tide line through the bottom. Full water state matched every 300 steps. With tide omitted at 1012 the entire canvas also matched every 30 steps.
- Headless Chrome 159, Metal, high 1169, asynchronous sensing. After 1.5 s warm-up, 5 s live gave ~60 fps each, median and p95 interval 16.7 ms. Flushing each frame with a one-pixel read over 120 steps gave median 3.2 ms both, p95 4.2 → 4.4 ms. Short quiet runs only. Fixed-step clips do not measure sustained live pacing.
