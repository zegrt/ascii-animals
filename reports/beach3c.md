# beach3c · Tracks and drying sand

Done locally for director review. Board ba6b95c, work 91f5d25. Transplant crab-body.html, swash-test.html, both clips below and this report onto 3cda67a. No push. Unchanged archive files remain untracked.

Chrome 159 headless, same-origin frames. Open `crab-body.html?manta=1&visits=1&repeat=1&seed=7&screen=1800x1169&dpr=1&ui=0&tide=1&tideStart=600`. Use tideStart=0 for low and omit tide for legacy behavior. Before editing I inspected high-c4 with 6.3 Video Understanding. The right panel showed run-up at the crab around 4.3 s and retreat by 7.7 s. In Chrome on 3cda67a I stamped distant prints at column 110. Row 52 went from exposed to fully masked at 5 s (9.6 mm) and back to visible at 8 s (zero depth, 0.47 ink alpha).

## Playback

- [Matched wash](../Tools/beach-sketch/clips/beach3c-wash.mp4) at normal speed, 9 s, 22.42 MB. Base left, revision right. Watch the diagonal trail at lower right in each half. For a repeatable test I called stampPrint before stepping, columns 92 through 128 by twos, rows 48 + floor((column − 92)/4) and two rows below offset one column right. At 7.9–8.9 s the old trail returns. The submerged section stays gone on the right, with faint prints at the dry end.
- [Drying](../Tools/beach-sketch/clips/beach3c-dry.mp4) at **12×**, 10 s, 4.08 MB. Default warm-up and first wave, then zeroed amplitudes for waves starting after simulation time 19 s to isolate drying. The last sheen recedes in the first second. The ragged damp band fades slowly and grain returns through 9 s. Subtle at original brightness. Across row 54 wetness ranged 0.78–0.90 at 24 simulation seconds, 0.42–0.64 at 60 and 0.14–0.34 at 120.

Both use the high URL plus freeze=1, immediate crabLife.callManta(), sense.wait=true, 1 or 12 stepFrame calls per render. Original brightness, 1800×1169 per view padded one row. Inspected both with 6.3 Video Understanding. FFmpeg decoded 540 and 600 frames at 60 fps with consecutive timestamps and no adjacent duplicates.

## Checks and limits

- Tide mode integrates wear every step on the GPU. Only occupied cells return through the sensing fence, four samples per glyph in batches of 128. New stamps skip the incomplete first interval (normally up to 67 ms at 60 fps) to exclude earlier water. Late results check stamp time. The crab still senses its local window.
- Seed 7 high, test strength 0.90. Near (63,50) gone by 3 s, distant (110,52) gone by 5 s and still gone after full redraw at 9 s. A fresh mark there held 0.90 for 0.5 s. Weak wash at (110,57) left 0.57 at 6 s and 0.54 after redraw. All 276 marks on rows 47–48 cleared. With the crab held offscreen a new mark at (110,46) also cleared. Still-water control (110,60) held strength 0.90, age alpha reached zero at 30 s.
- Fixed relief and local soak vary damp decay. At (3.52,1.95) m successive waves raised soak from 0.72 at 4 s to 0.83 at 12 and 0.92 at 24. Afterward wetness fell from 1.96 through 1.73 at 26 to 1.00 at 30. Sheen retains the four-second setting.
- Water state hashes, crab positions and states matched base every 120 steps through 1200 at high 1800×1169 and low 1800×1012. Manta visits ended on steps 1072 and 1026 respectively. Tide off also matched canvas and water at six checkpoints through step 600.
- M5 Pro Metal, 3 s paused rendering and 7 s live with immediate call and 38 test prints, asynchronous sensing. Both sizes sustained 60 fps, median 16.7 ms. Idle/active p95 17.7/17.5 ms high and 17.3/17.2 ms low. Other GPUs untested.

## Correction 1 · Black sand A

Done locally on board 82615e4, shader 4d811ea. Transplant only swash-test.html and this report onto 5b7c19c. Cyril chose “keep it a”. Inspected the three A previews before editing. Only tide-mode ground colors, sheen, grain and sheen lighting changed. Sea FILM, wear, drying and motion remain unchanged.

- Chrome 159.0.8154.60 headless with Metal, low URL above plus freeze=1, sense.wait=true, stepFrame then render every step, no immediate manta call. Served actual files without preview substitutions. At steps 175, 330 and 425 decoded RGBA matched A exactly, zero differing pixels out of 2,104,200 per frame. With tide omitted the same three frames matched 5b7c19c exactly.
- High tide at the same steps rendered cleanly. Against 5b7c19c the first changed rows were 735, 980 and 848 respectively (zero-based), below the open water.
- Live, default sensing and visits, 7 seconds after 1.5 seconds of warm-up. High 1800×1169 and low 1800×1012 both averaged 60.0 fps with median frame interval 16.7 ms and p95 17.1 and 16.9 ms respectively. Measured requestAnimationFrame intervals, not GPU execution time. No new clips or push.
