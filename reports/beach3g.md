# beach3g · Crab retreats

Board 7e341be · sketch 6dbd9b5 · mind c606a9657d3f3d1d63cd72b2c52043afe35bff09.
Only crab-mind.js, the two clips below and this report. Local commits only.
Unchanged sketch dependencies and beach3f report remain untracked.

Clamp the inland destination before choosing the diagonal. Reject seaward
targets and diagonals inside the existing 2 cm arrival radius. At expiry
use the shore's current contact and front risk test. Rest clears movement.
After responding, skip another freeze until danger clears. Step back, brace
and hard push checks remain available. No exploration or physics changes.

## Matched natural runs

Headless Chrome 159.0.8154.60, combined repeat visits, default warmup,
1800×1169 DPR 1, freeze=1, sense.wait=true, 2700 stepFrame/render pairs
at 60 simulation Hz each, no input or forced visitor. All times stepped.
Before → after. Flee target and observed travel are sums of absolute x/y
components in cm from flight entry to state change or 45 s, including drift.
Wet counts frames above 0.8 mm. Other wave freezes ended in rest.

| Seed/tideStart | Freezes | Flights | Target | Observed | Wet | Tumbles |
|---|---|---|---|---|---|---|
| 7/600 | 3→5 | 3→1 | 79.4/1.8→2.1/1.3 | 84.7/23.1→0.4/0.3 | 924→1128 | 1→0 |
| 7/0 | 5→6 | 5→2 | 137/4.6→4.3/2.7 | 125.9/7.6→0.7/1.1 | 836→712 | 0→0 |
| 13/600 | 6→6 | 6→0 | 132.9/3.4→0/0 | 124.4/6.1→0/0 | 1464→1248 | 0→0 |
| 13/0 | 4→4 | 4→2 | 60.7/4.8→2.3/3.6 | 51.1/5.4→0.2/0.3 | 632→628 | 0→0 |

At 10.45 s seed 7 high originally aimed 28.39 cm right and 4.04 mm
seaward, moving 26.4 cm right and 2.84 mm seaward. Now it holds at
10.52 s with 9 mm inland room. Exposure here rose 3.4 s. In the other
runs it fell or changed by under 0.1 s.

## Playback and checks

Original brightness, old left/new right. Chrome clock checked each frame,
ffprobe verified continuous 60 Hz timestamps. GPT-6.3 Video Understanding
showed the two long rightward runs at 1–3 and 8–10 s in
[seed 7 high](../Tools/beach-sketch/clips/beach3g-retreat.mp4)
(2.5–13 s scene time, 630 frames, 5.34 MB). New takes a small diagonal
then holds on the next wave. No clearly faded front in those four runs.
[Separate fixture](../Tools/beach-sketch/clips/beach3g-fixture.mp4)
(240 frames, 2.20 MB) sets dry sensing with a 0.1 s approach signal at
1–1.1 s, starting 45 cm from bottom. Both freeze, then at 1.23 s old
flees and new rests. Video confirms the separation by 2 s.

At both 1169 and 1012 heights driveChecks passed, including prey pursuit
and gait. Pointer sweep plus flea drop produced flight and digging.
Mind fixtures passed for fading, dry approaching, contact, hard push,
both side limits, at and beyond inland limit, home and bracing.

## Unattended

Seed 7, 36,000 consecutive stepped renders, high to low (+4 to −12 mm).
Mean/median/p95/max step plus render submission 5.16/0.1/31.3/107.8 ms
under concurrent checks, not live pacing. Natural visits at 129.6–147.9
and 279.12–298.83 s. One step back, six wave freezes (one flight, five
holds), two tumbles, 3436 wet frames. Range x 2.414–2.920, y 1.970–2.380 m.
Longest moving, unfrozen interval within 1 mm was 43 frames.

**Done with concerns.** Repeat run matched counts and visits. The center
passed below the bottom at 62.17 s and remained there for 32,269 frames,
ending 9 cm beyond the edge in rest. Last displacement over 1 mm at
62.87 s. The base also stayed below after 19.93 s through a 120 s check.
Neither visit tested an on-screen crab. Return and exploration left alone.
