# Brief beach2b: the crab as one body, in motion (fresh start)

Size: Design (the director's "ok" to the crab fundamentals, 2026-12-12)
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, from its tip 915923c. Commit and push only there.

## Why
Four rounds of crab stills (beach2 parts A to A4) each missed a fundamental: the crab was the spider's painter
scaled up and posed for one picture at one angle. After a step back the director approved one page of
fundamentals: `docs/plans/2026-12-12-crab-fundamentals.md` on main. **Read it first; it is the spec.** The
reference photos it summarises are described there.

This is a fresh start. Don't build on the A-part drawing in `crab.html` (hand-placed cells, the front edge snapped
to a row, one angle). Its stills are a record of what not to do. You may reuse the shared sampling and lit-block
helpers, and the swash test is the approved ground.

## Do
1. **One body, like the Web's spiders** (`Sources/OceanKit/Web/Spider.swift`: one body object read by both the sim
   and the painter, feet planted in the world, a foot only moves when it steps, a sprung heading). The crab:
   position, sprung heading, body height (crouched to standing), a rounded square shell a little wider at the front,
   four legs a side (hip, knee, foot), two arms with claws (one bigger), two eye stalks (up or down). 15 cm shell at
   the 2 m camera. The painter samples the body every frame at any angle; no hand-placed cells, no snapping.
2. **The look,** per the page: shell lit as a dome with a faint groove and a lighter rim; legs the main read, broad
   and as pale as the shell, darker joints, pointed tips, line glyphs that follow each segment's angle (never rows
   of `-`); dark eyes on pale stalks; claws tucked in front by default; accents about 1 %, none cyan. Pale but quiet:
   the shell's highlight is the brightest crab cell. Add a `?crab=` brightness parameter (1 = your choice) so the
   director can judge loudness.
3. **The threat stance:** rises on the back legs (body tilted up, so shorter from above), claws raised and open,
   facing the threat. The director's chosen A3 claw-led outline is the target shape for this stance.
4. **Signature motion:** walks sideways with the leading legs pulling and the trailing legs pushing in alternating
   groups, body low with a small bob; runs in bursts (ease in over a few frames, a short skid, then still); freezes
   completely (only the eyes move); turns by stepping, the heading sprung. Feet stir the glow on wet sand.
5. **One clip, scripted, one crab,** at true size on the swash test, 2 m camera, 30 to 40 s, 60 fps:
   `clips/crab-body-v1.mp4`. It walks sideways, turns through every heading (a full circle over the clip, plus
   diagonals held for a moment), runs a burst and freezes, rises into the threat stance facing a scripted pointer,
   and settles back. No foraging or burrow behaviour yet.
6. Frames from the clip as stills: the crab at eight headings (0, 45, 90 ... 315), the threat stance, and a freeze,
   at viewing size and in greyscale: `stills/crab-body-headings.png`, `stills/crab-body-poses.png`.

## Checks
Before reporting, check the result against the page's "How it's judged" list and say how each item went: true size;
reads as a crab at every heading at viewing size; nothing breaks up at diagonals; the legs read as limbs; motion has
weight; no cell flicker as it moves (the smoothness measure at 60 and 30 fps); loudness against the water. Frame
time at 2560 x 1440.

## Rules
Only files in `Tools/beach-sketch/` (a new `crab-body.html` beside the swash test is fine), the clip, the stills
and `reports/beach2b.md`. No app code. Don't launch the app or touch the wallpaper, ~/Applications or the app's
defaults. No local paths, names or emails in files or commits.

## Output and done when
Commit and push on `beach-sketch`; end with `report in: beach2b, <status>, beach-sketch @ <hash>`.
