# Brief beach1b: how the water looks (reference, then three still studies)

Size: Design
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, from its tip d12db65. Commit and push only there.

## Why
The director on stage 1: "nipe doesnt look or feel right the water stuff". The manager's diagnosis, which the
director agreed with ("yeah i hope so"):
1. The water has no body: sea and wet sand are flat tints with hard rectangular steps, nothing alive on the surface.
2. Waves are thin, almost straight dotted lines (they read as a scanline), not wide, ragged masses of foam that churn,
   leave lace and run up with a scalloped front.
3. The glow doesn't read as light: tiny `. · :` dots are pinpricks at our cell size; light needs mass and falloff.
4. The motion is stiff: a line slides; no turbulence, no foam swirling or streaking back with the backwash, no flow.
5. The shoreline is too straight: real beaches have cusps (scallops), which make the swash read.
6. (The director, later: "it also felt stop motion and not smooth enough even at 60 fps".) Likely cause: everything
   snaps to the 13 x 19 pt cells and the crests move slowly (22 to 46 pt/s), so a line jumps a whole row about every
   half second; the 8 Hz sparkle re-roll adds a flicker. The sharks move smoothly on the same grid because edge cells
   take their brightness from how much of the cell the body covers (five samples a cell), so motion shows as
   brightness sliding between cells. Measure first (how often a crest changes row, what flickers), then fix the cause.
Underneath: in our other habitats the material is mostly invisible and only traces show; here the water is the hero,
so it needs a look of its own.

## Do
1. **Reference first.** Find 8 to 12 top-down (drone) images or video frames: waves breaking on a beach by day, the
   swash and backwash, beach cusps, and bioluminescent waves at night (from above where possible). Keep the images out
   of the repo (licences): only their URLs go in the notes. Write `Tools/beach-sketch/reference.md`: for each, one
   line on what it shows, then a short list "what makes water read from above" (foam mass and its edges, lace, the
   run-up front, backwash streaks, cusps, how the light falls off, where it's dark). Name what they do; don't trace
   them (`look.reference-not-geometry`).
2. **Fix the base for all studies:** the hard rectangular tint steps on the sea and the wet band.
3. **Three still studies,** each of the same frozen moment on one 1800 x 1169 screen in Dark: one ordinary wave just
   after it breaks, with the previous wave's swash still running up. Two frames per study: the break, and 1.5 s later.
   Change one thing per study, keep the rest frozen (`look.stills-first`):
   - **A, foam as mass:** the broken wave as a wide, ragged band several cells deep, drawn with our family look (lit
     tiles inset 1 pt with dark carved glyphs, in the glow colour, brightest at the front), fraying into lace behind
     it; a scalloped run-up front; cusps on the shoreline.
   - **B, A plus flow:** a small flow field (Stable Fluids at coarse resolution or advected curl noise, your call)
     that moves the foam and glow, so the lace swirls and the backwash pulls streaks seaward.
   - **C, A plus light:** the glow with a falloff around its bright core (dimmer tinted cells and lighter glyphs
     spreading out), so it reads as light, not dots.
4. **Smooth motion, in every study:** no visible stepping or stop-motion at 60, 30 or 15 fps. Moving things fade in
   and out across cells by coverage (as the sharks' edges do) instead of jumping a row; sparkle may twinkle but must
   not make the whole wave flicker. Say what you measured before and after.
5. Each study is also live in the sketch behind a switch (`?study=a|b|c`, and a chip in the panel), so the director
   can watch the study of their choice in motion. The old stage 1 look stays reachable as `?study=0`.

## Checks
- Look at each still yourself at full size and at a phone-ish small size, and in greyscale (`look.viewing-size`);
  say which you looked at.
- Watch each study in motion at 60 and 15 fps (a recording or frame sequence) and say whether anything steps.
- The rest of the screen stays calm; the cost stays small (note frame time at 2560 x 1440 for B, the flow study).

## Rules
Sketch only, in `Tools/beach-sketch/` and `reports/beach1b.md`. No app code. No images from the web committed. Don't
launch the app or touch the wallpaper, ~/Applications or the app's defaults. No local paths, names or emails in files
or commits. No crabs yet.

## Output and done when
Commit `Tools/beach-sketch/reference.md`, the stills as PNGs in `Tools/beach-sketch/studies/` (a-break.png,
a-later.png, b-…, c-…), the updated `beach.html` and `reports/beach1b.md`; push; end with
`report in: beach1b, <status>, beach-sketch @ <hash>`.
