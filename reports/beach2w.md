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

## Light refinement · a02f61a, source c9c27f9

Done locally for director review. Same pass and control URLs above. The open-water
shear rate now rises by up to 12% between shear 2.0 and 2.9. No change below 2.0,
to individual brightness or 0.45 s life, or to the flow diagnostic.

On Chrome Metal, counting inactive-to-active spark texels every frame in the same
448 × 180 region (origin 176,14), births rose from 225 to 230 (+2.2%). The five
additions came at frames 94, 97, 323, 325 and 512. Mean active count rose from
10.065 to 10.29, peak stayed 24 and the same 31 frames stayed empty. At 7–8 s
both averaged 3.55. Both unforced runs had 102 births and averaged 4.575 active
(1.98 at 7–8 s). Full water grid and body/ink checksums matched the corresponding
original on every frame for both forced and unforced runs.

6.3 Video Understanding on both natural clips showed a faint extra point behind
the lower fin at 5.5 s, still dark between clusters, with no outline or continuous
trail. The breaker near 3 s still dominates. ffprobe and framemd5 verified 600
distinct consecutive frames at 60 fps, 1800 × 1170, 10 s, 7,633,485 bytes.
Chrome 1× took 10.010 s with one reported playback drop as before. Only the
HTML, replacement pass and report are committed. Manager handles publication.

## Drifting patches · fe8fed3, source bba0beb

Local build for director review. Use the same pass, flow and control URLs above.
Rotational shear now charges the existing advected glow toward 0.49 in open water.
The source favors alongshore motion and falls away near the inflow, shallow bed
and fast shoreward swell. The water transports the dye with its usual 0.35 s
decay time. The flash rate, brightness and lifetime are unchanged.

6.3 Video Understanding on the original pass and flow at 4.9–6.2 s showed
isolated points where the arrows turned behind each wing. In the replacement
at 500 and 700 px wide, two groups of cyan glyphs separate from the wings.
The lower one bends and drifts up and left as the manta swims right. Dark
water opens between them. The breaker near 3 s still dominates. The patches
pick out parts of the eddies, so the full rotation is clearer in the diagnostic.

- At 5, 5.5, 6, 6.5 and 7 s the lower patch had 31, 19, 14, 11 and 0 cells
  above 0.20 eased glow in columns 44–70, rows 19–37 (zero-based). Its centroid
  moved from (60.7, 28.9) to (57.1, 24.5) by 6.5 s. Both bba0beb and the
  unforced control had zero in that window at all five samples.
- In the decoded 600 × 390 pass, counting gray values above 25/255 in
  x 200–284, y 140–209 gave 189, 115, 70, 37 and 0 pixels versus 9, 6, 2,
  2 and 0 before. This includes sparks. No exposure adjustment.
- Full water, body, ink and offshore spark-age checksums matched bba0beb
  every frame for 600 frames in both forced and unforced runs. Spark region
  as above. Disabled PNG hashes matched b5b286d at seconds 0–9. The flow
  clip is byte-identical and its shader path omits the new source.
- The source responds to natural shear too. At 2–3 s the unforced top 38
  rows averaged 15.1 cells above 0.20 versus 9.2 before, mostly near the
  inflow. Both averaged zero at 5–7 s. No breaker or solver code changed.
- Chrome Metal M5 Pro, 600 synchronized frames, median/p95 2.8/3.2 ms
  before and 2.8/3.3 ms after. ffprobe and framemd5 verified 600 distinct
  consecutive frames, 60 fps, 10 s, 1800 × 1170, 7,747,483 bytes. Chrome
  1× playback took 10.011 s with one reported drop.
- No upstream on this worktree. Used the assigned archive and installed
  skill with existing untracked files. Only the HTML, pass and appended
  report are committed. Manager handles transplant and publication.
