# Report beach2n

Status: done with concerns. Every agreed check passed. I could not watch the clips at full speed.
Board commit: cb2ac94 (main, brief `briefs/beach2n.md`)
Work commit: the commit that adds this report on `beach-sketch` (parent 3453c7e)
Files changed: `Tools/beach-sketch/crab-body.html`, `crab-test.js`, `clips/crab2n-*` (3 clips, 2 logs),
  `stills/crab-claws.png`, and this report. No other paths.
Observed before editing: 3453c7e in headless Chrome. The tucked claws are lit tiles carved like the shell, so the
  front reads as one block. In the dig scene, 91 to 101 drawn cells go in one frame when `dug` crosses 0.97 (95 → 4).

## What was built (`crab-body.html`)
- **Claws apart from the body:**
  - A claw cell (arm, palm or fingers, by the samples' majority) is drawn the legs' way: a dim tile (block 0.62)
    with a pale glyph, level × 1.2. The big claw's spot stays carved.
  - Any shell cell that touches a claw cell side on is left open (ground in the body's shadow): the joint.
  - Size, outline, the claw-led threat pose and the lit dome are unchanged.
  - `?claws=0` draws the claws as beach2m did.
- **Digging in without a pop:**
  - Going in takes 1.7 s (was 1.2). A brace takes 1.0 s (was 0.5).
  - The body doesn't dim while sinking (beach2m faded it to 55 %).
  - The legs work: one at a time, side to side, each kicks out and is tidied back in, closer each time as they fold.
  - Sand covers the body cell by cell. The cover starts outside the legs and closes in on a point just behind the
    eyes, so the eyes are the last thing up. Each covered cell becomes a sand mark (`: ;` inner, `. ,` outer) that
    fades with the other marks.
  - The hump and kicked-out sand are stamped at the start and appear as the sinking reaches them.
  - The body's shadow goes as (1 − dug)².
  - **The heave out is beach2m's,** unchanged.

## Show (`Tools/beach-sketch/`)
- `stills/crab-claws.png`: rest, alert (threat) and walking; beach2m and beach2n; true brightness and lifted × 2.5;
  dpr 2, 1:1 crops.
- **Clips:** 1800 × 1170, 60 fps, true brightness, x264 crf 16, BT.709.

  | Clip | s | What it shows |
  |---|---|---|
  | `clips/crab2n-dig.mp4` | 14 | dig scene; digs in at 1.52 s |
  | `clips/crab2n-dig-side-by-side.mp4` | 14 | beach2m left, beach2n right, 3604 × 1170 |
  | `clips/crab2n-feed.mp4` | 15 | 23 to 38 s of the unscripted seed-12 run: forage, startles, a flee, rest, forage again |

  - **Side-by-side, left half:** I re-rendered beach2m from 3453c7e with the same scene. The committed
    `crab2m-dig.mp4` comes from a different run (its log's states differ: a startle at 0.67 s). On today's code,
    both versions give the same states.
  - **Feed clip:** the scripted feed scene spends 6 s dug in, so I used this run instead.

## Checks run (headless Chrome, WebGL over Metal, this Mac; not the app)
- **Largest drop in drawn body cells between two drawn frames** (`crabTest.digDrop`). Counted while going in and
  sitting: tiles, bare glyphs and legs; eyes left out. The page's own fps is in brackets.

  | Dig | fps | beach2m | beach2n |
  |---|---|---|---|
  | sit | 60 | 101 (104 → 3) | 6 (118 → 112, legs folding at the start) |
  | sit | 30 | 94 | 6 |
  | sit | 15 | 88 | 14 (4 sim frames per drawn frame) |
  | brace | 60 | 99 | 7 |
  | brace | 30 | 92 | 11 |
  | brace | 15 | 86 | 15 |

  - Tiles and bare glyphs only, sit at 60 fps: 60 before, 5 after.
  - Fully sunk 1.68 s after the dig starts (was 1.18).
- **The mind is unchanged:** identical state sequences, 3453c7e against now, in the dig scene, the feed scene and
  38 s of seed 12. Mind CPU time per frame, 900 frames, seed 7: 0.045 / 0.046 ms before, 0.039 / 0.051 ms after.
- **Frame time:** 2560 × 1440 at dpr 2, GPU flushed each frame, 900 frames, 3 rounds alternated. Median / p95:
  - 3453c7e: 3.4–3.5 / 4.1–4.2 ms;
  - now: 3.5 / 4.1–4.2 ms.

  Unchanged within noise.
- **Paint, mean per frame:**
  - in life: 0.46–0.47 ms before, 0.47–0.49 ms after;
  - while digging in: 0.34–0.38 ms before, 0.44–0.46 ms after. The body is drawn about 0.5 s longer, with the cover.
- **Allocation:** V8 sampling, seed 7, 6,000 frames after 3,000 warm. crab-body.html is 801 B a frame before and
  772 B after (no new allocation).
- **`cellKinds(60)`:** seed 12 and seed 7, 0 other.
  - I added a `claw` kind: block 0.62, one glyph, as crisp as the rest. Without it the new claw cells counted as
    other. The test is not loosened.
- **`markCheck`** (dig scene, 45 s, every 0.5 s):
  - the darkest mark is 2.2 against plain sand at 1.8 (never black);
  - the oldest live mark is 27.8 s.
- **Not watched at full speed:** I looked at frame strips and crops (the dig every 0.15–0.3 s, the feed at 12
  moments), not motion. The director will need to judge the sinking and the claws in motion.

## Rulings
- **The brace sinks in 1.0 s, not 1.5–2.** It braces against a run-up that is already coming, and its grip in the
  water grows with `dug`. It still goes under cell by cell (at most 7 cells a frame at 60 fps). Cost if wrong: one
  constant (`DIG_BRACE`).
- **The claws take the legs' look** (dim tile, pale glyph) rather than a brighter shell look. I tried both in stills.
  The brighter one still read as the shell's material. Cost if wrong: two constants (`CLAW_LOOK`).
- **The joint opens on the shell's side,** so the claws keep their full size.

## Concerns
- **Claws over water:** in bright water a claw's dim tile mixes with the glow under it and reads near white (as the
  legs' tiles do).
- **Lifted × 2.5,** the claws' pale glyphs clip to white, so the lifted rows show them as plain bright tiles. True
  brightness is the one to judge.
- **The joint can be ragged** (one or two extra open cells) at some headings, mid-turn.

Suggestions: none.
Noticed: `clips/crab2m-dig.mp4` and `crab2m-feed.mp4` don't match what their scenes produce on 3453c7e now (see Show).
Pushed and clean: yes (see the push line).
