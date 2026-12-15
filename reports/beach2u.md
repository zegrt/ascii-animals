# beach2u stage 1

Board commit 0e03274 · Work commit bd3b816 · Waiting for the director’s look.

[School clip](../Tools/beach-sketch/clips/beach2u-school.mp4) — 10.000 s, 600 frames at 60 fps, 1800 × 1170 including one padding row, 9.10 MB. True brightness. I inspected decoded frame sheets and could not watch at full speed.

Before editing I checked the [mullet footage description](https://www.youtube.com/watch?v=q7gvy1iqAo8), [low-light school image, figure 4](https://spo.nmfs.noaa.gov/sites/default/files/pdf-content/mfr32127.pdf#page=6) and [bay observation](https://venturetheplanet.com/weekend-at-the-brightest-bio-bay-in-the-world-puerto-rico/). I matched the darting, separate streaks turning together. Only the water lights up.

In `Tools/beach-sketch/`, open `swash-test.html?camera=2.8&fish=1&seed=12&warm=6&dpr=1`. The new `school.js` runs one crossing of 26 fish, 5–8 cm long, using the Ocean model’s blind spot, separation, alignment and cohesion. Each burst stirs a narrow strip of dye. Overlaps cap at 0.405 glow, below the breaking crests. The existing 0.35 s decay leaves about 5% after one second without further stirring. The crab page stays unchanged.

## Checks against fae1c49

Headless Chrome 159, same camera and warm-up, frozen stepping. Before editing and with fish disabled, seed 12 after 330 frames gave identical SHA-256 of `stateAll()` (`7415d5876ea467ac…`). The school also preserved that water state. On the crab test page with synchronous sensing, 600 frames per seed matched both final water hashes and full serialized crab, mind and flea traces (7 → `30c314ade94e43e8…`, 12 → `86bd5dd62f522e94…`).

GPU-flushed `bench(300)` after 30 settling frames gave median / p95 of 2.1 / 2.4 ms before and 2.1 / 2.3 ms with fish. The school reuses typed arrays and uniforms. Node GC tracing showed no collections in 30,000 steps after 2,000 warm-up steps.

Only the sketch, clip and this report changed. No further behaviour built or issues noticed.
