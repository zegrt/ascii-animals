# beach2x · Manta and crab together

Done locally for director review. Board 56818b4, sketch archived from 4a5d63a.
[Live preview](../Tools/beach-sketch/crab-body.html?manta=1&seed=7&dpr=1&ui=0) ·
[10 s clip](../Tools/beach-sketch/clips/beach2x-together.mp4).
Verified the URL in Chrome with same-origin access to the iframe. For capture append
`&freeze=1`, set `crabLife.S.hook.sense.wait=true`, take frame zero and call
`crabLife.S.stepFrame()` then `crabLife.S.render()` once per subsequent frame.

## Framing and layers

At 2.8 m the surge carried the crab past the bottom in the original pass view.
Moving the view shoreward weakened the drifting patches. Combined only, the frame
is 3.4 m wide with 0.69 m below still water and 0.082 m above the frame to the
inflow. Same aspect, 21 cm shell and 90 cm span. The crab starts 32 cm above
the bottom. Walking targets leave 29 cm for feet, home stays 25 cm offscreen
at (2.45, 2.54) m. The pass runs up to 17 s to clear the extra width.

One clock and water grid. The manta has its own two textures under the water
light. The host keeps its draw hook, three overlay textures, marks, flea and
leg inputs. No changes to either animal's motion routines or light tuning.

## Checks

- 6.3 Video Understanding showed the original release at 5–6 s. In the combined
  clip the manta enters from the left, the crab walks left in the breaker at
  4–5 s and both remain visible through the fold and release. No stray glyphs
  or clipped feet seen. The lower patch moved from (49.5, 23.5) to (46.3, 20)
  cells at 5–6.5 s, counting glow above 0.20 in columns 36–58, rows 15–31.
- Through 18 s the crab box ended at row 60 or earlier of 62. Manta coverage
  above 1% stayed in water at least 33 mm deep during capture and 5 mm on exit.
  Manta coverage cleared by 16 s. Every tenth frame the grid stayed finite,
  depth nonnegative, velocity components below 1 m/s. At 4.5 s mean speed at
  eight feet was 0.057 m/s versus 0.137 with leg posts disabled. Six prints by 10 s.
- Chrome Metal M5 Pro, synchronized step and draw median/p95 3.2/4.2 ms over
  600 frames. Seed 7 solo PNG and full
  water SHA-256 matched 4a5d63a at seconds 0–9 and frame 599 for crab default
  and manta camera 2.8, shore 0.3, both at DPR 1.
- Unadjusted canvas, one pad row. ffprobe and framemd5 verified 600 distinct
  consecutive frames at 60 fps, 1800 × 1170, 9,316,687 bytes. Chrome 1× took
  10.006 s with zero reported drops. Live headless Chrome reported about 30 fps.
  Asynchronous sensing may vary in live playback.
- Local only. Prior sketch files remain untracked here. Manager handles transplant
  and publication. No other findings or suggestions.

## Correction 1 · slightly dimmer manta

Done locally against 2b00717, board d432771. Same URL, seed 7 and capture above.
Only the combined shader scales the shaded skin RGB by 0.90 before blending.
Coverage, hue and surface light stay fixed. Solo shader source is unchanged.

- Ran both versions in lockstep for all 600 frames. Before encoding, no RGB
  pixel changed outside cells with positive skin coverage. Across 7,475,900
  changed glyph pixels with base green ≥ 40, summed Rec. 709 luma fell 9.81%.
- Compared both clips at normal brightness with 6.3 Video Understanding from
  3–8 s. The lower tip remains faint but traceable through the fold. The crab
  still crosses left at 4–5 s and the patches drift behind the manta at 5–6 s.
- ffprobe and framemd5 confirmed 600 distinct consecutive frames at 60 fps,
  1800 × 1170, 10 s, 9,208,796 bytes. Chrome 1× took 10.004 s with zero
  reported drops. Archived dependencies remain untracked for local playback.
