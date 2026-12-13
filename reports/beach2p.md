# Report beach2p

Status: done. Every agreed check passed. One caveat: the tumble scene doesn't run on 857d941 either (see Noticed).
Board commit: a57eb06 (main, brief `briefs/beach2p.md`)
Work commit: the commit that adds this report on `beach-sketch` (parent 857d941)
Files changed: `Tools/beach-sketch/` (`swash-test.html`, `crab-body.html`, `crab-test.js`; 2 pages and 103 clips,
  stills and jsons deleted) and this report. Outside the repo: the archive folder `ascii-sharks-wallpaper-archive/beach-sketch/`.
Observed before editing: 857d941 in headless Chrome. The full check suite ran twice and gave identical results both
  times. That run is the reference for every comparison below.

## What was removed
- **Old pages:** `beach.html` (beach1) and `crab.html` (beach2 part A). Nothing on the branch loads them. Only old
  reports mention them.
- **The berm** (`swash-test.html`): `?berm`, `?crest`, `?bermface`, `?bermback`, `?soak`, `BERM_K`, the berm's bed
  shader, `bermUniforms`, `bedRow`, `bermLine`, and their debug exports. With the berm off, the shaders build to the
  same source as before.
- **Claw shades** (`crab-body.html`): `tan`, `cream` and `?claws=0` are gone. Bone is the claws' only shade
  (`CLAW_TINT`). beach2n's dim tile and joint were already removed in beach2o, so nothing of them was left to remove.
- **Cameras:** the swash test takes 2 (its default), 2.8 and 5. The crab page takes 2.8 (its default) and 2. The
  2.5 to 2.8 range is gone, and any other value falls back to camera 2, as before.
- **Fixed knobs, baked in at their defaults:** `?rise` 0.9 and `?vol` 0.7 (beach2i), `?wave` 0.8 and `?drain` 0.6
  (beach1d's pace), and the crab page's `?hold` (hysteresis always on).
- **Burrow code:** none was left. The mind (`crab-mind.js`) is unchanged, and no declaration in the four files is
  unused. Two test comments still mentioned the burrow; I reworded them.
- Kept: the frame and the crab as approved, `?seed`, `?screen`, `?dpr`, `?fps`, `?freeze`, `?warm`, `?shore`
  (camera 2's framing), `?crab`, `?ui`, `?debug`, `?test`, and every debug hook and test in `crab-test.js`.

## Show: before and after (857d941, then this commit)
| | Files | Size | Lines |
|---|---|---|---|
| code | 7, then 5 | 0.4, then 0.3 MB | swash-test 1384, then 1310; crab-body 1142, then 1134; crab-test 611, then 610; crab-mind 493, then 493; reference.md 145, then 145; beach.html 1616 and crab.html 925, both deleted. Total: 6316, then 3692 |
| clips | 75, then 21 | 783.9, then 124.4 MB | |
| stills (with `studies/`) | 56, then 7 | 26.6, then 5.0 MB | |
| **branch tip** | **138, then 33** | **810.9, then 129.7 MB** | |

## Show: what was archived, and the hash check
- **Where:** `ascii-sharks-wallpaper-archive/beach-sketch/`, beside the repo, with the branch's own paths
  (`clips/`, `stills/`, `studies/`) and a `SHA256SUMS` manifest.
- **What:** 103 files, 681.1 MB.
  - **Clips (54):**
    - `break-40`, `break-45-before`, `break-rows.json`, `break-shore.json`;
    - `crab-body-v1` to `v4`;
    - `crab-life-seedA` and `seedB` and `crab-life2-seedA` and `seedB`, with their logs (including the 15 and 30 fps logs);
    - `crab-scene-*` (burrow-cycle, cursor-between, cursor-rush, dig, late-wave, tumble), with their logs;
    - `crab2m-life-seed7.log.json` and `crab2m-life-seed12.log.json` (logs with no clip);
    - `crab2n-dig-side-by-side`, `crab2n-feed` and its log;
    - `dry-berm-40`, `dry-camera-25`, `dry-shore-20`, `dry-side-by-side`, `dry-zoom`, `dry-zoom-side-by-side`,
      `dry-band-reach.json`, `dry-options.json`, `dry-zoom.json`;
    - `frame-50`, `frame-55`, `frame-60`, `frame-final-side-by-side`, `frame-options.json`;
    - `swash-camera2`, `-v2`, `-v3`, `swash-camera5`.
  - **Stills (43):**
    - `break-first`;
    - `crab-body-*` (headings, poses, v2, v3 and v4 sheets, grey and colour);
    - `crab-burrow*` (4);
    - `crab-claws`, `crab-dash-v3-v4`;
    - `crab-life-*` and `crab-life2-*` (5);
    - `crab-lit-grey`, `crab-lit-scene`, `crab-offsets`, `crab-outlines-scene`;
    - `crab-poses*` (4);
    - `crab-sharp-compare`, `crab-v3-v4-compare`, `crab-walk-strips`, `crab-water`;
    - `dry-sheet`, `frame-50`, `frame-55`, `frame-60`, `frame-options`.
  - **`studies/` (6):** beach1b's a, b and c studies.
- **Check, before any delete:**
  - every copy's SHA-256 matches its source (103 of 103 OK);
  - every size matches (0 mismatches);
  - every copy matches the blob committed at 857d941 (0 mismatches).
- **No history rewrite, no force push.** The archived files stay in the branch's history. When the sketch lands it is
  squashed, so main never carries them.

## Checks run (headless Chrome, WebGL over Metal, this Mac; not the app)
- **Nothing visible changes.** Each run is 20 s with every frame rendered. I took the picture's SHA-256 every second
  (20 per run), and the sim state and dye fields at the end.
  - Pages: `swash-test.html?debug=1&freeze=1` and `crab-body.html?test=1&freeze=1`, at seeds 7 and 12.
  - Extra cameras: swash at 2.8 and 5, and the crab at camera 2 (seed 7).
  - All 7 runs are identical to 857d941: 140 of 140 picture hashes, and every sim and dye hash. The crab's state
    and place each second match too.
  - Old URLs (`?claws=tan&hold=0`, the crab at `?camera=2.6`, the swash test with
    `?berm=1&rise=2&vol=1&wave=1&drain=1`) now draw exactly the defaults (identical hashes).
- **Scenes** (`crabTest.SCENES`, run through `crabTest.run` without encoding):
  - dig, chill, pointer, feed and wave give identical state sequences and tracks to 857d941.
  - tumble: no water on either build (see Noticed). With the matching run-up found by hand (at 51.5 s, 3.2 cm deep at
    0.49 m/s), both builds give the same sequence. In it the crab steps back rather than tumbling.
- **`cellKinds(60)`:** 0 other at seeds 7 and 12, every count identical to 857d941. Seed 7: 645,825 empty, 160,567
  tile, 73,837 bare, 109,220 leg, 7,200 eye, 79,264 mark.
- **Frame time, unchanged.** Crab page at dpr 2 (3600 × 2338), GPU flushed each frame, `crabTest.bench`: 120 warm-up
  frames plus 3 × 900 measured, 3 rounds alternating the two builds.
  - 857d941: median 2.7 to 2.8 ms, p90 3.1 to 3.2 ms.
  - Now: median 2.7 to 2.8 ms, p90 3.1 to 3.2 ms.
- **Nothing loads a deleted file:**
  - `git grep` finds no reference to them outside old reports and briefs;
  - the test server logged no 404 in any run except the browser's own `/favicon.ico`.
- Not watched by eye. The pictures are bit-identical, so there was nothing new to look at.

## Rulings
- **`studies/` counted as stills** and archived: it is not in the keep list. Cost if wrong: copy it back from the
  archive.
- **`frame-final.json` kept** as `frame-final.mp4`'s measurements, its log in all but name. `break-rows.json` and
  `break-shore.json` were archived: they measure the break round, not `break-45.mp4`.
- **`crab2m-life-seed7.log.json` and `crab2m-life-seed12.log.json` archived:** logs of 120 s runs with no clip of
  their own. `crab2m-life-seed12-30s` keeps its log.
- **`?wave` and `?drain` baked in** as fixed knobs, like `?rise` and `?vol`. `?shore` stays: the crab page's camera-2
  framing uses it.

Suggestions: none.
Noticed:
- **The tumble scene's setup finds no water** on 857d941 or now. It looks between 20 and 50 s for a run-up 2 cm deep at
  0.4 m/s at (2.9, 1.95). Such a run-up comes at 51.5 s, but with it the crab steps back instead of tumbling. So
  `clips/crab2m-tumble.mp4` can't be made again from today's code.
- `swash-test.html` still has `?script=1`, the beach1 clips' scripted pointer. It is not in the brief, so I left it.
Pushed and clean: yes (see the push line).
