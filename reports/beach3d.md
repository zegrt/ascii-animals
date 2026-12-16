# beach3d · Backwash on black sand

Done with a live pacing concern, pending director review. Board 593d20b, work 55fe8ce. Transplant swash-test.html, both clips and this report onto 01d4b0a. Local only. Unchanged archive files untracked.

Before editing I inspected [Juan Camilo Trujillo Botero’s night aerial](https://www.pexels.com/video/aerial-view-of-waves-crashing-on-beach-at-night-37757498/) with 6.3 Video Understanding at 3.5–8.5 s. Broad lobes thinned to threads by 7.5 s. In the live A base at 6.33 s the water beside the crab was already dark. I deepened the lower parts of existing fixed undulations above the tide strip. In the cell shader, thin seaward flow deeper than its flanks 3.75 cm away picks up pale lace. Only faster threads gain a faint cyan component. No new water source or extra pass.

## Playback

[High](../Tools/beach-sketch/crab-body.html?manta=1&visits=1&repeat=1&seed=7&screen=1800x1169&dpr=1&ui=0&tide=1&tideStart=600) · [Low](../Tools/beach-sketch/crab-body.html?manta=1&visits=1&repeat=1&seed=7&screen=1800x1012&dpr=1&ui=0&tide=1&tideStart=0). Serve over HTTP. Cross both heights with both tideStart values. Captures use high, freeze=1, immediate crabLife.callManta(), synchronous sensing, stepFrame and render per frame. Both at original brightness and normal speed, one padding row. Inspected both with 6.3 Video Understanding. FFprobe timestamps consecutive at 60 fps, FFmpeg frame hashes show no adjacent duplicates.

- [Retreat](../Tools/beach-sketch/clips/beach3d-retreat.mp4), 360 frames, 13.07 MB. Base left, revised right, seconds 3–9. Watch just left of the crab at 3–5 s. Fine broken threads stand out against the thinning sheet. Best at native size.
- [Successive waves](../Tools/beach-sketch/clips/beach3d-waves.mp4), 1080 frames, 17.89 MB. Compare the deeply cut retreat at 8 s with the shorter wash at 13–15.5 s.

## Measurements

- High, isolated first retreat by setting amp to zero for waves starting after simulation second 19. GPU grid (506,322) held 1.84 mm at 9.5 s with less than 0.3 mm 5 cm up and down the slope. It fell to 1.19 at 10.5 s, 0.23 at 11.5 and zero at 12. Across columns 130–669 and rows 300–364 total depth declined to below 0.5 mm summed by 16.5 s and stayed there through 18 s.
- At (198,322), 8.25 s, 2.72 mm moving seaward at 0.240 m/s qualified for full added light. By 9.25 s only 0.41 mm remained, by 9.5 s 0.07 mm at rest. Source is zero at ≤0.3 mm or ≤0.15 m/s, with the existing 0.1 s falling ease. No qualifying samples in that strip from 11 s through 18 s at half-second checks. Existing foot and wet sand effects remain.
- Tide omitted at 1012, water state and canvas PNG SHA-256 prefixes matched base at steps 300 and 600.
- Over 1200 steps, sampled every 12 with a temporary counter in the existing manta survey. High 1169 / high 1012 / low 1169 / low 1012 minimum surveyed depths were 17.8 / 23.0 / 21.7 / 21.7 mm. Centre separations exceeded 1.26 m, crab centre stayed at least 8 cm inside the lower edge. All four visits finished. A 0.90 mark at (110,52) stamped on the crab clock cleared by 5 / 20 / 15 s in the first three runs. At low 1012 the weaker wash left 0.86 at 20 s.
- Chrome 159.0.8154.60 headless, asynchronous sensing and immediate visit. In that same order, 5 s live after 1.5 s warm-up gave 43.3 / 40.3 / 44.9 / 35.5 fps, median interval 16.7 ms throughout, p95 66.6 / 66.7 / 50.0 / 83.4 ms. Other workloads were active. A separate Metal high 1169 test flushing every frame with a one-pixel read over 120 steps gave base/revised median 7.0/9.7 ms and p95 9.2/12.7 ms.
- Metal live high 1169 varied with the run. Base then revision for 6 s each yielded 53.7 and 32.4 fps. Repeating in reverse order for 4 s each gave both 60.0 fps, p95 16.8 ms revised and 16.7 ms base. Sustained live 60 remains unconfirmed under load. The clips use fixed simulation steps independent of browser pacing.
