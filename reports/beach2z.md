# beach2z · One crossing

Board 08ba869, step 1 only from 7fd837d. Local work on t3/beach2z-natural-crossings.
The 6.3 Video Understanding control showed a partially visible manta at zero and
the crab under the wave at 4 s. The scripted page remains available without `visits=1`.

[Right, seed 7](../Tools/beach-sketch/crab-body.html?manta=1&visits=1&seed=7&dpr=1&ui=0) ·
[right MP4](../Tools/beach-sketch/clips/beach2z-right.mp4) ·
[Left, seed 13](../Tools/beach-sketch/crab-body.html?manta=1&visits=1&seed=13&dpr=1&ui=0) ·
[left MP4](../Tools/beach-sketch/clips/beach2z-left.mp4).

Only crab-body.html and swash-test.html changed in the sketch, plus these two new clips.
The swimmer owns the seed stream, stroke times, paired poses and distance history.
Every 12 ticks a separate 32 × 32 synchronous depth survey checks the projected
disc and wing envelope against the fixed bed with a 3 mm allowance for runnels.
The route follows a broad seeded arc with a filtered turn away from shallow water.
No shadow or change to the crab, light, fin shape or 3.4 m camera.

## Checks and limits

- Same-origin Chrome, append `&freeze=1`, set `crabLife.S.hook.sense.wait=true`,
  capture frame zero then call `stepFrame()` and `render()` on that S once per frame.
  Unadjusted canvas, one pad row, 60 fps, five seconds after force ends.
- Compared seed 7 PNG and whole-water SHA-256 with 7fd837d for solo manta
  (2.8 m, shore 0.3), crab alone and scripted combined. All matched at seconds
  0–9 and frame 599. Live crab sensing remains asynchronous.
- Seed 7 replay matched at 25 PNG and water checkpoints through frame 1409.
  Right then left, visible frames 48–1075 and 61–1093. Force ended at 1083
  and 1100 with no subsequent calls or glyphs. Tail steps stayed below 5.77 mm,
  no missing columns, forward speed 0.190–0.346 m/s, peak bank 6.31°.
- No dry coverage through the surges. Minimum cell depth 29.5 and 27.6 mm.
  Both tips reversed repeatedly, minimum tip depths 102/38 and 33/106 mm.
  Raw water across a larger bounding box including offscreen travel stayed
  above 22 mm. Seed 12 at 1800 × 1100 crossed with 27.7 mm minimum cell depth.
  At 1800 × 1012 the margins leave too little room and the visit skips.
- 6.3 Video Understanding showed empty water above the crab at zero, folding
  wings and trailing light near 10–14 s, then tail alone around 16.8 s.
  The last patches are faint against the incoming wave at 18–20 s.
  ffprobe and framemd5 counted 1383 and 1400 distinct consecutive frames,
  1800 × 1170, 18,632,595 and 21,521,597 bytes.
- Headless Chrome 159 on M5 Pro ran live at 60 fps, median interval 16.7 ms,
  p95 17.5/17.4 ms. Preloaded 1× playback took 23.052/23.335 s with 0/1
  reported drops. Restarting during load reported two drops each.

Done with the playback caveat above. Local commit only, archived dependencies
untracked. Awaiting director review. No further behavior or publication.
