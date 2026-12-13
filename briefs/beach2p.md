# Brief beach2p: clean up the beach sketch

Size: Content (the director: "yes cleanup first then get back to me", 2026-12-13)
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, from its tip 857d941. Commit and push only there.

## Why
The sketch carries old files, rejected options and 784 MB of clips from every round. Clean it so only what is
approved and in use remains. Nothing the director sees changes.

## Do
1. **Old files:** delete `beach.html` (beach1's page) and `crab.html` (beach2 part A), once nothing loads them.
2. **Rejected and unchosen options, with their code, knobs and tests:**
   - the berm (`?berm`, `?crest`, `?bermface`, `?bermback`, `?soak`, `bedRow`, `bermLine`);
   - beach2n's claw look (dim tile and joint) and the unchosen shades (`tan`, `cream`, `?claws=0`): bone is the
     claws' only look;
   - camera widths other than 2 (the swash test's default), 2.8 (the crab page's default) and 5;
   - any burrow code the mind no longer uses, and tuning knobs whose values are now fixed (for example beach2i's
     `?rise`, `?vol`), baking in the current defaults.
   Keep what the director's frame and crab use, the debug hooks the tests need, and the tests for what remains.
3. **Clips and stills: keep only these** (and their `.log.json` where there is one):
   - clips: `break-45.mp4`, `frame-final.mp4`, the seven `crab2m-*.mp4`, `crab2n-dig.mp4`, `crab2o-bone.mp4`;
   - stills: `crab-outlines.png`, `crab-lit.png`, `crab-sizes.png`, `break-sheet.png`, `dry-zoom-sheet.png`,
     `crab-dug-in.png`, `crab-claw-shades.png`.
   Before deleting anything else, copy every clip, still and json you remove into one archive folder outside the
   repo, beside it (name it `ascii-sharks-wallpaper-archive/beach-sketch/`), and check the copies match (sizes and
   hashes). Then delete them from the branch.
4. **No history rewrite, no force push.** The old clips stay in the branch's history; when the sketch lands, it is
   squashed so main never carries them. Say so in the report.

## Show
- Before and after: lines per file, file count, and the branch tip's total size (code, clips, stills).
- The list of what was archived and where (the folder's name only, no full path), with the hash check.

## Checks
- **Nothing visible changes:** at their defaults, `swash-test.html` and `crab-body.html` (`?test=1&freeze=1`, seeds
  7 and 12, 20 s each, every frame) give the same picture hash every second and the same sim state as 857d941. The
  scene scripts (dig, feed, tumble, chill, pointer) give the same state sequences.
- `cellKinds(60)`: 0 other. Frame time unchanged within noise.
- Nothing left on the branch loads a deleted file.

## Rules
Only `Tools/beach-sketch/` and `reports/beach2p.md` on the branch, and the archive folder outside the repo. No app
code. Don't launch the app or touch the wallpaper, ~/Applications or the app's defaults. No local paths, names or
emails in committed files.

## Output and done when
Commit and push on `beach-sketch`; end with `report in: beach2p, <status>, beach-sketch @ <hash>`.
