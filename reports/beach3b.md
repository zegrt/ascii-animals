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

## Correction 1 · lower high water and show incoming swell

Board 3be9619, source 25a6f08, work 61f8e4c. Transplant swash-test.html, the two new clips and this report. Same URLs and capture procedure as above. Low stays at −12 mm, high is +4 mm. The 1200 s period, camera, animals, foam and glow are unchanged.

- [Matched high water](../Tools/beach-sketch/clips/beach3b-high-c1.mp4) shows 25a6f08 left and correction 1 right at normal speed, seed 7, 10 s, 21.57 MB. Video Understanding on the original showed dark water until a patch lit up on the right around 2 s. In the comparison the approaching face is visible on the right half from 1 s, curves toward shore through 2 s and joins the breaking patches at 2.5–3 s.
- [Revised cycle](../Tools/beach-sketch/clips/beach3b-cycle-c1.mp4) runs only the tide at 30× with breakers off, 40.017 s, 6.37 MB. Video Understanding showed sand narrowing around 20–25 s and widening by 40 s. Both clips retain original brightness at 60 fps. FFmpeg decoded 600 and 2401 consecutive frames with no adjacent repeats.

At x=3.5 m in Chrome, the old high crest moved from y=0.325 to 0.925 m between 1.25 and 2 s. The broad surface barely registered on the curvature light. At 1.5 s the old high, mean and low crests stood 21.7, 20.8 and 19.9 mm above their levels, with no local foam and light ≤0.003 against the 0.14 glyph threshold. In the crest neighborhood the drop over 3.75 cm reached 22/20 mm at mean/low by 2.25 s, 27 mm at high by 2.5 s. Foam and light rose together, later at high water. Tide mode now reflects the surface drop over 12.5 cm where elevated water flows shoreward. Cell variation breaks up the reflection, capped below tile brightness. Revised high at 1.25 s gave 0.272 light near the crest before local foam.

Seed 7, first run-up (3–7.5 s), peak visible area deeper than 2 mm divided by view width plus view origin gave 2.059 m low, 2.209 m revised high, 2.256 m old high. The measurement excludes run-up outside the frame. Peak crab reading fell from 15.70 to 12.93 mm at high, 2.97 mm at low. It stepped back and fled, with two wetted marks removed at each extreme. Distant track limitation unchanged.

Still water over 72,000 steps with the original protocol gave 1.4260/1.6324/1.4285 m, 20.64 cm travel and 2.5 mm return difference. Offshore mean −12.000 mm at 1 s and −11.999 mm at 1200 s, smooth through both turns. At y=1.609 m in the separate 5× retreat, mean depth fell from 3.63 mm to zero by 90 s. Wetness fell from 0.85 to 0.64 at 90 s and 0.32 at 150 s.

All eight crossings above repeated cleanly, 17.10–20.03 s. Minimum rendered depths low/high 23.45/25.73 mm at 1169 and 23.04/22.32 mm at 1012. Tide-off water and canvas hashes matched 25a6f08 at all six checkpoints through step 600.

Chrome 159 headless on M5 Pro Metal, same live protocol, about 60 fps both sizes. Median 16.7 ms, idle/active p95 17.3/17.4 ms at 1169 high and 16.8/17.3 ms at 1012 low. Other GPUs untested. Done locally, no push, original archive files left untracked. Awaiting director review.

## Correction 2 · quieter incoming swell

Board 404a74d, source acd0981, work 4a54f1e. Transplant swash-test.html, this report and [matched high water](../Tools/beach-sketch/clips/beach3b-high-c2.mp4). Old left, revised right. Same high-water URL, immediate call and normal-speed capture as correction 1. Original brightness, 3600×1170, 10 s, 60 fps, 25.39 MB. FFmpeg decoded 600 consecutive frames with zero adjacent repeats.

Before editing I replayed acd0981 in Chrome and used 6.3 Video Understanding on high-c1. The right panel showed a broad dotted arc at 1–2 s. Only the tide face multiplier changed, from 0.38–0.74 to 0.37–0.63. Video Understanding on high-c2 showed a fainter arc still advancing at 1.5–2 s and meeting the bright break at 2.5–3 s.

In 612 cells at x=3.3–3.7 m from the top to y=1.35 m, frames 60–109 before foam, peak shader light fell from 0.370 to 0.315. Mean glyph brightness weight (lace alpha × shader intensity before glyph masking) fell 40% from 0.0633 to 0.0378. Coverage above 5% lace alpha fell from 25.0% to 21.9%. Five visible cells first registered at frame 18 vs 19 and held without gaps until foam exceeded 0.001 at frame 110 in both. Lead time was 1.53 vs 1.52 s.

Water state hashes every 30 frames matched, as did raw cell water, foam, glow and sparkle hashes over all 600 frames. The existing shared light limiter eases channels together, so displayed foam can differ slightly during overlap (local maximum 0.0198 vs 0.0201 at 2.25 s). Tide-off canvas and water matched at all six checkpoints through step 600.

Chrome 159 headless, M5 Pro Metal, same live protocol. Both sizes sustained 60 fps, median 16.7 ms. Idle/active p95 was 17.7/17.6 ms at 1169 high and 16.8/16.8 ms at 1012 low. Done locally pending director review. No push. Unchanged archive files remain untracked.

## Correction 3 · thinner swell with depth

Board a7c3829, source 48a2e72, work 4387c1c. Transplant swash-test.html, this report and [matched high water](../Tools/beach-sketch/clips/beach3b-high-c3.mp4). Same high start, seed 7, immediate call and normal speed. Old left, revised right, original brightness, 3600×1170, 10 s at 60 fps, 25.05 MB. FFmpeg decoded 600 consecutive frames without adjacent repeats.

Before editing I replayed 48a2e72 in Chrome and inspected high-c2 with 6.3 Video Understanding. The broad dotted face at 1.5–2 s had a nearly level bright middle. Only the incoming reflection now tapers with local surface elevation and shoreward drop. Video Understanding on high-c3 showed a slightly slimmer arc on the right moving into the same break at 2.5–3 s. The difference is subtle.

In the correction 2 region, frames 75–109, I averaged glyph weight across x for each row and measured the span from first to last row above 0.031. Mean width fell from 35.2 to 32.1 cm. Mean weights by fifth shoreward went from 0.077/0.160/0.212/0.213/0.124 to 0.076/0.154/0.195/0.181/0.100. Across frames 60–109 peak light went from 0.315 to 0.313, mean weight from 0.0378 to 0.0315 and coverage from 21.9% to 19.8%. Both held five visible cells from frame 19 without gaps until foam at 110, a 1.52 s lead.

Water hashes every 30 frames, raw water mask, foam, glow and sparkle hashes across all 600 frames and all six tide-off checks matched. The shared limiter still affects displayed foam slightly (0.0201 vs 0.0203 at 2.25 s). Same Chrome 159 M5 Pro Metal live test at both sizes gave 60 fps, median 16.7 ms, idle/active p95 16.8/17.3 ms. Other GPUs untested. Done locally pending director review. No push. Unchanged archive files remain untracked.

## Correction 4 · broken light on the approaching crest

Board d1bc5be, source b8ed90b, work 48d11eb. Transplant swash-test.html, this report and [matched high water](../Tools/beach-sketch/clips/beach3b-high-c4.mp4). Old left, revised right. Same high start, seed 7, immediate call and normal speed. Original brightness, 3600×1170, 60 fps, 10 s, 24.59 MB. FFmpeg decoded 600 consecutive frames without adjacent repeats.

Before editing I used 6.3 Video Understanding on [Juan Camilo Trujillo Botero’s aerial](https://www.pexels.com/video/aerial-view-of-waves-crashing-on-beach-at-night-37757498/) and then high-c3, and replayed b8ed90b in Chrome. At 5–9 s the aerial shows a patch advancing from the lower right toward the spent wave. High-c3 still lit much of the face at 2 s. The new shader estimates crest position from three surface heights spanning 25 cm. A narrow reflection builds with steepness while neighbouring sections fade independently. A faint darkening follows the offshore side on the water ground alone.

Video Understanding on high-c4 showed very faint fragments at 1.5 s, a clearer edge at 2 s and the same breaking patches by 3 s. The second wave catches light on the left near the ray at 8.55–9 s. At x=1.2–1.6 m down to y=1.35 m over frames 480–524, visible coverage fell from 25.8% to 18.4%, including residual foam and wake.

Using correction 3’s first-wave protocol, mean width fell from 32.1 to 15.3 cm. Peak light held at 0.313, mean glyph weight fell from 0.0315 to 0.0102 and coverage from 19.8% to 6.0%. Five visible cells held continuously from frame 34 vs 19 until foam at 110, shortening lead from 1.52 to 1.27 s. The approach is deliberately easy to miss offshore.

Water hashes every 30 frames and raw water mask, foam, glow and sparkle hashes across all 600 frames matched. The shared limiter still changes displayed foam slightly during overlap (local maximum 0.0203 vs 0.0207 at 2.25 s). All six tide-off canvas and water checks matched. Same Chrome 159 M5 Pro Metal live protocol, 60 fps and median 16.7 ms at both sizes. Idle/active p95 was 17.4/17.6 ms at 1169 high and 17.5/17.4 ms at 1012 low. Other GPUs untested. Done locally pending director review. No push. Unchanged archive files remain untracked.
