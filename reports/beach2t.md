# Report beach2t · manta in the shallows

Status: done with concerns. Board b3b9941, correction 37c4fc5. Work de0c829.
The glow-only version and all five earlier cuts remain at b8789e3.
Files changed under Tools/beach-sketch are ray.js, crab-body.html, swash-test.html and five clips. Also this report.

Observed before editing on fae1c49 in Chrome, seed 7 began foraging at 0.48 s and stepped back
at 4.45 s. The fourth water sample was free. The manta now uses it for depth and current.
The shark reference was World.swift's joint limits and Shaders.swift's cell coverage and skin coordinates.
The manta has an eight-point spine, a stiff disc, flexible tail and two short head lobes.
The stroke that bends each wing also stirs the existing glow. Foam and flashes pass over the skin.

## Watch

Serve Tools/beach-sketch and open [the live page](../Tools/beach-sketch/crab-body.html?ray=1&ui=0).
Press R to call one while absent. VISITS in ray.js sets the quiet gap (120–360 s) and
crossing pace (20–40 s nominal, feeding slows it). The body and wing stirring use the water mask.
All clips use the 2.8 m camera at normal brightness, 60 fps, 1800 × 1169 plus one pad row.

| Clip | Seed and cut in seconds | What to watch |
|---|---|---|
| [Unattended](../Tools/beach-sketch/clips/ray2t-life.mp4) | 31, 121–151 | Natural arrival from the right, no call or input |
| [Cruise](../Tools/beach-sketch/clips/ray2t-pass.mp4) | 17, 2–12 | The tail trails the turn |
| [Feed](../Tools/beach-sketch/clips/ray2t-feed.mp4) | 12, 21–33 | Appetite falls from 1 to 0.64 as it feeds around 7–9 s |
| [Wash](../Tools/beach-sketch/clips/ray2t-wash.mp4) | 3, 5–15 | Current reaches +0.29 m/s at 5 s then reverses |
| [Bolt](../Tools/beach-sketch/clips/ray2t-bolt.mp4) | 7, 10–20 | At 5 s the cursor swipes 72 cm in 0.34 s |

The four shorter runs use ray=1. Reproduce each from a fresh test=1&freeze=1&ui=0 page
with the indicated seed and crabTest.run, setting secs to the end and encFrom to the start.
For bolt use crabTest.cursorPath at 15 s from 36 cm left to 36 cm right of the current
centre with dur 0.34 and hold 1.5. Only the pointer follows a script.

## Checks in headless Chrome 159 with WebGL2 over Metal

- Without a visitor the 300-step water SHA-256 with host and pointer off matched fae1c49,
  `7c60ee2ac0a822daf4d32f2b62b74ed5b45e4ac440f06a6017eea9c7fd1f4264`.
  Raw rendered RGBA hashes matched at steps 1, 121 and 301 with the crab enabled.
  Two-minute crabTest.PASSES() state arrays matched byte for byte on seeds 7 and 12 (32 and 35 entries).
- Live R on seed 17 worked. A swipe drove seaward speed to 0.94 m/s, effort to 5×, then zero offscreen.
  A slow crossing within 6.4 cm left fear at zero. In a separate seed 17 cut at 8 s, disabling
  stirring left peak local dye glow 1.72 → 0.40 → 0.09 → 0.06 at half-second intervals.
  At 1.5 s this matched the water-only control in the same window.
- Seed 7, 2560 × 1440, 270 steps then crabTest.timing(450), order base/new/new/base.
  Median/p95 in ms were 6.2/7.5, 6.0/7.6, 6.2/7.8, 6.6/8.1. All had 426 full paints.
  No consistent increase above 0.2 ms. Ray logic 91 lines, host +9, water +68/−6.
- Chrome allocation sampling at 128 B including collected objects, after 60k warm-up steps.
  Keeping the centre in view yielded zero sampled bytes in ray code for 120k and 240k steps.
  Forcing consecutive visits without gaps yielded 0.41 and 0.28 B/step in entry, exit and RNG.
  Fixed spine and uniforms. Sampling cannot prove zero growth across the whole page.
- Shallowest centre sample across the five runs was 26.5 mm on seed 31. This is the
  shared 15 Hz depth probe, not a lower bound under every wingtip. The span varies from
  44 to 54 cm. Seed 31 entered at 122.15 s and was offscreen by 147 s.

Rulings: body brightness falls with depth, leaving the wingtips as the strongest light.
Suggestions: none. Noticed: none.
Target check: sampled frames of all clips and found no black frames in 4,320 decoded frames.
I could not judge continuous full-speed playback. No app or wallpaper changes.
Pushed and clean: yes.
