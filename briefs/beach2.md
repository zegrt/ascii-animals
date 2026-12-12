# Brief beach2: one ghost crab (stills first, then behaviour)

Size: Design (stage 2 of the black beach; the director's "ok", 2026-12-12)
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, from its tip 812b684. Commit and push only there.

## Why
The water is done (the director on beach1e: "cool"). Stage 2 puts one crab on that beach. The concept is
`docs/plans/2026-12-11-black-beach.md` ("Ghost crabs", "The gestures", "Fact check", "The camera"); the shared rules
are `docs/plans/2026-12-11-habitat-fundamentals.md`. The water failed twice when the whole thing was built before
the core was right, so this goes in two parts with a stop between them.

## Part A: stills (stop after this)
1. **True size at the 2 m camera** (superseded by part A2: bigger) (900 pt per metre): a shell about 5 cm, so about 4 cells across; about 9 cells
   with the legs spread. Vary size a little (4 to 6 cm) only in the still sheet, to show the range.
2. **The look:** drawn like the Web's spiders (`Sources/OceanKit/Web/Spider.swift`): lit blocks with dark carved
   glyphs, top-left light, soft edge glyphs; legs with planted feet and two-bone joints. A square carapace, two eyes
   on stalks (down when resting, up when alert), two claws with one clearly bigger, four legs a side. Pale warm grey,
   the brightest body on the screen, readable against dry sand, wet sand and a thin film of water.
3. **Poses:** resting at a burrow mouth (eyes down), alert (eyes up), mid-dash sideways, picking at the sand with
   the claws, carrying a scrap. Each on its sand (dry, wet, under a thin film), at viewing size and in greyscale.
4. A sheet: `stills/crab-poses.png`, plus one still of the crab in a frame from the swash test so the director sees
   it at scale with the water. Then `report in: beach2, part A ready, beach-sketch @ <hash>` and stop until the
   manager says go.

## Part A2: bigger (the director, 2026-12-12)
On the stills: "too small". The director chose the manager's option 1: **a bigger crab at the same camera**. The
2 m camera, the water and its speeds stay as approved. The crab becomes a large pale beach crab, about 10 cm shell
instead of 5 (no longer strictly a ghost crab; keep its look and habits). Its gait, step length, dash distance,
speed and footprints scale with its body, so it stays a real animal in real water.
1. One still from the swash test frame with the crab at **7.5 cm** and at **10 cm** shell, side by side (two
   crabs in one frame, or two frames), so the director picks the size by eye: `stills/crab-sizes.png`.
2. The pose sheet redrawn at 10 cm (`stills/crab-poses.png`, keep the old one as `crab-poses-5cm.png`), with the
   resting crouch tidied (legs tucked, not scribbled). Say whether the poses now read apart at this size.
3. Then `report in: beach2, part A2 ready, beach-sketch @ <hash>` and stop.

## Part B: behaviour (after go)
In `Tools/beach-sketch/swash-test.html`, on the approved water, unchanged.
1. **Rest:** at its burrow mouth in the dry sand near the bottom; only the eyes move.
2. **Forage:** follows each drain down the wet sand in slow sideways steps, picks at the sand.
3. **Dash and freeze:** watches the water, edges down, freezes, then dashes back before the next run-up reaches it.
   The hesitation should be readable. Bursts of 20 to 40 cm; top speed about 2 m/s, eased in over a few frames, a
   short skid, then still. Turns are springs.
4. **It reads the real water:** depth and flow around it from the sim (a small readback near the crab is fine), so
   it runs from actual waves. A run-up that catches it tumbles it a little, never through.
5. **Feet stir the glow:** each step on wet sand or in the film sparkles briefly through the existing glow, nothing
   on dry sand.
6. **The gestures:** a fast pointer nearby: freeze, then bolt sideways. Click: a scrap of seaweed lands there (in
   water the waves carry it; on sand it stays); the crab comes for it stop-start, picks at it, carries a piece off.
   Hold still: it edges toward the pointer in short dashes and freezes, settles beside it; move and it bolts.
7. A clip at the 2 m camera, 45 to 60 s, 60 fps, `clips/crab-v1.mp4`: rest, forage, flee a wave, a fast pointer,
   food, hold still. Scripted pointer and click, as before.

## Checks
- Part A: stills at viewing size and in greyscale on each sand.
- Part B: the clip frame by frame through each beat, saying what the crab does and whether its intent reads. The
  smoothness measure at 60 and 30 fps (the crab adds no cell jumps); frame time at 2560 x 1440.

## Rules
Only `Tools/beach-sketch/swash-test.html` (or a new file beside it if the crab is cleaner apart), the stills, the
clip and `reports/beach2.md`. No app code. Don't launch the app or touch the wallpaper, ~/Applications or the app's
defaults. No local paths, names or emails in files or commits.

## Output and done when
Part A: `report in: beach2, part A ready, beach-sketch @ <hash>`, then wait. Part B: commit and push on
`beach-sketch`; end with `report in: beach2, <status>, beach-sketch @ <hash>`.
