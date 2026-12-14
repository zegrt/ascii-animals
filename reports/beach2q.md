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
