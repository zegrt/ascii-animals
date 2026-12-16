# beach3b · Tide

Done, pending director review. Board 4655d47, work 338ffa0. Transplant this report, crab-body.html, swash-test.html and the two linked clips under Tools/beach-sketch onto beach3a @ eb86775. Local only. Unchanged archive files remain untracked. Before editing I opened the repeat visit in Chrome, stepped the first 10 s with an immediate call and inspected beach3a-visit with 6.3 Video Understanding. The ray crossed right above the breakers.

Open in Chrome with same-origin frames. Use `crab-body.html?manta=1&visits=1&repeat=1&seed=7&screen=1800x1169&dpr=1&ui=0&tide=1`. Omit tide for the prior behavior. The 16 s warm-up holds the starting phase. The camera and beach stay put. Both solves reference the same changing offshore level, a cosine from −12 to +12 mm and back in 1200 simulation seconds. Entry uses the available lane and live depth survey. The crab senses the water as before. Water coverage masks tracks beyond its local erasure window, where they can reappear until they fade.

## Playback

- [Full cycle](../Tools/beach-sketch/clips/beach3b-cycle.mp4) adds `&water=still&tideRate=30`. Only the offshore tide clock runs at 30×. Breakers are off to isolate the shoreline. The water takes a few seconds to follow the boundary. Called the manta at 10 s. The beach narrows through 21–25 s, then opens again. 40.017 s including both endpoints, 7.30 MB.
- [Normal speed](../Tools/beach-sketch/clips/beach3b-normal.mp4) adds `&tideStart=600` for high water with default waves. Immediate call. Water reaches the crab around 5 s, the ray passes centre around 9 s and clears the right edge around 16 s. 22 s, 19.66 MB.

6.3 Video Understanding sampled both throughout. Original brightness, 1800×1169 padded one row, 60 fps. FFmpeg decoded 2401 and 1320 frames with consecutive timestamps and zero adjacent duplicates. Capture used `&freeze=1`, `crabLife.S.hook.sense.wait=true`, `crabLife.callManta()` at the times above, one stepFrame and render per 1/60 s.

## Checks

- Seed 7, still water, warm=0, animals disabled, 72,000 steps. Wet area deeper than 2 mm divided by 5 m width gave 1.4260, 1.7310, 1.4290 m at 0, 600, 1200 s. Travel 30.5 cm on uneven sand against 30 cm nominal. Return difference under half a grid cell. Mean surface over first 75 cm at 1 s was −12.000 mm and at cycle end −12.003 mm. No startup pulse or jump in samples. Separate high start at 5×, mean depth at y=1.672 m fell from 6.30 mm to zero by 90 s. Wetness there fell from 0.96 to 0.66 at 90 s and 0.31 at 150 s.
- Default breakers, seeds 7 right and 13 left, both starts and both heights. All eight immediate calls entered and exited in 17.10–20.03 s. Checked each rendered manta cell every frame. Minimum depth low/high was 23.46/29.96 mm at 1169 and 23.05/24.86 mm at 1012. No dry cells. Seed 7 at 1169 sensed peak 2.97/15.70 mm at the crab, stepped back and fled. Recorded 2/10 mark removals after wetting.
- Tide off matched the reference repeat visit's canvas and water hashes every 120 steps through 600. Chrome 159 headless, M5 Pro Metal, live 3 s idle and 7 s active per size. Both about 60 fps, median 16.7 ms, p95 idle/active 18.1/18.1 ms at 1169 high and 17.4/18.0 ms at 1012 low. Other GPUs untested.
