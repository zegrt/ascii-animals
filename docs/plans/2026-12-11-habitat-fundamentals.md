# What makes a habitat ours

Status: reference, 2026-12-11. Written for the next habitats (the director: "think properly about the fundementals of
how our wallpapers look and wrok and move"). Drawn from the code and from `2026-11-19-ascii-animals-design.md`,
`2026-11-20-family-details.md` and `2026-11-20-meadow-top-down-direction.md`. Each line below is something all three
habitats already do, or something the director has said. Numbers are from the code, cited in those files.

## The idea of a habitat

- Three parts: a **material** the pointer writes into (water, silk, air), **creatures** that read it, and a
  **painter** that turns both into cells.
- One gesture language: **moving the pointer disturbs** the material, **a click offers** something (a splash, a fly, a
  flower), **holding still invites trust** (the jumper pounces, a butterfly lands).
- It's ambient. A desktop sits behind work, so the centre stays mostly calm, big moments are rare, and nothing may look
  like a loop.

## How it looks

- **One grid:** cells about 13 x 19 pt, Geist Mono SemiBold, one shared glyph set. A laptop has about 8,600 cells.
- **Bodies are lit blocks with dark glyphs carved into them.** Each block is inset 1 pt from the grid line (the mosaic),
  light comes from the top-left, and the glyph ramp `: ; t % S X 8 # @` gets sparser as the block gets brighter.
  Glyphs ride with the body, not the screen.
- **Edges are soft:** the outline cells of a body have no block, only `: ;` or `. ' , \``.
- **A slow shimmer:** a few percent of body cells take one of the seven shared accent colours or a white fleck, and
  re-roll about 2.4 times a second, each on its own beat.
- **Black background with a faint grid** in Dark; paper and ink in Light; Calm dims everything to about 62 %.
- **Seen from above,** with depth shown by size, brightness and drawing order.
- **Sparse:** most of the screen is background. Counts grow with screen area and have a cap.

## How it moves

- **Wants something:** every creature is always after something (food, home, rest), and you can read it from the
  motion, including the hesitation before it acts.
- **Has weight:** headings are springs, speeds ease, bodies swing into turns. Nothing snaps.
- **Touches the world:** motion comes from contact (tails push water, feet pull silk, wings move air).
- **Senses, doesn't know:** creatures react to signals in the material, in a range, not to perfect knowledge.
- **Rests:** idling, basking, re-gripping. Stillness gives motion meaning.
- **Leaves traces that fade:** wakes, ringing silk, pollen.
- **No two alike:** size, timing and temperament vary per creature; seeded randomness.
- **Edges:** soft walls, creatures may slip partly off screen, and they enter from real edges instead of appearing.
- The sim steps at a fixed 60 Hz and looks the same at 15, 30 and 60 fps.

## What it costs

- Budget: no more CPU than the Ocean (about 4 to 5.5 % at 30 fps, 2.5 % at 15 fps), about 100 MB at most.
- What costs is change on screen. Concentrated change is cheap; something rippling over the whole screen every frame
  is the most expensive thing a habitat can do (the Meadow's grass is the worst case today).
- Static layers (ground, settled silk) are drawn once and cached.

## The bar before it ships

- The director judges by eye, in motion. A film or a live sketch comes early; numbers serve the look, never the other
  way round.
- The ten-minute watch at 30 and 15 fps: every point under "How it moves" visible, nothing repeated.
