# beach2w · Water around the manta

Done with concerns. Board d14167b. Work and report in this commit, based on the archived
b5b286d sketch. [Flow clip](../Tools/beach-sketch/clips/beach2w-flow.mp4) ·
[Pass clip](../Tools/beach-sketch/clips/beach2w-pass.mp4).

[Flow](../Tools/beach-sketch/swash-test.html?camera=2.8&shore=0.3&dpr=1&seed=7&manta=1&flow=1) ·
[Pass](../Tools/beach-sketch/swash-test.html?camera=2.8&shore=0.3&dpr=1&seed=7&manta=1) ·
[Unforced](../Tools/beach-sketch/swash-test.html?camera=2.8&shore=0.3&dpr=1&seed=7&manta=1&wake=control) ·
[Water alone with manta](../Tools/beach-sketch/swash-test.html?camera=2.8&shore=0.3&dpr=1&seed=7&manta=1&light=0).
Append `&debug=1&freeze=1` for capture. Take frame zero then call `__swash.stepFrame()`
and `__swash.render()` once per frame. Add `&wake=0` to the pass for b5b286d parity.

## Water first

6.3 Video Understanding showed the original folds around 4 and 8 s with no visible tip wake.
Following [Fig. 19](https://www.mdpi.com/2226-4310/3/3/20), both directions of heave drive
aft jets. Eight stations per fin use banked trailing-edge motion relative to local water.
The shallow solver transports horizontal momentum. It cannot resolve vertical rings or
predict thrust. The swimmer follows the original path without feedback.

Flow clones the warm state and steps identical waves with and without force. Amber arrows
every 24 px show centered velocity differences. Opacity rises over 7–50 mm/s and half-length
is 3 px plus 90 px per m/s, capped at 10 px. No extra flashes. Differences include wave
phase shifts. In the first trial breaker confinement sustained offshore eddies. I tapered
it offshore in both runs before adding light. In x 1.8–2.25, y 0.09–1.1 m the peak
face-speed difference fell from 0.205 m/s at 3.25 s to 0.150 at 5, 0.112 at 7 and 0.064
at frame 599 (first trial ended at 0.210). The squared-difference centroid moved from
(1.96, 0.37) to (2.08, 0.65) m. Every 15 frames and at 599, both grids stayed finite,
depth nonnegative and velocity components within 0.654 m/s. Video Understanding confirmed
separate rotating patches at 2 and 5–6 s, renewed motion at 8–9 s and drift through swell.

## Light and checks

[Mechanical stimulation](https://www.frontiersin.org/journals/marine-science/articles/10.3389/fmars.2023.1299602/full)
informed a tuned shear proxy using strain, compression and curl. Existing 0.45 s flashes
stay where born. Across the top 1.125 m of the view sampled every 0.1 s, active spark
texels averaged 10.1 versus 4.6 unforced. Ambient shear also triggers them. Video
Understanding showed faint points near the upper fin at 5–6 s and dark gaps. The breaker
around 3 s dominates. Sampling misses short events.

- Chrome Metal M5 Pro, 600 synchronized frames, median/p95 ms for baseline 2.5/2.8,
  pass 2.5/2.9 and flow 3.3/3.6. Combined body and ink checksums matched over all 600
  frames. Disabled PNG SHA-256 matched b5b286d every second from 0 through 9.
- ffprobe and framemd5 confirmed 600 distinct consecutive frames each at 60 fps, 10 s,
  1800 × 1170 with one pad row. Flow 28,534,808 bytes, pass 7,654,252. Chrome 1× playback
  took 10.012 and 10.011 s with one reported drop each.
- Local only. No upstream here, installed skill had untracked files. Prior sketch assets
  remain untracked in this checkout. Only the HTML, new clips and report go to the manager.
  No other findings or suggestions.
