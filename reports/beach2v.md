# Report beach2v · One traveling manta

Status: done with concerns. Board ac3a772. Work c78ef76 on the builder checkout.
The manager handles transplant to beach2v from fae1c49 and publication.

[Play the pass](../Tools/beach-sketch/clips/beach2v-pass.mp4) or open
[the sketch](../Tools/beach-sketch/swash-test.html?camera=2.8&shore=0.3&dpr=1&seed=7&manta=1).
These two files and this report are the only changes relative to the delivery base.
Remove `manta=1` for ordinary water.

## Reference and result

Before editing I inspected the first 10 s of [Video S1](https://www.mdpi.com/2504-446X/6/5/111)
with Video Understanding, measured cross sections of the dark shape and checked the head and tail against
[Manta Above](https://commons.wikimedia.org/wiki/File:Manta_Above.JPG).
The disc travels while the tips open, sweep back and hold at about 1.5–2.25 s.
The span opens again near 2.5 s, then contracts near 3.70 and 7.67 s.

I used Video Understanding on the encoded pass over the same interval. The paired lobes lead,
the tips trail during the glide and come forward during the fold. The second sweep is weaker.
Across 600 rendered overlays, I estimated span from occupied rows with fractional end coverage
(row sum above 0.12 cells, end weight capped at two cells). The narrow poses occurred at
3.80 and 7.72 s, 75.2% and 74.3% of the widest 29.49 rows. Span correlation with the
interpolated S1 dark-span track was 0.966. The first minimum is about 0.1 s late.
The coarse grid softens the tips and fine tail.

## Checks and limits

- Chrome 159, Metal, 1800 × 1169. Add `&debug=1&freeze=1` to the sketch URL, capture the initial canvas,
  then call `__swash.stepFrame()` and `__swash.render()` for each subsequent frame. Normal brightness.
  With the manta disabled, canvas PNG SHA-256 matched fae1c49 at 0, 0.5 and 1 s.
- ffprobe measured 600 frames, 60 fps, 10.000 s, 1800 × 1170 including one pad row, 7,331,023 bytes.
  Headless Chrome played at 1× in 10.007 s and reported two dropped frames including startup.
  Video Understanding samples time. Full-speed visual judgment remains with the director.
- Rulings: 0.90 m nominal span and 0.30 m shore framing keep both tips offshore with the existing 2.8 m camera.
  This shows less sand. The skin sits under the usual surface light and adds no wake or glow.
- Suggestions and noticed items: none. Local commits only. The checkout had no upstream and the installed
  skill had untracked files, so I used the pinned board and available skill.
