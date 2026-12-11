# Brief beach1: the black beach sketch, stage 1 (shore, waves, glow)

Size: Design (concept approved: the director's "ok", 2026-12-11, to `docs/plans/2026-12-11-black-beach.md`)
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, new, from main. Commit and push only there.

## Objective
A live web sketch of the black beach's first stage, for the director to watch and play with in a browser, the way the
Meadow began (`Tools/meadow-sketch/meadow.html`). Stage 1 is the place itself: the shore, the waves and the glow.
No crabs or visitors yet (stages 2 and 3, after the director has seen this one).

Read first, in this order:
1. `docs/plans/2026-12-11-habitat-fundamentals.md` (what makes a habitat ours).
2. `docs/plans/2026-12-11-black-beach.md` (the concept; follow it).
3. `docs/plans/2026-11-20-family-details.md` sections 2.1 and 2.7 (the family look in numbers).
4. `Tools/meadow-sketch/meadow.html`: reuse its scaffolding (cell grid exactly as the app draws it, Geist Mono
   SemiBold, the slider panel built from a settings list, Dark/Light/Calm, the pointer handling). Don't copy its
   habitat code.

## Do
1. `Tools/beach-sketch/beach.html`, one self-contained file, running full window at 60 Hz fixed steps (the app's
   clock: fixed 1/60 s, at most 4 steps a frame), with an fps choice of 60/30/15 that looks the same at each.
2. **The view, from above:** the sea comes in from the top of the screen and the beach lies along the bottom edge
   (correction, the director, 2026-12-11: "i want the beach to be at the bottome dge and the oean to come from the
   top"). Waves roll down the screen and break on the sand. A wandering shoreline whose height is a slider (start:
   the lower third is beach); wet band; black dry sand along the bottom with a sparse, dim, static grain (drawn
   once). Dim swell lines drift down toward the shore so the water is never dead.
3. **Waves:** no fluid simulation. Each wave is a crest line along the shore that steepens, breaks into a line of glow,
   runs up the sand as a thin sheet that decelerates (ballistic run-up, worked out per column along the shore, with
   noise so the edge is uneven), stops, and slides back. Every wave differs in size, angle and run-up shape; no fixed
   cycle. Every few minutes a set of bigger waves runs further up (have a slider or key to trigger one now, so the
   director doesn't wait).
4. **Glow:** a field over the cells, like the Ocean's wake: sources add energy, it decays and blurs, and it may drift
   with the backwash. Sources in this stage: breaking crests, the run-up's leading edge, the backwash, the pointer,
   and the click. Sparkles die in about a second, the wet sheen over a few seconds. Light glyphs `. · : *` in the glow
   colour, denser and brighter with energy; the brightest break may use the block mosaic for a moment. Dry sand never
   glows. The glow colour is the app's Wake colour: cyan (110,230,255) by default, with the system accent as an option.
5. **Gestures:** move = a glowing trail through water and wet sand, nothing on dry sand. Click = a scrap of seaweed
   lands: in water with a ring of glow (an expanding ring or a small cell-size ripple grid, your call by look), then the
   waves carry it in; on sand it stays. Hold still: nothing yet (it belongs to the crabs).
6. **Several screens** (the director, 2026-12-11: "also keep in ming multiple screens"): a layout choice in the
   panel that draws the desk scaled into the window, with the real gaps between screens: one screen; a 2560x1440
   monitor directly above a 1800x1169 laptop (the director's desk); two screens side by side with different bottom
   edges. One beach across the desk: along the bottom edge of the lowest screen under each stretch, sea above it, so
   waves from the monitor roll down into the laptop and break there; a screen with a screen below it gets no beach.
   Waves and glow continue across touching edges as one world. Plus "one habitat across displays" off: each screen
   its own beach and sea. Same grid in every screen (the widest screen's cell size, as the app does).
7. **Themes:** Dark first and best. Light as the concept says (a beach by day in paper and ink). Calm as the app does.
8. **Sliders** for what the director will want to judge by eye: glow brightness and reach, sparkle life, sheen life,
   wave size and period spread, set frequency, swell visibility. Keep the list short.

## Checks (by eye, in motion)
- Look at it yourself in a browser at about 1512x982 and at 2560x1440, in motion, before reporting: say which sizes,
  themes and fps you watched, and for how long.
- Nothing loops in two minutes of watching; no wave looks like the one before.
- The top two thirds of the screen stay calm.
- The family look holds: grid, font, inset mosaic where blocks are used, faint grid lines, sparse.
- Note the sketch's frame time at 2560x1440 (the browser's own measure), so we know it's cheap.

## Rules
- Sketch only: no app code, no Swift, no changes outside `Tools/beach-sketch/` and `reports/beach1.md`.
- Don't launch the app, touch the wallpaper, ~/Applications or the app's defaults.
- No local folder paths, names or emails in files or commits.
- Don't invent features beyond the concept; anything you think should change goes under Noticed in the report.

## Output and done when
Commit `Tools/beach-sketch/beach.html` and `reports/beach1.md` (what you built, what you watched and at what sizes,
frame time, slider defaults, Noticed) on `beach-sketch`, push it, and end with:
`report in: beach1, <status>, beach-sketch @ <hash>`.
