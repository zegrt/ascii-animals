# beach3a · Return visits and one startled beat

Board 3af8292 · sketch 7477bb4 · work 1106d8d · local only. Transplant the two HTML files and two new clips under Tools/beach-sketch plus this report. The rest of the archived sketch stays untracked here.

Open `crab-body.html?manta=1&visits=1&repeat=1&seed=7&screen=1800x1169&dpr=1&ui=0` in Chrome with same-origin frames. Omit repeat for the original crossing. Use `crabLife.callManta()` to skip a wait, false during a visit. Use `&startle=0` for pointer water alone. The fixed simulation viewport changes on reload.

## Checks

- Chrome 159, Metal M5 Pro. Freeze, set `crabLife.S.hook.sense.wait=true`, step at 60 Hz. Seed 34 ran continuously for 501.85 s before adding pointer behavior and again afterward. Idle intervals 160.98, 145.78, 138.18 s. All rightward, initial heights 55.8, 53.8, 66.8 cm. Crossings 18.47, 19.33, 19.10 s. Replay matched entry, exit, summed positions, force counts and depth minima. Idle steps ran live water with zero companion advances or fin forces. One fresh blit per arrival. No new programs, textures or framebuffers after crab sensing initialized.
- Seeds 7 and 13 at 1169 and 1012, three immediate calls each including opposite and same-side returns. Active calls refused. Checked every crossing frame against water cells, minimum 23.3 mm, no dry glyphs or body after exit. Default breakers on. Both skip at 651. Simulated blocked bed retried after 15 s. Paused clock held, resume advanced four steps after a long gap.
- Seed 7, call at zero. Move right to left from (2.57, 0.57) to (1.17, 0.57) metres from view origin, midpoint 9.10 s, duration 3.5 or 0.5 s. Threshold 1.2 m/s. Fast pass during turn produced one extra beat at 9.10–11.03 s, peak speed 0.501 m/s vs 0.342 with identical fast input and startle disabled. Peak bank 17.2° vs 7.6°. About 9 cm farther offshore by 11 s. Fast replay matched swimmer and crab traces. Slow, distant, sand, parked, leave/re-entry and 300 ms gap stayed calm. Repeated close reversals gave one response, then separation rearmed it after 2.6 s. Swept wing passes registered both ways at 1012. No dry coverage.
- Prior crab, manta, scripted pair and one-pass pair matched 7477bb4 at 11 canvas and water checkpoints each over 600 steps.
- Still-water control, seed 7. With identical incoming water, suppressing fin force for the current visit left the entire pose trace identical on both first and second visits. Suppressing it on the previous visit too changes the incoming water after a shortened 10 s wait and the next crossing takes 18.50 instead of 16.72 s. The companion deliberately inherits that live water.
- Headless Chrome startup through crab ready including warm-up, one sample each, 1.57 s single and 1.27 s repeat. Live idle and two consecutive visits 60 fps, median 16.7 ms, p95 16.8 / 17.1 / 17.4 ms. First four callbacks on re-entry 16.1–16.8 ms. Other GPUs untested.

## Playback

6.3 Video Understanding inspected beach2z-turn at 12–14 s and both new clips. In beach3a-visit the quiet lead starts at simulation 127.60 s, the first visitor crosses right above a breaker and leaves four seconds of water. In beach3a-swipe the amber rings cross around 9 s and the right swimmer banks and pulls ahead by 10–11 s. Both real speed and original brightness, 60 fps. Decoded 1,456 and 960 distinct consecutive frames, 19.36 and 25.77 MB.
Chrome dropped 2 and 1 frames during concurrent checks, then 0 and 1 in isolated playback. No missing encoded frames. Done with playback caveat, pending director review.

## Correction 1 · Directional avoidance

Board 8025c3a, source 28a3767. Transplant swash-test.html, this appended report and the two comparisons. Relative closure and projected body or wing overlap now drive the bank. The available corridor and existing depth survey constrain it. Yaw follows the bank, the stroke carries the extra effort and the tail follows the new path. Separation releases caution and replenishes sensitivity.

Use the repeat URL above with `&freeze=1`, call at zero and step at 60 Hz as above. Coordinates are metres from the view origin. Compare each with `&startle=0`.

- [Matched pass](../Tools/beach-sketch/clips/beach3a-pass.mp4) starts at 6.50 s. Same fast input as above. First effort at 8.88 s, below 5% after 11.05 s. At 11.05 s the new ray was 4.8 cm farther offshore and 3.7 cm ahead of water alone. Peak speed 0.366 vs 0.342 m/s. Largest frame changes in yaw and bank 0.47° and 0.71°.
- [Directions](../Tools/beach-sketch/clips/beach3a-angles.mp4) starts at 2.90 s. At x 0.93 sweep y 0.06 to 0.98 and back in separate runs, 2.8 m/s centred at 5.50 s. Hold endpoints within 1.10 s either side of centre, then leave. Near miss uses the first sweep at x 1.26. Response began at 5.37 s. At 7.53 s displacement towards shore was +8.9, −9.6 and +1.6 cm against each matching control. Peak effort 64%, 64%, 8%. Maximum per-frame yaw and bank changes across these runs 0.75° and 1.73°.
- Seeds 7 and 13, heights 1169 and 1012. Both directions responded and exited. Wing sweeps and constrained vertical passes stayed wet, minimum covered cell 22.46 mm. Height 651 skipped. Blocked bed retried after 15 s. Pause held and resume advanced four frames. Slow, receding, parked, distant, sand, re-entry and 300 ms gap gave zero effort. Close reversals over 220 frames faded to 5.1% effort, separation restored response.
- Against 28a3767, no-input seed 7 matched pose, push and crab positions through exit and canvas samples every 120 frames. Crab, standalone manta, scripted pair and single visit matched canvas and water hashes at 11 checkpoints each over 600 steps.
- 6.3 Video Understanding sampled the original swipe at 8.75–11.42 s and both comparisons at 2.2–5.2 s. The previous swimmer pulls farther ahead. The two direct approaches split vertically while the near miss stays between. Full speed, original brightness, three panels scaled to fit. Both 8 s, 60 fps, 480 distinct consecutive decoded frames, 15.74 and 15.65 MB. Chrome playback dropped one frame on the matched pass and zero on directions.
- Chrome 159 headless on M5 Pro Metal, one live run with a fast pass. Idle and active both 60 fps, median 16.7 ms and p95 16.8 ms. Other GPUs untested. Director review pending.
