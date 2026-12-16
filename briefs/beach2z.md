# beach2z · Manta crossings

Content. Director on 16 Dec 2026, "ok go" to step 1 of the [visits plan](../docs/plans/2026-12-15-manta-visits.md).
Board commit adds this brief. Codex gpt-6.3-astra builder. Manager publishes beach2z from beach2x @ 7fd837d.

Open the combined beach2x clip with 6.3 Video Understanding. Implement step 1 and its checks only.
Keep the scripted preview intact. Add opt-in visits=1 on the combined crab page. Show one complete
seeded crossing per run, either direction, from clear water to the fading wake after tail clearance.
Vary glide lengths and route gently. Preserve the current stroke shape, size, light, 3.4 m framing
and crab. No shadow. Avoid dry overlap through the whole crossing including entry and exit.
Keep the state update separate from drawing and fin force sampling. Support both travel directions
in tail geometry, banking and wake. No current steering, recurring schedule or pointer response yet.

Files limited to Tools/beach-sketch/ and reports/beach2z.md. Preserve prior clips. Deliver two
normal-speed true-brightness 60 fps MP4s under 50 MB each, beach2z-right.mp4 and beach2z-left.mp4,
and exact reproducible URLs. Use Video Understanding on both passes. Verify the plan's step 1 checks,
including deterministic replay, other aspect ratio, depth under both wings, old modes, no stale force,
live timing and clip continuity. State limits and concerns. No app, defaults or wallpaper access.
No private strings or local paths in commits. Named review risk none. Commit locally only.
End with report in: beach2z, status, commit, files and clip paths. Stop for director review.

## Correction 1 (2026-12-16): short screens, the manta may leave the frame
The director: "yeah it doesnt need to be that the manta is fully on screen , it with the crab going of screen will
give the feeling that this is just a view at a part of a bigger world" (2026-12-16), to the manager's proposal.
Cause: the 3.4 m frame keeps its width and 0.69 m of beach, so at 1800 × 1012 only 1.22 m of sea shows against the
1.33 m the route asks for (0.49 m below the top edge, 0.84 m off the still waterline); the visit skips.
- The route may use the simulated sea above the screen's top edge: drop the "whole manta on screen" margin and
  measure the deep limit from the sim's own water. Keep the depth clearance, dry-overlap check and wing survey.
- The manta may be partly past the top edge; on short screens keep it as low as depth allows, so most of it shows.
- No visit only where almost none of it would show (say at what screen height that starts).
- Frame, crab, light, stroke, speed and the 1800 × 1169 crossings unchanged (same seeds, hashes match cffc98e).
Show: a crossing at 1800 × 1012 (`clips/beach2z-169.mp4`, 60 fps, true brightness), each way if both differ;
checks as in step 1 at 1012, 1125 and 1169. Branch `beach2z`, from cffc98e. Then report in and stop.

## Step 2 (2026-12-16): propelled, then the water changes the visit
The director: "ok go" to step 2 of the visits plan, and "also its motion is like linear and dont feel propelled"
(2026-12-16).
Manager's read of the code at 8b99b16: forward speed is a constant base (31 units/s) plus a symmetric bump per stroke
(tanh, 0.79 s): it rises and falls the same way and never coasts down, so the manta drifts at a steady speed with a
soft swell; nothing reads as a push.

Part A, propelled (first, its own clip):
- Speed comes from the strokes: the downstroke drives a quick surge (most of it within about 0.4 s of the wings
  sweeping down and back), then the glide coasts down under drag (decaying, not symmetric), slowest just before the
  next stroke. Same average speed and stroke cadence as now; the surge clearly visible (a guide: peak about 1.6 to 2
  times the slowest glide speed). Measure the speed against wing phase and say where the peak falls.
- The push shows in the water too: each power stroke sheds its wake backward.
- The path isn't ruler-straight or constant-curvature: small heading changes come with strokes, and a glide holds
  its line. Shape, size, light, bend and framing unchanged.
Part B, step 2 of `docs/plans/2026-12-15-manta-visits.md` (on top of A): sample ambient flow ahead without a full
readback or the crab's sensing slots; filter short flicker and its own wake; sustained flow gently changes ground
speed and heading; propulsion stays relative to the water; it can't speed up from its own wake.
Show: A as one crossing at 1800 × 1169 beside 8b99b16 (`clips/beach2z-propel.mp4`, plus a speed-over-time plot);
B as matched clips of the same seed in still water, a current against, a current with, and through a breaker.
Checks as in step 1 (no dry glyph, depth, replay, old modes, 60 fps live); the crab untouched. Branch `beach2z`
from 8b99b16. Then report in and stop.

### Step 2, correction 1 (2026-12-16): a smooth push
The director, on `beach2z-propel.mp4` (474b5f6): "the speed increase not smooth/natural enough".
Manager's read of `beach2z-speed.png`: speed jumps from its minimum to the peak in 0.40 s with a sharp corner at the
start, then falls almost linearly; a sawtooth.
- The surge builds with the whole downstroke: it starts as the wings begin to sweep down, grows and peaks near the
  end of the downstroke (about 1 to 1.5 s, by the fin velocity in the plot), with no corner anywhere (speed and its
  rate of change continuous).
- A little thrust on the upstroke too, so the coast doesn't run to a hard minimum.
- The coast slows faster just after the peak and eases toward the next stroke.
- A gentler swing: peak about 1.3 to 1.5 times the slowest speed. Same mean speed and cadence.
- Part B (drift) unchanged.
Show: `clips/beach2z-propel.mp4` replaced, 474b5f6 beside the new version, and `beach2z-speed.png` with both lines.
Checks: step 1's for 1169 (both seeds), replay, old modes, 60 fps live. Branch `beach2z` from 474b5f6. Report in and stop.

## Restart · bank into the turn

Director, 16 Dec 2026, after the real and ASCII comparison: "yeah its turning is wierd, linear and not eased",
then "ok go" to a turn-only revision. Base e5411cd. Manager publishes on beach2z-turn.
The old correction starts at maximum yaw rate. In 0.2 s it covers about 61% of the initial heading error
in an ordinary turn, and bank follows yaw. Preserve the smoother forward stroke, cadence, appearance,
wake tuning, current response, camera, 16:9 support and crab. No shadow or other behaviour changes.

Open the comparison and e5411cd with 6.3 Video Understanding. Give a turn a visible lead from one wing
and a gentle bank. Let the body turn progressively under that bank, build angular speed, then ease out
and level smoothly. Keep the head steady, the tail following the actual arc. Avoid snapping to a bearing,
a repeated stop-start pivot, exaggerated wing bend or random wobble. Preserve shallow-water avoidance.
Judge the animation in context. Correct a visible hitch before delivery.

Files only Tools/beach-sketch/ and reports/beach2z.md (append). Preserve earlier clips. Deliver a matched
true-brightness 60 fps comparison at normal speed, e5411cd left and revised right, same seed and water,
with a clear turn, plus a full new crossing in the other direction. Under 50 MB each. Give exact URLs
and time of clearest turn. Use Video Understanding on both. Verify bank leads, yaw accelerates and eases
in both directions, travel speed through water stays unchanged, tail continuity, wet clearance and clean
exits at 1169 and 1012, replay, solo modes, live timing and encoded continuity. Report any limits.
No app or defaults access, local paths or private data in commits. Commit locally only. Stop for review.
