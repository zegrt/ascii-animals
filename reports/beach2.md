# Report beach2 (part A: stills, and A2: bigger)

Status: part A2 ready, with concerns; part B not started (waits for go)
Board commit: 6bc7397 (part A2); abcfb54 (part A)
Work commit: the commit that updates this report on `beach-sketch` (parent d226dc5); part A was d226dc5
Observed before editing: the brief at abcfb54; the concept (`docs/plans/2026-12-11-black-beach.md`, "Ghost crabs",
  "The camera", "Fact check") and `2026-12-11-habitat-fundamentals.md` on main; the Web's spider body and painter
  (`Sources/OceanKit/Web/Spider.swift`, `WebPainter.swift`, `drawSpider`); beach-sketch at 812b684, the approved
  water.
Checks run: the pose sheet at viewing size (DPR 2, saved at 144 dpi so it opens at point size) and in greyscale on
  each sand; one full frame of the swash test with the crab in it; the same crab at quarter-cell steps.
Target check: Chromium (the preview browser) at the director's laptop size, 1800 x 1169 pt, DPR 2; the app was not
  launched (sketch only).
Files changed: `Tools/beach-sketch/crab.html` (new in A, the size and legs in A2), `Tools/beach-sketch/stills/`
  (A: `crab-water.png`, `crab-offsets.png`, the 5 cm sheet now `crab-poses-5cm.png` and `-grey`; A2:
  `crab-sizes.png`, the 10 cm `crab-poses.png` and `-grey`), this report. `swash-test.html` is unchanged.

## Part A2: bigger (10 cm)

The director on the 5 cm stills: "too small", and chose a bigger crab at the same 2 m camera. The water, camera and
speeds are as approved.

- **`stills/crab-sizes.png`**: one swash frame (12.6 s, wave 2 draining) with the alert crab at 7.5 cm and at 10 cm
  side by side on the wet sand below the film, labelled, at true size. At 7.5 cm the shell is about 5 cells by
  3 rows, about 13 cells across with the legs; at 10 cm about 7 cells by 4 rows, about 17 to 19 cells across.
- **`stills/crab-poses.png`** (and `-grey`): the five poses on the three sands at 10 cm. The 5 cm sheet is kept as
  `crab-poses-5cm.png` (and `-grey`). `crab-water.png` and `crab-offsets.png` are still the 5 cm ones.

What changed in the drawing besides the size:

- **Legs shorter and straighter.** At 10 cm the old legs (about 1.1 shells long, strongly bent) drew as scribbles:
  each knee bent so far that the upper leg ran along the shell's side as a column of `|`. They are now about
  0.8 to 0.9 shells long and nearly straight, so the crab is about 2.4 shells across with the legs out, closer to a
  real one, and each leg reads as one line out to its foot.
- **The resting crouch, tidied.** From above, a folded leg shows its upper part out to the raised knee, and the
  lower part drops almost straight down to the sand, so it shows only a short way past the knee. The resting legs
  are drawn that way: short, clean strokes close to the shell, no crossing. Claws folded across the front, eyes
  down in their grooves (a darker band of `-` across the front corners).
- The film panels use a frame at 14.3 s, where the film is widest for a 30 by 13 cell window (dry and wet sand
  still at 12.6 s). The thin film there is patchy, about half film, with some lace and deeper water.

**Do the poses read apart now?** Mostly, yes. At 10 cm each pose has a different outline. Resting is compact
with short legs and the dark eye band. Alert stands wide with two `o` beads on the front corners and the claws up.
Mid-dash is tilted and lopsided, long legs on one side. Picking has a claw reaching a row or two out in front.
Carrying has the olive scrap above one claw. Alert and picking are still the closest pair: in a still the only
difference is how far the claws reach. In motion the picking claw will move, which should separate them.

**The grid wobble is smaller.** Moved a quarter cell at a time, the 5 cm shell drew as 6 to 10 blocks over 3 or
4 rows; at 7.5 cm 15 to 19 blocks over 4 or 5 rows; at 10 cm 29 to 35 blocks over 6 or 7 rows. In proportion the
change at 10 cm is about a third of what it was at 5 cm, so a walking crab will flicker less. Part B should still
check it in motion.

Part A2 concerns:

- **Accents show more.** With about 30 body cells, the Web's 6 % accent rate puts two or three coloured glyphs on
  each crab (purple, blue, orange, red). Frozen in a still they look like stains; in motion they re-roll as on the
  spiders. If the director finds them busy on the crab, a lower rate is one number.
- **The shell looks a little long.** It's 10 cm wide and 8.2 cm long, but with the claws and eyes in front it
  covers about 6 rows (113 pt) by 7 cells (91 pt), so it reads taller than wide. A flatter, wider shell (closer to
  Ocypode's) is one number if wanted.
- The leg change also applies at 5 cm, so `crab-poses-5cm.png` no longer matches what `crab.html` draws at 5 cm
  (it's the part A record).

## Part A (5 cm)

## What's in the stills

- **`stills/crab-poses.png`**: the five poses across (resting at the burrow with eyes down, alert with eyes up,
  mid-dash to its right, picking at the sand, carrying a scrap), each on dry sand, wet sand and a thin film down.
  Under them, the alert pose at 4, 5 and 6 cm. `crab-poses-grey.png` is the same in greyscale.
- **`stills/crab-water.png`**: a whole frame of the swash test (12.6 s into the clip, wave 2 draining) with one crab
  picking at the wet sand just below the film's edge, at true size.
- **`stills/crab-offsets.png`**: the same alert crab moved a quarter of a cell at a time, across and down (see
  Concerns).

Every panel is a real frame of `swash-test.html` at the 2 m camera, seed 7 (dry and wet sand at 12.6 s, the film at
13.7 s), with the crab drawn over its cells on the same grid. The ground is not repainted.

## How it's drawn

The Web's spider painter, carried over:

- **Shell:** a squarish superellipse, a little wider at the front, 5 cm wide and 4.1 cm long (3.5 cells by 2 rows).
  Each cell is sampled at its centre and four corners, as `drawSpider` does. A covered cell is a lit block inset
  1 pt with a dark glyph carved into it from `: ; t % S X 8 # @`, sparser where brighter, lit from the top-left with
  the Web's `lit()`. A partly covered cell is only a soft edge glyph (`: ;` or `. ' , \``).
- **Claws:** two lit ellipses in front, one clearly bigger (3 cm against 1.9 cm), on short arms. Which side is big
  varies.
- **Eyes:** raised, two pale `o` beads standing just out past the front corners. Lowered, they lie in grooves along
  the front edge, drawn as `-` carved into the corner blocks.
- **Legs:** four a side, two-bone, from hips along the shell's sides to planted feet; knees bend forward on the
  front two and back on the hind two, so they fan out like brackets. Stroke glyphs as the Web's (`- _ ¯ | / \`).
  Each crab's legs differ by a few degrees and a few percent of reach (seeded), so it isn't mirror-perfect.
- **Colour:** pale warm grey (tint 1.08, 1.02, 0.9 on the Web's tone ramp), shell up to about 240. It is the
  brightest body in every panel, above the lace and the film.
- **Shimmer:** the Web's accents and white flecks at its rates (6 % and 4 %). In a still they are frozen, so a few
  cells show one.

The poses: resting crouches low with legs drawn in and claws folded across the front. Alert stands up with eyes
raised and claws held forward. Mid-dash runs to its right: leading legs reaching, trailing legs pushing, two on each
side short (in the air), the body turned a few degrees. Picking reaches the small claw forward to the sand. Carrying
holds a 5 cm scrap of seaweed in the big claw, olive on two cells.

## Watched

At viewing size the crab reads as a pale squarish shell with fine legs out to the sides and two beads at the front
corners: about 8 to 9 cells wide and 4 rows tall, as the brief asks. Eyes up and eyes down are easy to tell apart
(beads past the corners, or none). The big claw shows as one or two brighter cells in front. On all three sands the
shell is clearly the brightest thing. On the film the lit blocks still hold against the cyan-dark water and the
dim lace. In greyscale the shell stays the bright read and the legs a step under it.

In the full frame the crab is small, as it should be at 2 m: one pale mark at the foot of the draining film, about
as wide as a lace hole.

## Rulings

- **A separate file, `crab.html`.** The brief allows one beside the swash test. It loads the swash test (hidden,
  `?debug=1`) for the ground, so the stills sit on the real water and sand and the swash test stays as approved.
  Part B can move the painter into the swash test or keep it apart.
- **Legs are glyphs without blocks.** The Web puts a dim block under each leg cell so legs stand out from the silk.
  Here they made the crab a grid of boxes (a real leg is 2 to 3 mm, a cell is 14 mm), so the shell stopped being the
  read. Pale stroke glyphs alone keep the legs fine. Cost if wrong: one more difference from the Web's look.
- **The raised eyes are placed whole,** one glyph each in the cell under the eye, rather than sampled like the
  shell. Sampled, an eye at a cell edge could vanish.
- **No cyan accent on the crab.** Of the family's seven accents I left out the cyan, because on the beach cyan is
  the plankton's light, and a cyan cell on the crab read as glow. The other six stay.
- **The burrow is drawn by its spoil.** On black sand a dark hole doesn't show, so the burrow is a ring with no grain
  and a fan of brighter grains thrown out in front of it. Only on dry sand; the wet and film rows show the resting
  pose without a burrow, since burrows sit above the reach of the water.
- **The sheet shows the shell sitting on two rows** (see Concerns), the clearer of the positions it can take.

## Concerns

- **The shell's look changes with where it sits on the grid.** At 5 cm the shell is about two rows tall, so moved a
  quarter of a cell at a time it draws as one, two or three rows of blocks (`crab-offsets.png`). A walking crab
  would flicker between these. This is the main thing for part B. Options: snap the drawn shell to the grid and
  let only the legs and the position glide; or ease each cell's coverage like the water's cells; or draw the shell
  a touch taller so it always fills two rows.
- **The 4 cm crab mostly breaks into edge glyphs;** at 4 cm the shell is under three cells, so only two or three
  are full blocks. 5 and 6 cm read. A range of 4.5 to 6 cm might be safer.
- **Some poses are close at this size.** Alert and picking differ mainly in one claw cell, and the dash reads as a
  wide stance more than motion. In motion the dash will carry itself; picking may need the claws to move.
- **The burrow's spoil is faint** on the dry sand; at viewing size it's a few brighter grains.
- **Frozen accents** sit on one or two body cells in most panels (red, blue, yellow); in motion they re-roll about
  2.4 times a second, as on the spiders.
- I looked at the stills, not at the director's screen: the sheet is saved at 144 dpi so Preview opens it at point
  size.

Suggestions: none built.

Noticed: nothing outside the brief.
Pushed and clean: yes, `beach-sketch` pushed; no local changes besides this task's files.
