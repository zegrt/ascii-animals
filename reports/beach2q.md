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
