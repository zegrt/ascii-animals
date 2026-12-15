# Brief beach2t: the ray in the shallows

Size: Content (the director: "we need water animals also right?", "ok plan the ray first", then "ok go" to the
manager's plan, 2026-12-15)
Board commit: the commit that adds this brief (main)
Branch: `beach2t`, new, from the approved tip fae1c49 (`origin/beach2s-stop2`), in your own checkout. Commit and push
only `beach2t`. No history rewrite.
Pages: `docs/plans/2026-12-11-black-beach.md` ("Visitors (rare)") and `docs/plans/2026-12-12-crab-life.md` (4e
emergent, 8 lean). Read both first.

## What
The sea is empty apart from the glow. Add the concept's ray: never its body, only its light.
- **Look:** as it glides, its wingtips stir the plankton, so a slow, rippling outline of glow moves through the
  shallows with a faint wake. About 40 to 60 cm across (two to three crab lengths). It stirs the same water the crab's
  feet stir (the sim's own glow), nothing drawn on top.
- **Life, from drives like the crab (4e), not a script:** it cruises along the shore in the deeper water near the top
  of the screen; drifts into the shallows to feed and turns back before the water gets too thin (never strands); a
  run-up can push it a little and it rides the backwash out. Gentle pointer through it: little or nothing. A fast
  swipe through or near it: it bolts out to sea with a burst of glow.
- **How often:** it arrives every few minutes (start around 2 to 6), from a side edge or from deeper water, stays
  about 20 to 40 s, leaves. Tunable in one place; the director tunes by eye.
- Plain state and numbers the Swift port can mirror. Its code in its own small file.

## Show
Straight to motion, no stills. Short clips, 10 to 20 s, 2.8 m, true brightness: a pass along the shore, a dip into
the shallows to feed, a run-up pushing it, a fast pointer making it bolt. One 30 s unscripted excerpt where a ray
turns up on its own. The live page with a way to call a ray now (a URL flag or key) so the director needn't wait.

## Measure
Frame time median and p95 with a ray present against fae1c49 (budget about +0.2 ms); allocation per frame (no
growth); line count of the ray's code; how close it came to stranding (shallowest water under its body).

## Checks
- With no ray present, nothing approved changes: the water's state hash and the crab's seeded state sequences match
  fae1c49.
- No black; its glow fades with the water's own.
- If you can't watch the clips at full speed, say so; the director will.

## Rules
Only `Tools/beach-sketch/` files, clips and `reports/beach2t.md`. No app code. Don't launch the app or touch the
wallpaper, ~/Applications or the app's defaults. No local paths, names or emails. Clips under 50 MB. Port 8766 may be
in use; use another.

## Output and done when
Commit and push on `beach2t`; end with `report in: beach2t, <status>, beach2t @ <hash>`.

## Correction 1 (the director, 2026-12-15)
The director, in the beach2t thread: "we should be abot too see the manta a bit and like we can use the shark work as
reference for its bulding". The ray is a manta and its body shows a little, not only its glow; use the Ocean's sharks
(`Sources/OceanKit/Domain/World.swift` and the shark painter: a body drawn from a simulated spine in cells) as the
reference for how its body is built and drawn. Same task and scope; the glow-only build stays at b8789e3 with its clips.
