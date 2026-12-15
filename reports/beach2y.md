# beach2y · Optional seabed shadow

Done with concerns for director review. Board ada3f2e, sketch from 7fd837d.
[Shadow on](../Tools/beach-sketch/crab-body.html?manta=1&seed=7&dpr=1&ui=0&shadow=1) ·
[Default](../Tools/beach-sketch/crab-body.html?manta=1&seed=7&dpr=1&ui=0) ·
[10 s clip](../Tools/beach-sketch/clips/beach2y-shadow.mp4).

At normal brightness the shadow is barely visible. In 6.3 Video Understanding
at 1 s intervals from 3 through 8 s, the original and new passes look very
similar. Look just below and right of the lower fin as it opens at 4–5 s.
The crab walks left in the breaker and the luminous patches drift as before.

Only crab-body.html and swash-test.html changed in the sketch. The combined
view forwards shadow=1. The projected mask uses current coverage and relative
mesh height, assuming diffuse light from upper left and a level bed. Absolute
clearance is unknown. From low to high, the offset grows from 5.5 to 8 cm right
and 8.5 to 12 cm down. Gaussian sigma grows from 3.5 to 8.4 cm as opacity falls.
Only sea RGB is reduced before glow. Attenuation starts at 6.5 cm depth and
reaches zero shadow at 15 cm.

## Checks

- Compared decoded limited-range Y expanded to 0–255 against beach2x-together.mp4.
  Averaged central 9 × 13 pixels of cells with zero body coverage and projected
  weight above 0.35, then averaged frames equally. Mean Y fell from 5.65 to 3.23.
  Drop by half-second window at 3, 3.5, 4 and 4.5 s was 2.12, 2.56, 2.69 and
  2.71 levels. At 2–2.5 s it was 1.62. Independent encodes add rounding noise.
- Headless Chrome, 3.4 m, seed 7, DPR 1. Added freeze=1, set sense.wait,
  rendered frame zero then stepped and rendered each frame. Every 30 frames
  and at 599, SHA-256 matched 7fd837d for water state, eased light and depth,
  crab overlays and manta shade and coverage with shadow on and off. Default
  combined and crab alone with shadow=1 matched reference PNGs. Solo manta
  at 2.8 m, shore 0.3 with shadow=1 matched at seconds 0–9 and frame 599.
- Synchronized step and render median/p95 over 600 frames measured 3.2/3.7 ms
  original, 3.1/3.7 default and 3.2/3.8 enabled. Capture used one padding row.
  ffprobe and framemd5 verified 600 distinct consecutive frames at 60 fps,
  1800 × 1170, 10 s, 9,293,119 bytes.
  Chrome 1× playback from a fresh video element took 10.06 s with 0/600
  drops. An initial autoplay and seek run reported one drop in 605 frames.
- Local commit only. Archived dependencies and earlier clips left untracked
  for playback. Manager handles transplant and publication. No other findings.
