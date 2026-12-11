# Brief beach1c: one motion test of the water at the close camera, from scratch, on a fluid sim

Rewritten 2026-12-11 (the director: "buld from scratch with the fluid sim shit in already"): this replaces the
first version of this brief. Nothing from `beach.html` is reused.

Size: Design
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, from its tip 4fca19c. Commit and push only there.

## Why (the manager's step back, the director's "ok", 2026-12-11)
Two rounds on the water failed ("still needs work"; the pointer: "atrocious"). The root cause was not the drawing:
- **No camera was decided, and the scales clash.** The waves were drawn as if the screen showed about 30 m of beach
  (run-ups 20 to 150 pt, crests 46 pt/s), so a wave is a few cells deep and reads as a strip whatever we draw. The
  crabs were planned at 4 to 5 cells for a 5 cm shell, which means about 2 m across the screen. One camera, one true
  size per object (the playbook's principle 6).
- **Our look is good at bodies; the water was drawn like a trace.** At the far camera it has no shape big enough for
  our cells, so effects (mass, flow, halo) were surface fixes to a structural fault (`look.fix-structure`).
- **The pointer was drawn as a paintbrush** (a bright disc every half cell along any move over water), so ordinary
  mouse use scribbles over the desktop. In Ocean, Web and Meadow the pointer is never drawn; you feel it through the
  world's own shapes (fish scatter, silk rings, flowers sway).
- **The whole place came before the core look worked.** This task is only the core: one wave cycle.

## Do
1. **Reference, close up.** Top-down or near top-down footage and photos at standing height: swash running up over
   sand and draining back by day (the sheet, its front, the lace, how it drains), and the glowing shoreline at night
   up close. URLs only in `Tools/beach-sketch/reference.md` (add a "Close up" section), with what each shows and a
   short list of what makes it read. Find real numbers for a small swash (front speed, run-up time, drain time, foam
   lace size) and cite them; say where you had to estimate.
2. **The scale sheet.** At the 2 m camera a 1800 pt wide laptop screen shows 2 m of beach (900 pt a metre); at the
   5 m camera, 5 m (360 pt a metre). Every size and speed in the test comes from real metres and seconds through that
   one number. Put the sheet at the top of the test file.
3. **A real fluid sim at the core, from the first line.** Built from scratch, no code from `beach.html`.
   - The water is simulated, not scripted: a depth-averaged **shallow-water** sim (water height plus velocity on a
     grid), so a sheet runs up the sloping sand, thins, stops and drains back by itself, and dry sand is simply
     height zero. Waves are fed in at the top edge as pulses of water, each different.
   - **Foam and glow are dye carried by the flow,** the way the well-known WebGL fluid demo carries its colour
     (paveldogreat.github.io/WebGL-Fluid-Simulation, Stable Fluids, GPU Gems ch. 38), with vorticity confinement so
     it swirls and laces. Glow is made where the water is stirred (fast flow, the front, the pointer) and fades fast.
   - Run it on the GPU (WebGL2) if you can, since the app would run it as a Metal pass; the sim grid is finer than the
     cells and independent of them, and the cells sample it by coverage so nothing steps.
   - If shallow water won't behave, fall back to incompressible Stable Fluids with a scripted water edge, and say so.
4. **The test:** `Tools/beach-sketch/swash-test.html`, its own new file. One 1800 x 1169 screen, Dark, no panel. Sea comes in from the
   top, sand below. A loop of single wave cycles, each different: a foam sheet arrives, slides up the sand, slows,
   stops, slides back, its lace drains, the wet sand darkens. The glow lives in the moving water: brightest along the
   front, sparkling while it moves, going dark as it stops. Between waves: dark wet sand, a few sparkles, calm.
   A switch `?camera=2|5` sets the camera; nothing else differs.
5. **The pointer:** a finger through water, put into the sim as a small moving obstacle or push, so its wake comes
   from the fluid. In a moving sheet: a small V wake opening behind it, with sparkles that die in a fraction of a
   second. On wet sand: a few brief sparkles at most. On dry sand: nothing. Never a stroke of
   light. Ordinary mouse moves between waves should barely show.
6. **The clips:** two recordings at full speed, 25 to 30 s each, one per camera, 1800 x 1169, with a scripted pointer
   path that crosses a sheet at least once and wet sand between waves. mp4 under about 10 MB each in
   `Tools/beach-sketch/clips/`. Say the real frame rate of the capture.

## Checks
- Watch both clips yourself at full speed and say what you saw. Smoothness as measured in beach1b (no cell jumps at
  60 and 30 fps).
- Each still frame at viewing size and in greyscale (`look.viewing-size`).
- Note frame time at 2560 x 1440 and how much of the screen changes per frame while a sheet moves (the energy cost).

## Rules
Sketch only, in `Tools/beach-sketch/` and `reports/beach1c.md`. No app code. No web images or video committed. Don't
launch the app or touch the wallpaper, ~/Applications or the app's defaults. No local paths, names or emails in files
or commits. No crabs, sets, panels or several screens in this test.

## Output and done when
Commit the reference notes, `swash-test.html`, the two clips and `reports/beach1c.md`; push; end with
`report in: beach1c, <status>, beach-sketch @ <hash>`.
