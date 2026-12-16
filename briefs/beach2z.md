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
