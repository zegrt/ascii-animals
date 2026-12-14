# Report beach2q (stage 1: the food still)

Status: done (stage 1). The still is ready for the director's pick. Stage 2 waits for that pick.
Board commit: 7a9b9ab (main, brief `briefs/beach2q.md`)
Work commit: the commit that adds this report on `beach-sketch` (parent 177d040)
Files changed: `Tools/beach-sketch/crab-body.html`, `swash-test.html`, `crab-test.js`, `stills/crab-food.png`, this
  report. Nothing outside the brief's Files.
Observed before editing: 177d040 in headless Chrome (WebGL over Metal, this Mac; not the app). I ran the full check
  suite on it: picture hashes, sim and dye state for seeds 7 and 12, the scenes and the cell kinds. That run is the
  reference below.

## Show: `stills/crab-food.png`
Seed 7, the 2.8 m camera, laptop size (1800 × 1169 pt) at 2×. Crops at viewing size, 300 × 200 pt. Columns: dark
seaweed at true brightness and lifted × 2.5, then pale kelp the same way. Rows:
- **Dry sand:** the scrap 1 s after it lands.
- **Wet sand:** the scrap on sand a drain has just left.
- **In the sea, two moments of the ring:** 0.2 s (16 cm across) and 0.6 s (32 cm across, breaking up).
- **Picking:** the crab beside the dry scrap, claws reaching into it in turn.
- **The pointer:** the crab beside a still pointer, facing it, eyes up. The arrow is drawn into the still for
  reference.

Both crab poses are scripted (a puppet, as in beach2m's still), not the mind.

## What was built (what stage 2 builds on)
- **The scrap:** a few curled glyphs (`~ s ( ) { }`, new in the glyph atlas), 4 cells by 2, about 8 × 6 cm. Each
  curl is a pale glyph on a dim tile, the way legs are drawn, so the scrap reads as one thing, not as letters. Torn
  bits (`, ' ``) are fainter and have no tile. There are three shapes, each one mirrored or not.
- **The scrap's colour:** its own tint, a third overlay tint (`uOvTint3`, used only by food cells).
  - Dark seaweed: rgb(92, 84, 54) at full strength.
  - Pale kelp: rgb(142, 134, 94).
  - The look is chosen with `?food=dark` (the default) or `?food=kelp`.
  - On wet sand the scrap is at 0.9 strength, under water at 0.72.
- **The ring of glow comes from the water itself.** A new sim input, `uRing` (centre, radius, strength), stirs the
  plankton in a thin, widening ring. The ring's radius grows as 2 + 22 × (1 − e^(−t/0.6)) cm. Its strength
  falls as e^(−t/0.5), and it stops at 1.2 s. The glow it leaves fades with the water's own glow.
- **A fixed pool of 3 scraps:** `crabLife.dropFood(x, y, wet)`. No allocation per frame.
- **Not built yet:** clicks, drift with the flow, stranding, and the crab's behaviour. All of that is stage 2.
- **Test:** `crabTest.foodStills(name, bare)` makes the stills. With `bare`, it also renders each moment without the
  food.

## Checks run
- **No black.** Each moment was rendered with and without the food (same frame, nothing stepped), then compared
  pixel by pixel. No pixel outside the scrap's cells changes.
  - Inside the scrap's cells, every pixel is the same or lighter, with one exception. At 0.2 s in the sea, a scrap
    curl lies over the ring's glow dots: 77 px (dark) and 55 px (kelp) become the scrap's own colour.
  - Those pixels have luma at least 27 (dark) and 43 (kelp) of 255, so they are not black.
  - Neither tone is cyan.
- **Nothing approved changes with no food:**
  - The water's state and dye hashes for seeds 7 and 12 match 177d040 after 20 s (swash test, and the crab page).
  - The crab's state each second matches 177d040.
  - The scenes chill, dig, feed, pointer and wave give identical state sequences and tracks.
  - Cell kinds for seeds 7 and 12 are identical.
  - Picture hashes are *not* identical. The glyph atlas is 6 glyphs wider, which changes texture-sampling rounding.
    In a frame at 10 s, 19 of 2,104,200 pixels differ, each by 1 level of 255. With the scrap colour and the ring
    unused, nothing else in the picture can change.
- **The tumble scene gives no result, on 177d040 too** (known since beach2p).
- **Sizes:** `crab-body.html` 1134 → 1191 lines, `swash-test.html` 1310 → 1316, `crab-test.js` 610 → 655.
  `crab-mind.js` is unchanged at 493.

## Target check
Headless Chrome only, stills only. Stage 1 has no motion. The director judges the still.

Rulings:
- **The scrap is drawn as glyphs on dim tiles** (the legs' look), not bare glyphs. Bare glyphs read as scattered
  letters in the first look. Cost if wrong: one line (`FOOD_TILE`).
- **The two looks have the same shapes.** Only the tone differs, so the pick is about tone.
- **The ring is in the sim, not drawn over it,** so it is the water's own light and later drifts with the flow.
  Cost: one uniform and four shader lines in the approved water. They are inactive when nothing lands, and the state
  hashes match 177d040.
- **The scrap covers the glow beneath it** (the 0.2 s exception above).

Suggestions: none.
Noticed: none.
Pushed and clean: yes (see the commit).

# Correction 1: green (board 1a8f3f2)

Status: done. The still is redone in green and waits for the director's pick.
Work commit: the commit that adds this section on `beach-sketch` (parent 325e2b9).
Files changed: `Tools/beach-sketch/crab-body.html`, `stills/crab-food.png`, `stills/crab-food-lifted.png` (new), this
  report. Nothing else.
Observed before editing: 325e2b9's still. The director: "it doesnt even read as food", "like atleast a greenish color
  would help".

## Show
The sheet is too wide for all six columns, so it is split in two (the brief allows that):
- `stills/crab-food.png`: true brightness.
- `stills/crab-food-lifted.png`: lifted × 2.5.

Each sheet has the same rows as before: dry sand, wet sand, the sea at 0.2 and 0.6 s, picking, and the still
pointer. The columns:
- **Deep sea green,** rgb(50, 112, 60): `?food=sea`, the default now.
- **Leaf green,** rgb(104, 168, 62): `?food=leaf`.
  - Both greens use 325e2b9's shapes and tiles unchanged: 4 × 2 cells, a pale curl on a dim tile.
- **The leaf green as a strand:** `?food=strand`. It is one ragged frond, 9 × 3 cells (about 18 × 9 cm).
  - Curls run along its stem (`~ s`), with fronds off it (`( )`) and fainter torn bits (`` ` ' , ``).
  - It has no tiles. There are two shapes, each one mirrored or not.
- Both greens have their hue between 95° and 130° and are clearly green. Neither is cyan or blue-green.
- The old dark and kelp looks are gone.

## Checks run
- **No black.** Each moment was drawn again without the food (same frame) and compared pixel by pixel.
  - A scrap only adds its own colour over the ground.
  - Where it lies on something lit, it covers it, and those pixels get darker:
    - In the sea at 0.2 s, ring glow dots: 73 px (sea green) and 52 px (leaf green). They drop to the scrap's own
      colour, luma 30 and 47 at the lowest.
    - On wet sand, picking and the pointer moments, the strand lies on glowing footprints the crab left about 15 s
      earlier (seed 7's run before the scripted part). Between its glyphs those pixels drop to the plain wet sand,
      luma 6, the same as the sand around it.
  - Outside the scrap's cells, at most 1 level of 255 changes. That happens where the footprints are redrawn at the
    exact moment instead of the last quarter-second fade tick.
  - Correction to stage 1's report: its 0.2 s case is the same kind of covering.
- **Nothing approved changes with no food:** I ran the suite again on this commit against 177d040.
  - The water's state and dye hashes for seeds 7 and 12 match, and so do the crab's states.
  - The scenes chill, dig, feed, pointer and wave match, and so do the cell kinds. Tumble gives no result on either
    build.
  - Picture hashes differ by stage 1's atlas rounding only (1 level of 255 on a few pixels).
- **Sizes:** `crab-body.html` 1191 → 1196 lines.

Rulings:
- **The strand is the leaf green with no tiles,** as the brief asks. It is about 18 cm long, the middle of 15 to
  20 cm.
- **The crab picks at the strand's near end,** where its claws reach. That end is partly under them.

Suggestions: none.
Noticed: none.

# Rewrite: the sand flea and the gestures (board b2cacd7)

Status: done with concerns. Every agreed check passed. Concerns: the clips were not watched at full speed (frames
only), and the mind grew 493 → 626 lines.
Work commit: the commit that adds this section on `beach-sketch` (parent 743b72f).
Files changed: `Tools/beach-sketch/crab-flea.js` (new), `crab-body.html`, `crab-mind.js`, `crab-test.js`,
  `swash-test.html`, `clips/crab2q-*.mp4` and `.log.json` (5 each), this report. Removed: `stills/crab-food.png`,
  `stills/crab-food-lifted.png` (they stay in history). Nothing outside Files.
Observed before editing: 743b72f (clean, up to date). Reference for "nothing changes": 177d040's suite from stage 1.

## Show (seed 7, 2.8 m camera, true brightness, 1800 × 1170, 60 fps)
- `clips/crab2q-catch.mp4` (16 s): hungry crab on the dry strip. Click at 1.3 s. It turns and stalks (1.4 s),
  pounces (3.15 s) and eats (3.3 to 6.1 s, the flea at its mouth: ɕ then , then .).
- `clips/crab2q-escape.mp4` (18 s): the pounce misses (3.2 s) and the flea hops off, the crab gives up. Left alone, the
  flea burrows with a puff of sand at about 11 s. It waits 5 s here, not 30 to 60, so it fits in the clip.
- `clips/crab2q-sea.mp4` (16 s): lands in the swash with the ring of glow, tumbles with it (ɕ ɔ, fainter), strands at
  about 5.5 s and hops up the beach. The full crab only watches, then steps back from the water.
- `clips/crab2q-full.mp4` (16 s): a full crab turns body and eyes to the flea for 5 s, then goes about its life. It
  watches again later.
- `clips/crab2q-move.mp4` (18 s): the pointer glides in and holds still. The crab, let alone, edges over in short dashes
  and freezes from 6.0 s. It is beside the pointer from 8.3 s. The pointer moves 12 pt at 12.3 s and the crab bolts
  home. A run-up then covers the strip.
- Each clip has a `.log.json` with states, track and hunger.
- **Live page:** serve `Tools/beach-sketch/` over http (for example `python3 -m http.server` in that folder) and open
  `crab-body.html`.
  - Click on the sand or in the swash to drop a flea (at most 3; a 4th replaces the oldest).
  - Hold the pointer still about 3 s on the beach. The crab comes over only if it has been left alone for 10 s and is
    calm.
  - Move the pointer to make it bolt.
  - Checked in headless Chrome with real (CDP) mouse events, not the scripted pointer:
    - A click 45 cm from a hungry crab: stalking 0.9 s later, eating at 1.4 s.
    - Pointer held still: trust after 4.6 s, beside at 8.1 s.
    - A 14 px move: fleeing in the same 0.5 s sample.

## What was built
- **The flea** (`crab-flea.js`, 132 lines; a fixed pool of 3, one seeded stream):
  - One glyph, rgb(206, 188, 148), the overlay's third tint, with no tile: ɕ at rest, ' in the air lifted by its arc.
  - It hops 3 to 12 cm, or 12 to 30 cm a quarter of the time, pausing 0.3 to 3.4 s (mostly short).
  - It flees 18 to 30 cm when the crab is within 16 cm, or comes on fast within 40 cm.
  - Alone 30 to 60 s, it burrows (ɕ , . and four sand flecks; a '.' mark stays).
  - In water deeper than 3 mm it is carried at 0.85 × the flow, slowed in thin water. It strands below 2.5 mm, then
    hops uphill. Past the break it is gone.
  - Landings on wet sand stir a little glow (4 new stir slots after the 8 feet). Landing in the water sends out
    stage 1's ring.
- **The read-back:** the 32 × 32 window is unchanged. Each live flea adds one texel (depth, flow, wetness). It comes
  from a 4 × 1 draw read in the same asynchronous PBO and fence, one frame late. With no flea, nothing extra is drawn or
  read.
- **The mind** (`crab-mind.js`):
  - Six table rows: stalk, pounce, eat, watch, trust, beside.
  - A GAIT table for the stop-start (dash, freeze, speed, stop distance).
  - One `gestures()` pass before `step()`: bolt on a move, notice a flea, start trusting.
  - A flea landing within 22 cm is a new event (LAND → startle or freeze), so it flinches first.
  - Waves keep priority through the existing REACT table.
  - The catch roll is 0.82 − 0.5 × the flea's alarm.
  - Each catch adds 0.32 to 0.45 to the feed, so about 3 fleas make a meal and bring chill time.
  - The pointer counts as still when it stays within 2 pt. A move of more than 5 pt from where it settled makes the
    crab bolt.
  - Not on the sea: the pointer must be above the still water line, less 5 cm.
- **The seaweed is gone:** the scrap looks, `?food=`, its glyphs (6 out of the atlas, 2 in: ɕ ɔ) and the stills.
  `uRing` stays.
- **Tests:** `crabTest.gesture(name, enc)` with catch, escape, sea, beside, full, still, move.

## Checks run
- **Nothing approved changes with no click and no still pointer** (suite on this tree against 177d040):
  - Water state and dye hashes, seeds 7 and 12, both pages and the camera 2 and 5 views: identical. So are the crab's
    states.
  - The scenes chill, dig, feed, pointer and wave: identical state sequences and tracks. Tumble gives no result on
    either build (known since beach2p).
  - Run again on the final tree, after the last two fixes (the fleas' typed-array input, the cut-short meal): the same.
  - Cell kinds for seeds 7 and 12: identical.
  - Picture hashes differ only because the atlas gained 2 glyphs. With the glyph string put back to 177d040's in a copy,
    every picture hash matches 177d040 exactly (6 runs).
- **No black:** all 6 gesture scenes painted every frame (5,880 frames):
  - 0 crab cells of an unknown kind.
  - Every flea cell is one crisp pale glyph with no tile, at level 0.47 to 0.92 (the low end is the last of a burrow).
  - It is never cyan.
- **Scenes** (each run twice, the same): as in Show; the beside scene flinches (startle 1.5 s), then stalks and eats.
- **Clips:** I looked at frames (one or four a second) cropped around the crab. **I couldn't watch them at full
  speed.**

## Measures
- **Click to catch, hungry:** 2.0 s in the catch scene.
  - 40 drops one after another around a hungry crab (14 s each, at 30 to 66 cm, random sides): 35 caught before the
    next drop.
  - Median 4.4 s, range 0.5 to 13 s.
- **Catch share:** 41 catches from 54 pounces (76 %); the rest missed and the flea got away.
- **Beside the pointer:** 0.27 to 0.34 m from it while beside (1.3 to 1.6 shell widths of 21 cm). It arrives 2.3 s
  after trust starts.
- **Move to bolt:** 0.07 s (4 frames).
- **Frame time:** crab page at dpr 2, GPU flushed each frame. 3 builds alternated, 3 runs each, 3 × 900 frames per run.
  Median / p95:
  - 177d040: 3.1 to 4.1 / 3.9 to 5.4 ms;
  - now: 2.9 to 3.6 / 3.7 to 4.4 ms;
  - now with 3 fleas live and the crab hunting: 2.9 to 3.4 / 3.6 to 4.3 ms.

  Unchanged within noise.
- **Mind CPU per frame** (`crabTest.timing(900)`, means; the timer's grain is 0.1 ms):
  - 177d040: 0.012 to 0.020 ms;
  - now: 0.017 to 0.020 ms;
  - with fleas: 0.015 to 0.025 ms.

  The read-back is 0.045 to 0.087 ms per sim frame on both builds.
- **Allocation** (V8 sampling, seed 7, 6,000 frames after 9,000 warm), crab scripts per frame:
  - 177d040: 650 B;
  - now: 656 B;
  - with fleas live and the crab hunting: 503 B, of which the flea code is 27 B.

  No growth.
  - With a short warm-up the flea's step shows about 130 B a frame. That is code not yet optimised: the same code
    warmed in node allocates about 4 B a frame.
  - Passing the crab's position to the fleas through a typed array, not arguments, removed the boxing.
- **Sizes:**

  | File | 177d040 | Now |
  |---|---|---|
  | `crab-mind.js` | 493 | 626 |
  | `crab-flea.js` | — | 132 (new) |
  | `crab-body.html` | 1134 | 1238 |
  | `swash-test.html` | 1310 | 1336 |
  | `crab-test.js` | 610 | 668 |

Rulings:
- **What a meal cut short does:** the flea is gulped, not dropped. This covers a wave or a scare during eating. Before
  this, it stayed in the claws forever. Cost if wrong: it could hop away instead (a few lines).
- **"Left alone" for trust:** no near pass, scare, between or far event for 10 s, and nerve under 0.45. While trusting,
  the pointer between it and home doesn't count.
- **The escape clip shortens the burrow wait to 5 s** (test only) so it fits in 18 s.
- **The flea counts as on the beach** above the still water line less 10 cm. Swept past the line less 15 cm, it is
  gone.

Suggestions: none.
Noticed: the mind is 626 lines against the page's lean target (about 400). Trimming it would be a separate task.
Pushed and clean: yes (this commit).
