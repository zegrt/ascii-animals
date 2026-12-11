# Report beach1: the black beach sketch, stage 1 (shore, waves, glow)

Status: done with concerns (the concern: I watched 60 s of continuous real-time motion at 1512 × 982 and about
35 s at 2560 × 1440, not one unbroken two-minute watch; "nothing loops" is backed by a logged 2.5 and 15 minutes
of simulated sea, see Watched)
Board commit: bccdd4e (main: brief beach1 with the director's two corrections)
Commit: the last commit on `beach-sketch` (this report is in it)

## What I built

`Tools/beach-sketch/beach.html`, one self-contained file (Geist Mono from Google Fonts, as the Meadow sketch).
Open it in a browser, full window. The scaffolding is the Meadow sketch's: the same cell grid
(`GridSpec.cell(forWidth:)`), Geist Mono SemiBold, the panel built from a settings list with ↺ resets, Copy
settings and Reset all, Dark/Light/Calm, seeded randomness with a sim stream and an input stream, `?s.key=value`
overrides, `?seed=`, `?warm=`, `?panel=0`, `?debug=1` (exposes `window.__beach`). No habitat code was copied.

- **Clock.** Fixed 1/60 s steps, at most 4 a frame. Frame rate choice 60/30/15 (default 30, the app's live rate);
  everything that flickers is keyed to sim time, so it looks the same at each. Sim time kept to real time at all
  three (measured 0.994–1.000).
- **The view** (correction 1). The sea comes from the top, the beach lies along the bottom. The shoreline wanders
  (two noise octaves, about ±35 pt), and its height is the **Beach height** slider (default 0.33: the lower third is
  sand). Sea: near black, a touch darker further out. Wet band: darker than dry sand; it hides the grain and dries
  over about two minutes. Dry sand: black with a sparse, dim, fixed grain (`. , ' \` ·`).
- **Waves.** No fluid. A wave is a crest line across the world, its numbers worked out per column when it is born
  above the top edge: size along the shore (an envelope plus noise), angle, a crest wobble, break distance, run-up
  and timing. Every crest follows one distance-over-time curve (deep-water speed far out, slowing in the shallows),
  so waves never overtake. It steepens (a brighter, less broken line) as it nears its break distance, breaks into a
  line of glow, runs in as a bore, then each column runs a **ballistic swash**: up the sand at v0 decelerating at g,
  a short stop (0.12–0.57 s, per column), then back at half the deceleration, so the backwash is slower than the
  run-up (the fact check). Run-up height and timing carry two noise scales, so the edge is uneven. About one wave in
  five is a small swell that doesn't break and only laps. Gaps: 9 s around a spread (Period spread). **Sets:** 3 to 5
  bigger waves (1.45–2.2 ×) at an irregular gap around "A big set about every" (±30 %); **Big set now** or **B**
  starts one rolling in from the top (it reaches the shore 15–20 s later on one screen).
- **Swell lines.** Dim, broken line glyphs (`- _ ¯ / \`) drifting down at the crest speed, fading out before the
  break zone, so the sea is never dead. They are separate from the wave crests and are kept dim and sparse.
- **Glow.** A field over each screen's cells, like the Ocean's wake: sources raise it, and every step it blurs a
  little (Glow reach) and decays (Sparkle life, to about 5 %). A second field, the wet sheen, fades over Wet sheen
  life. Only water and wet sand hold it; dry sand never glows. Sources: the break (brightest for its first 0.45 s),
  the bore, the run-up's leading edge (brighter while fast), sparkles under the running sheet, the backwash edge (the
  glow under the sheet drifts back toward the sea with it), the pointer, the click ring and a scrap moving in the
  water. **Plankton patchiness** scales the wave sources: a slow noise over the water (0.2–1.35), so a break lights up
  in patches. Drawn as `. · : *` in the glow colour, denser and brighter with energy, each cell re-rolling at 8 Hz on
  its own phase (one flash lasts about 0.12 s, the fact check's 0.1 to 0.3 s). Above 1.25 a cell becomes a lit block
  (inset mosaic) in the glow colour with a dark carved glyph from the skin ramp, sparser as it gets brighter: big
  breaks and sets, for well under a second. The sheen is a faint tint plus a sparse `.`. Glow colour: cyan
  (110, 230, 255) by default, or the system accent (CSS `AccentColor`, macOS blue where the browser can't tell), as
  the app's Wake colour setting. A third chip, **Plankton blue** (about 474 nm), is there only to judge against
  cyan, as the fact check suggests; it is not a proposed setting.
- **Gestures.** Move: a glowing trail through water and wet sand, by speed, nothing on dry sand (pointer samples keep
  their timestamps, so the trail is the same at 15 fps). Click: a scrap of seaweed (a strand of 4 to 6 cells,
  olive blocks with carved glyphs and soft ends). In the water it lands with an **expanding ring** of glow (I chose
  the ring by look; it reads better than a ripple grid at this cell size), then drifts. A bore carries it, a swell
  only nudges it; on the sand the run-up carries it up and the backwash drags it back less, so it strands at the top
  of the swash. Where no water reaches, it stays. The 13th scrap fades out the oldest. Hold still: nothing.
- **Several screens** (correction 2). The **Desk** choice: One screen (the window); Monitor over laptop (2560 × 1440
  directly above 1800 × 1169, centred, the director's desk); Side by side (a 1728 × 1117 laptop, top 180 pt lower,
  beside a 2560 × 1440 monitor: bottoms 1297 and 1440). The desk is drawn scaled into the window with a bezel gap
  and a label under each screen. The world is the macOS arrangement (pt, touching edges); every screen uses the
  widest screen's cell. **One habitat across displays** (on by default): one world, the beach along the bottom of the
  lowest screen under each stretch, sea above it, so the monitor over the laptop is sea and its waves roll on down
  into the laptop and break there. Waves, glow stamps, rings and seaweed cross touching edges. Where the lowest
  screen changes, the higher shore bends toward the other over 320 pt, clamped just past its own bottom edge: on the
  director's desk the monitor's overhangs beyond the laptop keep a beach that curves off their bottom corners (see
  Noticed 1); side by side it is one shoreline along both bottoms. Off: each screen its own world, beach and sea.
- **Themes.** Dark first. Light: paper sand with ink grain, the sea a grey-blue ink wash, swell, foam and swash as
  ink lines, the glow as dark teal ink marks, breaks as pale tinted tiles with ink carved in (Web's `tone` on paper).
  Calm: everything at 62 % toward black or paper, and a sparser sheen.
- **Cost.** The compositor draws only the cells that changed since the last frame (ground, the cell's top and left
  grid lines, block, glyph), so the grid, the still sea and the dry sand's grain are drawn once. My first version
  blitted two full-screen layers a frame, about 22 ms flushed at 2560 × 1440; this is what fixed it (numbers below).

## Watched

All in a Chromium preview tab driven by the T3 browser tools, with the panel hidden. For motion I recorded the tab
and pulled frames out with ffmpeg; for exact moments (a break, a set, a click) I paused and stepped the sim.

| Size | Theme | fps | What and how long |
| --- | --- | --- | --- |
| 1512 × 982 | Dark | 30 | 60 s continuous recording (frames every 3 s, full-res crops at the strokes) with two pointer strokes and a click in the water; about 70 s more on the first run (18 s recorded, with strokes and three clicks) |
| 1512 × 982 | Dark | — | Stepped stills: a normal break, a bore, a set break with the block mosaic, the ring, seaweed in the water, on wet and on dry sand, a pointer trail |
| 1512 × 982 | Light | — | Stepped stills: a set break (tiles), the ring, seaweed |
| 1512 × 982 window | Dark | 60 / 15 / 30 | Monitor over laptop, across on and off; side by side: about 10 s live each plus stepped stills of a set breaking; fps and sim-time checks, 3 s at each rate |
| 2560 × 1440 | Dark | 15 | About 35 s live (a set breaking, run-up, backwash), snapshots 3 s apart: the recorder captured no frames at 5120 × 2880 |
| 2560 × 1440 | Dark | 30, 60 | About 10 s each, for frame time |
| 2560 × 1440 | Light, then Calm Dark | 60 | About 9 s and 6 s, a snapshot of each |

- **Nothing loops.** In the 60 s watch no two waves looked alike: they differ in size, angle, where along the
  shore they are big, and run-up shape. To cover two minutes and more, I logged every wave over 150 s and 900 s of
  simulated sea (seed 21). Sizes 0.27–2.23 (set), angles −0.044 to 0.059, peak run-ups 20–134 pt; over the 900 s
  the gaps between ordinary waves ran 10th percentile 5 s, median 8.9 s, 90th 12.6 s.
- **The top stays calm.** Above the shore there are only the dim swell lines and the wave crests, plus glow where
  you stir. All the bright change is in the shoreline band (the bottom 35 to 45 % on one screen).
- **Family look.** Grid lines (white 5.5 % / ink 8 %), Geist Mono SemiBold, blocks inset 1 pt (the break mosaic,
  the seaweed), soft scrap ends, sparse.

## Frame time at 2560 × 1440 (device pixel ratio 2, 76 × 197 = 14,972 cells)

- In-page measure (`performance.now` around steps and drawing, the panel's stats line): median 0.3–0.8 ms a frame
  at 60/30/15 fps, max 2.7 ms.
- With the GPU work flushed (a 1-pixel `getImageData` after each frame, 60 frames): median 0.6 ms at 30 fps
  (2 steps), 1.3 ms at 15 fps (4 steps), 0.6 ms at 60 fps; p90 0.7 / 1.5 / 0.7 ms. Typically 180 to 460 cells change
  a frame. Desk layouts (two screens, 1512 × 982 window): 1.7–3.8 ms in-page before the diff compositor; I did not
  re-measure them after it.

## Slider defaults

| Group | Control | Default |
| --- | --- | --- |
| Glow | Glow brightness | 1.00 × |
| | Glow reach | 1.00 × |
| | Sparkle life | 1.0 s |
| | Wet sheen life | 4.0 s |
| | Glow colour | Cyan (System accent, Plankton blue) |
| Waves | Wave size | 1.00 × |
| | Period spread | 0.50 (mostly 6–12 s around 9 s) |
| | A big set about every | 3 min (±30 %) |
| | Swell visibility | 1.00 × |
| Shore and screens | Beach height | 33 % of the bottom screen |
| | Desk | One screen |
| | One habitat across displays | On |
| View | Frame rate | 30 fps |
| | Theme / Calm / Grid lines | Dark / Off / On |

Fixed in the code, not sliders: mean wave gap 9 s, crest speed 46 pt/s deep and 22 pt/s shallow, ordinary run-ups
20–80 pt and sets up to 150 pt, the wet band's drying (50 s time constant), seaweed kept 12.

## Noticed

1. **The monitor's overhang gets a beach.** On the director's desk the monitor is 760 pt wider than the laptop, so
   by the rule ("the lowest screen under each stretch") the 380 pt on each side has the monitor as its lowest screen
   and gets a beach, curving off the monitor's bottom corners. Over the laptop the monitor is all sea, as asked. If
   the director wants the whole monitor to be sea, the rule needs a change (for example: a screen with any screen
   below it is all sea, and the shore runs off its corners).
2. **The gaps are drawn, not travelled.** The world is the macOS arrangement with touching edges, so a wave crosses
   from the monitor into the laptop with no delay. The bezel gap is only drawn. If "the real gaps" meant physical
   distance the waves should cross, that's a different world model.
3. **Dark is very dark.** At the defaults, between waves the screen is nearly black for several seconds, and the
   swash glow is a thin band. That fits "light that comes and goes", but it may read as too little on a 2560 × 1440
   screen. Try Glow brightness 1.3 to 1.5 and Wet sheen life 6 s by eye.
4. **The block mosaic is for sets.** An ordinary break rarely passes the block threshold; sets and the odd big wave
   do. Lowering the threshold (1.25) would bring blocks to more breaks.
5. **The desk view is small in a laptop window** (scale about 0.35, cells about 4.5 px), so glyphs are hard to read.
   It is best judged in a big window, or with the browser zoomed out on a large screen.
6. **Swell speed sets the travel time.** From the monitor's top to the laptop's beach a crest takes about 50 s, and
   about 18 s on one laptop screen; Big set now takes that long to arrive. Judge by eye whether the swell should be
   faster.
7. **Light's sea wash may be heavy.** The grey-blue wash reads as a solid band; a paler wash with more ink lines may
   be closer to "paper and ink".
8. **Fact check items not built:** spent plankton (a path stirred again and again glowing less), and plankton blue as
   the default (it's a chip to compare only).
9. **The recorder** in this browser tool could not capture a 5120 × 2880 tab, so the 2560 × 1440 watch is from
   snapshots, not a film.
