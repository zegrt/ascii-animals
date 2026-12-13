# Report beach2o

Status: done. Every agreed check passed. Still only; no clips (they come after the director picks).
Board commit: 5e1132e (main, brief `briefs/beach2o.md`)
Work commit: the commit that adds this report on `beach-sketch` (parent 3ef6432)
Files changed: `Tools/beach-sketch/crab-body.html`, `swash-test.html`, `crab-test.js`,
  `stills/crab-claw-shades.png`, and this report. No other paths.
Observed before editing: 3ef6432 (beach2n). The claws are a limb's dim tile with a pale glyph, and a joint is opened
  on the shell. `stills/crab-claws.png` shows it against beach2m.

## What was built
- **beach2n's claw look undone:** no joint, no dim tile, no pale glyph.
  - The claws are drawn as in beach2m: carved tiles like the shell, with the same shape, size and poses.
  - beach2n's digging in is kept unchanged.
- **The claws in their own shade.** Only the colour of the claw cells changes. Tiles, glyphs, levels and lighting
  are the shell's.
  - A cell takes the claw tint by how much of it is claw (arm, palm, fingers) rather than shell, in 16ths. A cell
    where claw meets shell sits between the two colours, so a claw moving over the shell never flips a cell's colour.
  - How it gets to the screen: the overlay's ink value carries the amount in its tens, and the shader mixes
    `uOvTint` toward a new `uOvTint2` (`swash-test.html`). Below 10 nothing changes, so other cells draw exactly as
    before.
- **The shades (`?claws=`).** The shell's tint is 1.08, 1.02, 0.9.

  | `?claws=` | Tint | Look |
  |---|---|---|
  | `tan` (**default**) | 1.14, 0.9, 0.66 | warmer, deeper: a sandy tan, a little darker than the shell |
  | `cream` | 1.4, 1.36, 1.24 | paler, like a ghost crab's pale claws; brighter than the shell |
  | `bone` | 0.9, 0.91, 0.88 | greyer: the warmth taken out, a little darker |
  | `0` | the shell's | beach2m's claws |

## Show
- `stills/crab-claw-shades.png`: rest, alert and walking at true brightness, as dpr-2 crops at 1:1.
  - Rows: beach2m (re-rendered from 3453c7e), then tan, cream and bone.
  - Two blocks: on dry sand, then over lit water (a run-up just reaching the crab, 0.12 s after it arrives).
  - No lifted row: the colours are the question, and lifting clips them.

## Checks run (headless Chrome, WebGL over Metal, this Mac; not the app)
- **`?claws=0` draws exactly beach2m's claws:**
  - Full frames, `?claws=0` against 3453c7e (beach2m), same script, dpr 2: rest, alert, walk and walk2 on dry sand,
    and rest, alert and walk over water.
  - Every frame is pixel-identical (difference bounding box empty).
  - The tan frames differ from beach2m only inside the claws' region.
  - With no `?claws=`, the page is pixel-identical to `?claws=tan`.
- **Frame time, unchanged within noise.** 3600 × 2338 canvas (dpr 2), GPU flushed each frame, 120 warm-up frames
  plus 900 measured, 3 rounds alternated. Median / p95:

  | Build | Median | p95 |
  |---|---|---|
  | 3ef6432 | 2.6–2.7 ms | 3.3–3.4 ms |
  | now (tan) | 2.7 ms | 3.4 ms |
  | now, `?claws=0` | 2.7 ms | 3.4 ms |

- **`cellKinds(60)`:** 0 other, at seed 12 and seed 7.
  - I removed beach2n's `claw` kind from the test, because claws are tiles again. That makes the test stricter,
    not looser.
- **Digging in (`digDrop(4, 60, 'SIT')`), same as 3ef6432:**
  - fully sunk 1.68 s after the dig starts;
  - largest drop 6 cells (body only: 5).
  - The cell counts are 8 higher than at 3ef6432, because the beach2n joint cells are drawn again.
- **Water stills are repeatable:** `crabTest.waterTimes()` finds three run-ups in a row at the spot (19.3, 36.9 and
  52.5 s). On a fresh load, `crabTest.waterStills(name, times)` poses the crab there for each run-up.
- **Not watched in motion.** These are stills only. The blended cells where claw meets shell have to be judged in
  a clip.

## Rulings
- **The default is tan.** It reads as claws in every pose on both grounds, and its warm colour stands out most
  against the cyan water. Cost if wrong: the default name in one line.
- **Cream at 1.4:** at 1.2 it was too close to the shell on dry sand (first sheet). Over bright water it is the
  closest of the three to white.
- **Bone** reads on dry sand but sinks into the blue-grey over water. It is the weakest of the three.

Suggestions: none.
Noticed: none.
Pushed and clean: yes (see the push line).
