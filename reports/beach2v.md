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

## Correction 1 · 45dfa72 · done with concerns

Video Understanding showed ab02b86's fixed bearing and even shading through the folds.
In S1 the tips hang back after the shoulders open. I projected curved, twisting strips into
the glyph cells, shaded by tilt and depth. Each stroke drives a push along a banked arc.
The tail follows the path. Same URL, sea and camera, no added light, wake or behavior.

I checked both renders with Video Understanding. The first folded about 0.25 s late.
After advancing the stroke and sharpening the reflected band, the shoulder light moves
outward as the disc accelerates at 3.75–4.75 s. The upper wing reads more clearly.
The lower tip still fades into dark water. Forward speed varies from 0.19 to 0.35 m/s.
Across 600 overlays the centroid moved at most 0.31 columns and 0.063 rows per frame.
Using the same span measure, minima at 3.67 and 7.63 s were 76.7% and 75.6% of maximum.
Span correlation fell to 0.805 as the animal turned and the wings opened earlier.

Same Chrome capture and disabled hashes as above against fae1c49. ffprobe and framemd5
confirmed 600 distinct frames, 60 fps, 10 s, 7,676,264 bytes. Headless 1× playback took
10.009 s with two reported drops. Sampled video leaves full-speed feel for the director.
Local only, on the pinned board with no upstream. Manager handles transplant and publication.

## Wing motion restart · board d2af6b7 · done with concerns

With 6.3 Video Understanding I compared S1 and ddd1fce over 1.5–4.5 s and the second
reversal. S1's tips hang back as the shoulders turn. The previous outline shortened
almost as one piece. I delayed the outer bend and let the middle of each wing bow
forward first. In the replacement video both tips curl back, catch up and then
trail into the glide. At native scale the upper edge shows this most clearly.
The lower tip remains faint and the grid rounds off the tightest folds.

On the 138 × 62 overlay I removed travel and yaw from the coverage centroids of
occupied rows and averaged the two wings. Peak forward sweep at 0.18 m from the
midline, 0.264 m and the outermost rows occurred at 2.83, 3.12 and 3.85 s, then
6.78, 7.10 and 7.72 s. These are contour estimates. The span minima were 3.63
and 7.75 s, 77.8% and 77.4% of maximum by the earlier measure.

Same URL and capture settings. Position, yaw, bank, central mesh and tail samples
matched ddd1fce at all 600 steps. Disabled canvas hashes matched at 0, 0.5 and 1 s.
ffprobe and framemd5 verified 600 distinct consecutive frames at 60 fps, 10.000 s,
7,659,084 bytes. Headless Chrome 159 played at 1× in 10.011 s with two reported
drops. Video Understanding samples motion. Full-speed feel awaits the director.
Local commit only on the assigned checkout. Manager handles transplant and publication.

## Reduced bow · board 9063c5a · done with concerns

Compared S1, f7cd7ce and the replacement with 6.3 Video Understanding through
1.5–4.5 s and the second reversal. The middle projects less far ahead around
3 and 7 s. The tips still trail and catch up. The lower edge remains faint.
Only the sine-squared sweep coefficient changed, from 9 to 3.9. At half wing
the nominal excursion is now 6.45 cm, halfway between 1.38 and 11.59 cm.

On the 138 × 62 overlay, interpolating row coverage centroids after removing
yaw and travel and averaging both sides, excursion at 0.264 m fell from
7.85 to 3.94 cm and 8.26 to 4.25 cm (1.5–5.5 and 5.5–9.5 s). Forward peaks
at 0.18 m, 0.264 m and the last rows above 0.12 cells were 2.47, 3.05,
3.80 s and 6.48, 7.17, 7.72 s. Those outer rows include neighboring strips
and peaked 4 and 2 frames earlier than f7cd7ce by this measure. The projected
tip vertices themselves matched exactly at all 600 steps, as did position,
yaw, bank, central mesh and tail samples.

Same URL, brightness and capture procedure. Disabled canvas SHA-256 matched
f7cd7ce at 0, 0.5 and 1 s. ffprobe and framemd5 confirmed 600 consecutive
distinct frames, 60 fps, 10.000 s, 1800 × 1170, 6,956,781 bytes. Headless
Chrome 159 took 10.008 s at 1× with one reported drop. Video Understanding
samples motion. Full-speed feel awaits the director. Local commit only.
