# Brief beach2u: a school of small fish, seen only by their glow

Size: Content (the director, 2026-12-15, on the manta: "not good,,,,, the movement, the flow behing too bright and not
the right shape the , swimming all bad", then "one bigger step back", then "fish" to the manager's proposal)
Board commit: the commit that adds this brief (main)
Branch: `beach2u`, new, from the approved tip fae1c49 (`origin/beach2s-stop2`), in your own checkout. The manta
(`beach2t`) is dropped; don't build on it. Commit and push only `beach2u`. No history rewrite.

## Why
At night in glowing bays, the sight is schools of small fish darting through the water, each leaving a short streak
of light as it disturbs the plankton. You never see the fish, only their light. The Ocean habitat already has proven
flocking fish (`Sources/OceanKit/Domain/World.swift`: Reynolds separation, alignment, cohesion in Couzin-style zones,
a blind spot, alarm spreading through the school, the fountain split round a threat). Reuse that model here; read
the app code, don't edit it.

## Stage 1: look first, then stop
One 10 s clip at the 2.8 m camera, true brightness: a school of small fish (each about 5 to 8 cm; a school of a few
dozen) swimming across the water near the top of the screen, shown only as the glow streaks their bodies stir in the
sim's plankton. No other behaviour beyond the flock itself. The streaks short and soft, fading within about a second,
never brighter than the breaking waves; the school's shape and turns should read as a school. Look up real footage
descriptions of fish in bioluminescent water first and say in the report what you matched.
Commit, push, `report in: beach2u, stage 1, beach2u @ <hash>`, and wait for the director.

## Later (only after the director has seen stage 1)
Where they go (deeper water, into the shallows on a calm moment), scattering from a fast pointer or a run-up and
regrouping, the crab's place with them. Not now.

## Checks
- With no fish, nothing approved changes: the water's state hash and the crab's seeded runs match fae1c49.
- Frame time with the school present against fae1c49; no allocation per frame from the school.
- If you can't watch the clip at full speed, say so; the director will.

## Rules
Only `Tools/beach-sketch/` files, clips and `reports/beach2u.md`. No app code changes. Don't launch the app or touch
the wallpaper, ~/Applications or the app's defaults. No local paths, names or emails. Clips under 50 MB. Pick a free
port.

## Output
Stage 1: `report in: beach2u, stage 1, beach2u @ <hash>`.

## Correction 1 (2026-12-15): each fish reads as a fish
The director, on the stage 1 clip (beach2u @ 8b33065): "nah", then "too faint and doesnt read as fiseverything", then
"1" to the manager's option: redo the look once, each fish lit as its own body with a tail beat and a short bright
wake, fewer and nearer, as bright as a crest.
Manager's look at 8b33065 (frames every 2.5 s): faint bands of parallel dotted dashes, like rain hatching; no single
fish, no head, no tail beat.

Stage 1 again, look only, on the same branch `beach2u` from 8b33065:
- Fewer, bigger fish: about 8 to 12, each 10 to 20 cm (mullet-sized), so one fish spans several cells at the 2.8 m
  camera. Slightly different headings and speeds; never evenly spaced rows.
- Each fish shows as itself: the plankton around its body lights up, so its spindle outline reads, head end
  brightest, and the tail's side-to-side beat shows (faster on a dart, slower when it glides).
- Behind it a short wake that tapers like a comet and fades within about a second.
- Brightness: the brightest part of a fish as bright as a breaking crest (this replaces "never brighter than the
  breaking waves"); the outline clearly visible at true brightness on the display.
- The school still turns together as a school (the Ocean model as before).
Show: one 10 s clip at the 2.8 m camera (`clips/beach2u-school.mp4`, replaced), a 3x crop of one fish over 2 s
(`clips/beach2u-fish-zoom.mp4`), and a still sheet beside 8b33065. Watch at full speed if you can; say if not.
Checks as above (no fish: water and crab runs identical to fae1c49; frame time; no allocation). Then report in and
wait for the director.
