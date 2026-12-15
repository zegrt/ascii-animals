# beach2u stage 1

Board commit 0e03274 · Work commit bd3b816 · Waiting for the director’s look.

Original school clip at 8b33065 — 10.000 s, 600 frames at 60 fps, 1800 × 1170 including one padding row, 9.10 MB. True brightness. I inspected decoded frame sheets and could not watch at full speed.

Before editing I checked the [mullet footage description](https://www.youtube.com/watch?v=q7gvy1iqAo8), [low-light school image, figure 4](https://spo.nmfs.noaa.gov/sites/default/files/pdf-content/mfr32127.pdf#page=6) and [bay observation](https://venturetheplanet.com/weekend-at-the-brightest-bio-bay-in-the-world-puerto-rico/). I matched the darting, separate streaks turning together. Only the water lights up.

In `Tools/beach-sketch/`, open `swash-test.html?camera=2.8&fish=1&seed=12&warm=6&dpr=1`. The new `school.js` runs one crossing of 26 fish, 5–8 cm long, using the Ocean model’s blind spot, separation, alignment and cohesion. Each burst stirs a narrow strip of dye. Overlaps cap at 0.405 glow, below the breaking crests. The existing 0.35 s decay leaves about 5% after one second without further stirring. The crab page stays unchanged.

## Checks against fae1c49

Headless Chrome 159, same camera and warm-up, frozen stepping. Before editing and with fish disabled, seed 12 after 330 frames gave identical SHA-256 of `stateAll()` (`7415d5876ea467ac…`). The school also preserved that water state. On the crab test page with synchronous sensing, 600 frames per seed matched both final water hashes and full serialized crab, mind and flea traces (7 → `30c314ade94e43e8…`, 12 → `86bd5dd62f522e94…`).

GPU-flushed `bench(300)` after 30 settling frames gave median / p95 of 2.1 / 2.4 ms before and 2.1 / 2.3 ms with fish. The school reuses typed arrays and uniforms. Node GC tracing showed no collections in 30,000 steps after 2,000 warm-up steps.

Only the sketch, clip and this report changed. No further behaviour built or issues noticed.

## Correction 1

[School at 2.8 m](../Tools/beach-sketch/clips/beach2u-school.mp4) · [3× tracking crop](../Tools/beach-sketch/clips/beach2u-fish-zoom.mp4) · [Same crops beside 8b33065](../Tools/beach-sketch/clips/beach2u-comparison.png)

Ten fish, about 15–20 cm long, cross together. Each fish has its own pace and beat phase. Neighbour spacing varies with body length and direction. Fish sometimes line up briefly as they turn. The school still uses the Ocean blind spot, separation, alignment and cohesion. No other behaviour was added.

The old glow mostly lit punctuation. The new body light uses thirds of an ASCII tile to resolve the spindle and forked tail. The head reaches the same full cyan as a bright breaking crest. A bend travels back to the fork at 1.45–3.55 beats per second depending on speed. The fresh wake tapers behind the tail, and the water carries the remaining flecks. With the existing decay, about 5% remains after one second without stirring.

Both clips use the original camera, seed, warm-up and brightness. The school clip has 600 frames at 60 fps (10 s, 1800 × 1170, 7.87 MB). The crop follows a trailing fish from 5 to 7 s, enlarging 240 × 144 pixels to 720 × 432 (120 frames at 60 fps, 0.78 MB). I inspected decoded frames from both clips and could not watch at full speed.

### Checks against fae1c49

- With fish off, the full water state matched after 330 frames at seed 12 (SHA-256 prefix `7415d5876ea467ac`). With fish on, the same state matched too.
- With synchronous sensing and fish off, 600 steps per seed gave identical final water hashes and serialized crab, mind and flea traces. Water and trace prefixes were `d6ef000ee8c05ed8` and `30c314ade94e43e8` for seed 7, `cfc3d9749cf93bdb` and `86bd5dd62f522e94` for seed 12.
- Headless Chrome 159, GPU-flushed 300 frames after 30 settling frames, median / p95 in ms. Baseline 2.0 / 2.3, fish off 2.0 / 2.3, fish on 2.1 / 2.3.
- The school allocates typed arrays once and reuses them for both shader passes. Node GC tracing recorded zero collections over 30,000 steps after 3,000 warm-up steps and an explicit collection.
