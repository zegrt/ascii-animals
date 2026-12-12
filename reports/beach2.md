# Report beach2 (part A: stills, A2: bigger, A3: outlines, A4: light and structure)

Status: part A4 ready, with concerns; part B not started (waits for go)
Board commit: ce3bce4 (part A4); 97a5fb9 (A3); 6bc7397 (A2); abcfb54 (A)
Work commit: the commit that updates this report on `beach-sketch` (parent 175f610); A3 was 175f610, A2 867fd30,
  A d226dc5
Observed before editing: the brief at ce3bce4 ("Part A4"); the Web's spider painter again (`WebPainter.swift`,
  `drawSpider` and `sample`: the levels, the cross and folium, legs as glyphs on dim blocks, the accent and fleck
  rates) and the garden spider's numbers in `Spider.swift`; beach-sketch at 175f610.
Checks run: the sheet, its greyscale and the scene at viewing size (DPR 2, saved at 144 dpi so they open at point
  size) and at full size; the lit alert crab's cells compared one by one with the A3 outline's at the same place.
Target check: Chromium (the preview browser) at the director's laptop size, 1800 x 1169 pt, DPR 2; the app was not
  launched (sketch only).
Files changed: `Tools/beach-sketch/crab.html` (A4: a lit section at the end; the A3 outlines and the older painter
  are kept), `Tools/beach-sketch/stills/crab-lit.png`, `crab-lit-grey.png`, `crab-lit-scene.png` (new), this report.
  `swash-test.html` is unchanged.

## Part A4: light and structure (claw-led, 15 cm)

The director chose the claw-led outline at 15 cm. This part fills that outline in the family's look: lit blocks
inset 1 pt with dark glyphs carved into them, light from the top left, soft edge glyphs where a cell is only partly
covered.

- **`stills/crab-lit.png`**: three poses across (resting at the burrow with eyes down, on the move with claws
  lower, alert with claws up), each on dry sand, wet sand and the thin film, with the Web's garden spider in its
  real look in the last column. The bottom row has the flat A3 outline beside the lit alert crab, at the same place
  on the same sand. `crab-lit-grey.png` is the same in greyscale.
- **`stills/crab-lit-scene.png`**: a whole swash frame (12.6 s, wave 2 draining) at true size: alert on the wet
  sand on the left, on the move in the middle, resting at its burrow on the dry sand on the right.

The outline still shows through: the lit alert crab covers the same cells as the A3 outline, except two eye-stalk
cells added and four arm cells cleared beside the eyes (133 blocks against 135). Only what fills the cells is new.

How it's lit:

- **Shell as a dome.** Brightest a little in from the front left (level about 230), falling off to the edges and
  the back (about 90), the narrow back a step dimmer again, and its soft edge cells dimmer too. Carving follows the
  light: `:` and `;` where bright, `t` and `%` where it turns away, never the heaviest glyphs.
- **Real marks instead of random carving.** A darker line along the front edge (`-` on slightly dimmer blocks,
  the front edge sits on a row line so it draws straight). The eye sockets at the front corners as dark cells (with
  eyes down, `=` in them: the eye lying in its groove). The H groove across the middle as darker `#` cells, two
  short grooves joined by one across. A faint mottling of a few percent in the level, a few cells across.
- **Legs and arms:** lit blocks a step under the shell (legs about 140 to 160, arms about 170 to 190, the left side
  a touch brighter, facing the light), a line glyph along each segment, and darker blocks at the joints (hip, knee, elbow).
  Tips stay pointed with edge glyphs.
- **Claws:** the brightest parts after the shell's highlight (palms up to about 230 at their lit side, fingers
  about 180 to 220, paler toward the base). The cells next to each eye are kept clear of claw and arm, so the small
  claw stands apart from the eye with a dark cell between.
- **Eyes:** raised, a dark cell with a pale `o` on top of a short `|` stalk at each front corner.
- **Accents and flecks:** about one cell in a hundred for accents and a little more for flecks (the spiders use 6 %
  and 4 %), none cyan. Each crab shows one or two.

The poses: **resting** is crouched at the burrow mouth, legs folded so only the upper leg and a stub past the
knee show, both claws folded across the front (the big one over the small), eyes down. **On the move** walks to its
right: the leading legs reach, the trailing ones gather, one pair on each side in the air and shorter from above;
claws carried lower and closer in front, eyes up. **Alert** is the A3 outline: claws held up and open, eyes up.

**Watched.** At viewing size the crab now reads rounded rather than as a tile field: a pale front left falling off
to a dimmer back, the H visible as a darker mark in the middle, a straight dark front edge with the eyes standing on
its corners. Legs read as jointed limbs a step under the shell. On all three sands the shell and claws are the
brightest things in the panel; in greyscale the order holds (claws and the shell's front left first, then the
legs, then the edge glyphs). Next to the spider the two look like one family: lit blocks, carved glyphs, line
glyphs on the legs; the crab is paler and its carving sparser. In the scene the three crabs read as crabs at a
glance, and the resting one reads as tucked in by its burrow's spoil.

Part A4 rulings:

- **Carving is driven by light and by the marks only,** with no per-cell jitter. The spiders' carving jitters by a
  glyph either way; on the crab that made the marks unreadable.
- **The shell's front edge is snapped to a row line** when the crab is placed, so the broad straight front draws
  as one straight row. In motion that will need care (part B): either keep the snap while it walks sideways, which
  it mostly does, or accept a front edge that is softer between rows.
- **The leg blocks are lit, with dark line glyphs,** not the Web's bright glyph on a dim block. The brief asks for
  lit blocks; the Web's legs are dim blocks with a bright stroke. Cost if wrong: one more difference from the Web.

Part A4 concerns:

- **The big claw's gap reads only as edge glyphs.** At 15 cm the two fingers' tips are about two cells apart, but
  the gap between them is partly covered, so it shows as a soft notch, not a clear dark V. It is the A3 outline's
  claw; a clearer gap means a little more spread or longer fingers, which changes the outline.
- **The claws sit a little apart from the body** in the alert pose: the arms are a step dimmer than the claws and
  cross the grid diagonally, so they read as a thin link. Brighter arms would tie them on but compete with the
  claws.
- **The thin film panels:** the film at 14.3 s is a band about eight rows deep, so on that row the crab's body is on
  the film and its legs reach onto the water above and the soaked sand below.
- **Flecks show as white glyphs** on one or two cells of each crab; frozen in a still they look like small lights.
  In motion they would re-roll as on the spiders. Fewer or none is one number.

## Part A3: outlines first

The director on the 10 cm sheet: "looks like a box", and "also even biger crab". The crab had been the spider painter
scaled up. This time each crab is designed from what a crab reads by from above, drawn as a flat silhouette: one
pale tone, cells fully on (a block inset 1 pt) or a soft edge glyph where a cell is only partly covered, no shading,
carving or accents.

- **`stills/crab-outlines.png`**: top row, at a 15 cm shell, the real, leg-led and claw-led crabs, then the Web's
  garden spider and the Meadow's monarch at their own sizes in the same tone. Bottom row: the three crabs at 20 cm.
- **`stills/crab-outlines-scene.png`**: the three 15 cm crabs on the swash frame at true size (12.6 s, wave 2
  draining), real on the left, leg-led in the middle, claw-led on the right.

How each crab is built (all in shell widths, so the three differ only in their numbers):

- **Shell:** a rounded trapezoid: a broad straight front, the sides bulging a little, the back about 40 % of the
  front's width. At 15 cm it is 11 cells by 5 rows; at 20 cm 15 by 7.
- **Legs:** four a side from the shell's edge, fanned: the front pairs angle forward and bend further forward at
  the knee, the back pairs back. Each tapers to a point. A leg is never thinner than one cell along its line (as the
  Web's legs are filled cells), so it reads as a limb, not a dotted line.
- **Claws:** a palm and two fingers with a gap, on an arm; the big one on the crab's right.
- **Eyes:** a knob on a short stalk at each front corner, standing just out past the front edge.

The three:

| | legs | claws | across with legs, 15 cm / 20 cm |
|---|---|---|---|
| real (ghost crab) | about 1 cm thick, span about 2.6 shells | folded in front, big about half the shell, barely open | 25 / 33 cells |
| leg-led | thick and long, span about 3 shells | as the real one's | 29 / 39 cells |
| claw-led | as the real one's, a little thicker | held out wide of the eyes and forward, open, pincers turned inward; the big one about as long as the shell is deep | 25 / 33 cells |

Same scale: the spider is 23 cells across and 17 rows long (its front legs reach far forward), the butterfly 21 by
10. So a 15 cm crab is already a little wider than either; at 20 cm it is about a quarter of the screen's width.

**Which reads as a crab fastest:** the claw-led one. The open, raised claws are the one shape no other animal in the
family has. The fanned legs make it "crab or spider"; the claws settle it. The leg-led one is the closest to the
spider: at a glance it is a body with many legs, and only the wide shell says crab. The real one's claws are one or
two cells in front of the shell, so it reads as a wide bug until you look for the claws. At 20 cm the claw-led
crab's big claw shows its gap clearly (a V of two fingers); at 15 cm the gap is one cell and still reads.

Part A3 rulings:

- **Legs and thick fingers are at least one cell wide along their line.** Sampled only by the family's five points,
  a 1 cm leg broke into a dotted row of edge glyphs. The Web does the same for its legs.
- **The panels are on a near-black ground, not sand,** so the five outlines compare like with like; the scene
  still shows them on the real sand.
- **The spider and butterfly are drawn from their code,** in the same flat tone: the Web's `araneus` at rest at its
  laptop size (body about 130 pt), the Meadow's monarch with wings open at its 22-cell span, no pattern.

Part A3 concerns:

- **The claw-led pose is a squared-up pose.** Ghost crabs hold their claws out like that when confronted; walking,
  they carry them lower and closer. If the director picks it, the claw-led proportions could lower the claws when
  the crab is on the move and raise them when it stops.
- **At 15 cm the trapezoid shows only at the corners.** The back narrows by two cells a side over five rows; most of
  "not a box" comes from the fanned legs. At 20 cm the shape is clearer.
- **The claw-led crab's eyes sit near the arms' roots,** and at 15 cm they partly merge with the arms.
- **The flat tone is loud on the sand.** In the scene the outlines are the brightest thing on the screen, far above
  the lace. That's this stage by design; light and structure come next.
- **Grid wobble not checked at these sizes.** The outlines sit at fixed positions; part B should check them moving.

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
