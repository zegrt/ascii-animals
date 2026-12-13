# Report beach2m

Status: stage 2 done with concerns. Every check in the brief passed. Two budgets are missed (allocation not zero,
  the mind's size), and I could not watch the clips at full speed.
Board commit: 59d124f (brief, stage 2 go)
Work commit: the commit that adds this report on `beach-sketch` (parent f589fee)
Files changed: all under `Tools/beach-sketch/`, plus this report:
  - `crab-body.html`, `crab-mind.js`, `crab-test.js`, `swash-test.html`;
  - `clips/crab2m-*` (7 clips and their logs; the two 2-minute logs).
Observed before editing: f589fee, stage 1's still. The crab had a burrow just below the frame and sank into it. The
  water pushed the crab, but its feet only lit the water.

## Stage 1 (f589fee, unchanged)
`stills/crab-dug-in.png`: dug in, the pit, prints. The hump and pit are kept as they were and are now judged in
motion (`crab2m-dig.mp4`).

## What was built (stage 2)

- **Feet in the flow (`swash-test.html`):** up to 8 posts, each the lower end of a leg (the foot to 45 % of the way
  to the knee, radius 9 mm).
  - In the velocity pass the water inside a post moves with the foot. Only a box round the legs is touched.
  - In the dye pass, water running past a post stirs a little glow and flashes, drawn out downstream: a wake.
  - Only legs with the foot on the ground count. Dug in, the eye stalks are the posts.
- **Life for the frame (`crab-mind.js`, rewritten; page 4c):**
  - Home is just off the bottom edge. It goes there now and then, and flees there when scared on the strip.
  - With no hole: elsewhere it digs in where it is, eyes up, and heaves out.
  - Feeding follows the waves. It goes down behind a drain and picks, and each pick on fresh wet sand is food. As a
    run-up comes it steps back or flees uphill, or 3 times in 10 (when calm) digs in and braces. Then it goes back
    to the feed. A thick run-up can tumble it.
  - After a meal it is full and chills: it hangs out, grooms, strolls, sits dug in. Hunger comes back over 55 to
    170 s, different each time.
  - Every 3 to 5 picks it leaves a sand ball, with its own glyph `•`.
  - The pointer is as before (the eyes follow, a freeze, home or dug in when it is near and fast).
- **The test file (`crab-test.js`):**
  - **Scenes:** dig, feed, tumble, chill, pointer.
  - **The obstacle test:** `obstacleFind`, then `obstacle`.
  - **Measures:**
    - `postBench`: frame time with posts in the water;
    - `markCheck`: brightness of marked cells and how old the oldest mark is;
    - each run's log: time shares, meals, braces, sand balls, frames in water with the posts on.
  - The burrow's scenes and stills are gone.

## Clips (`Tools/beach-sketch/clips/`, 1800 × 1170, 60 fps, true brightness, x264 crf 16, BT.709)

| Clip | s | MB | What happens (from its log) |
|---|---|---|---|
| `crab2m-obstacle` | 16 | 10.6 | one foot (pink ring) dragged through a run-up's film, held in the backwash, dragged through the sea |
| `crab2m-dig` | 14 | 7.9 | a startle, digs in at 1.5 s, sits, heaves out at 10.3 s, grooms |
| `crab2m-feed` | 18 | 8.2 | down after a drain, picks; a run-up: freeze, dash up; back down, picks; the next one: dash up again |
| `crab2m-tumble` | 10 | 7.0 | picking low, a 3 cm run-up at 0.47 m/s: spun and slid, flees up, rights itself |
| `crab2m-chill` | 20 | 12.5 | the last pick, full; up onto the strip, rests, grooms, strolls, rests, grooms |
| `crab2m-pointer` | 16 | 7.2 | a slow pass in front (eyes follow, no reaction); a rush to about 10 cm: freeze, flees home |
| `crab2m-life-seed12-30s` | 30 | 18.7 | unscripted, 23 to 53 s of the seed-12 run: feeding through four run-ups, a far pointer pass |

**Not watched at full speed:** I looked at crops of frames, not motion; the director will need to watch them.

## Checks run

- **Moving-obstacle test (`crab2m-obstacle.log.json`):** seed 7, 16 s.
  - **No leak:** at the post's centre, the flow relative to the foot is 0 at p50, 0.006 m/s at p95 and 0.019 m/s at
    max, over 512 frames in water. Beside it the flow is 0.28 at p50 and 0.70 m/s at p95.
  - **No blow-up:** no NaN. Peak speed is 0.745 m/s, the same with and without the foot. Total water differs from
    the no-foot run by at most 0.06 %, checked every 0.5 s.
  - **A wake:** lit cells trail downstream of the moving foot (seen in crops).
- **Never still in water without flow round its legs:** in both 2-minute runs and every scene, every frame where it
  stands still in water (not dug in) has its posts on. Seed 7: 23 of 23 frames; seed 12: 8 of 8. Frames in water
  with 4 or more posts on: seed 7, 174 of 174; seed 12, 76 of 76.
- **No black from digging:** `markCheck`, mean luma per cell at true brightness. Every cell with a live mark was
  compared with plain dry sand on the same rows:
  - dig scene, 45 s, every 0.5 s: marks at least 1.8, plain sand at least 1.8;
  - seed 7, 120 s, every 2 s: marks at least 1.9, plain sand at least 1.8.
- **Nothing dug stays past about 30 s:** the oldest live mark seen was 28 s, in both runs.
- **`cellKinds(60)`** (seed 12): 1,241,556 cells, 0 other.
- **The 2-minute runs** (`crab2m-life-seed7.log.json`, `crab2m-life-seed12.log.json`, pointer passes at 28 and 74 s):

  | Seed | hang out | chill | feed | dug in | home | busy | reactions | in view | meals | braces | sand balls | startles/min |
  |---|---|---|---|---|---|---|---|---|---|---|---|---|
  | 7 | 3 % | 27 % | 37 % | 21 % | 0 % | 0 % | 12 % | 100 % | 1 | 2 | 5 | 7 |
  | 12 | 22 % | 28 % | 18 % | 10 % | 14 % | 0 % | 7 % | 90 % | 1 | 0 | 4 | 3 |

  Hanging out (hang out plus chill) is 30 % and 50 %. Drawn speed peaks at 0.65 m/s, as in beach2g (the body's
  lean on top of the 0.55 m/s top speed).
- **`swash-test.html` alone:** 600 frames at seed 7: 4 of 2,104,200 pixels differ by 1/255 from f589fee. This is the
  new `•` in the glyph atlas. Without the glyph the new shaders were byte-identical; the last wake change after that
  runs only inside the legs' box, which is empty here.

## Target check and budgets (page section 8)

Headless Chrome (WebGL over Metal) on this Mac; not the app.
- **Frame time at 2560 × 1440,** GPU flushed each frame, 900 frames, 3 rounds alternated (median / p95, ms):
  - the water alone: 2.6 / 3.2–3.3;
  - beach2l: 2.7 / 3.4;
  - now: 2.7–2.8 / 3.4–3.5.

  The crab adds 0.1–0.2 ms to the water: **met** (budget 1 ms).
- **8 feet in the water against none:** 2.7 / 3.4 both ways, so no measurable cost.
- **The mind's CPU time,** 900 frames, seeds 7 and 12: mind 0.039–0.045 ms mean, plus read-back 0.096–0.117 ms per
  sim frame, for 0.14–0.16 ms. **Met** (budget 0.2). beach2l: 0.040 and 0.095.
- **Read-back:** 32 × 32, unchanged. **Met.**
- **Allocation, missed (not zero):** V8 heap sampling, after 3,000 warm frames, 6,000 frames, seed 7, bytes a frame:

  | | Page and painter | Mind |
  |---|---|---|
  | now | 1,280 | 310 |
  | beach2l | 1,006 | 331 |

  The increase is the leg posts (88 B) and the body's update (about 200 B): V8 boxing doubles, as before. The water's
  own code is about 2 KB.
- **Size, missed:** the mind is 493 lines (430 without comment lines) against the weaver's ~400. The page is 1,084
  lines and the test file 527. No leftover paths are left.

## Rulings
- **The crab doesn't sense its own wake:** flashes it reacts to are 16 to 25 cm away, fresh ones only, half the time,
  6 s apart. Before this it startled at the sparkles behind its own feet. Cost if wrong: the 16 cm limit.
- **A run-up counts once felt 3 frames running:** a jet at a draining edge set off a freeze. Cost: one counter.
- **Scared on the strip** (within 25 cm of the bottom edge), it runs home; lower down it digs in.
- **The new clips are named `crab2m-*`,** so beach2g's `crab-scene-*` clips are not overwritten.

## Concerns
- **The parting round its legs is hard to see at viewing size** in my crops: legs are one cell wide. The measured
  flow is right; the director should judge it in motion.
- **Run-ups reach the strip** more than beach2l's "wet under 5 %" suggests in seed 7 around 50 s. Some chill and dig
  frames have water over the strip.
- Reactions vary by seed: seed 7 startles 7 times a minute, seed 12 three.

## Suggestions
None.

## Noticed
- Another session's server also listens on port 8765 over IPv6, so `localhost:8765` went to it. My two stray test
  files there were removed. My scratch server ran on 127.0.0.1:8766. Scratch tools are not committed.

Pushed and clean: yes (see the push line).
