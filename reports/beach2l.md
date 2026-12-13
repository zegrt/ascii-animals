# Report beach2l

Status: done
Board commit: c213f3c (brief)
Work commit: the commit that adds this report on `beach-sketch` (parent 2c5c851)
Files changed: `Tools/beach-sketch/swash-test.html`, `crab-body.html`, `clips/frame-final.mp4`,
  `clips/frame-final-side-by-side.mp4`, `clips/frame-final.json` (every number below, per row, per τ and seed),
  all under `Tools/beach-sketch/`, and this report.
Observed before editing: 2c5c851. `crab-body.html` with no parameters opened at camera 2 (shore 1.43). Wet sand
  dried with τ 120 s (`wet / 120.0` in the dye pass).

## What was built

- **The frame:** `crab-body.html` with no `?camera` now opens at 2.8 m, with the swash test's own framing (the still
  water line 1.05 m above the bottom, the crab's shell 21 cm in the world, 135 pt on screen).
  - `?camera=2` gives beach2g's framing (shore 1.43), and `?camera=2.5` to `2.8` work as in beach2k.
  - `swash-test.html` keeps its own defaults (camera 2).
- **Drying:** τ 80 s instead of 120 s, one number in the dye pass. Nothing else about the sand or the water changed.
  - Sand now reads dry about 1.2 τ after its last wetting, when its drawn wetness falls under 0.3: about 96 s, down
    from 144 s.

## Show

Over 2 minutes from the clip start (warm-up 136 s, as beach2k), at 2.8 m, seeds 7 / 12. The strip is the bottom
7 rows, 20.5 cm.

| τ | strip reading dry over half the time | bottom row reads dry | strip, mean share reading dry |
|---|---|---|---|
| 120 s (beach2k) | 0 / 2.9 cm | 35 % / 54 % | 12 % / 18 % |
| **80 s (built)** | **0 / 5.9 cm** | **41 % / 66 %** | **16 % / 35 %** |
| 100 s | 0 / 2.9 cm | 37 % / 60 % | 13 % / 27 % |
| 70 s | 0 / 5.9 cm | 46 % / 67 % | 19 % / 39 % |
| 60 s | 2.9 / 8.8 cm | 51 % / 68 % | 23 % / 44 % |

- The 120 s row reproduces beach2k's table exactly, so the numbers compare.
- **The water is the same at every τ:** the sim's water state hashes the same. The share of time each row is under
  water moves by at most 0.01 % (1.13 → 1.14 % on seed 12's bottom row). That is likely the drawn sparkles on wet
  sand, which follow its wetness.
- **No nearby value reads clearly better.** 60 s adds 3 cm of strip reading dry over half the time and 2 to 10
  points on the bottom row. None of these values gets the strip reading dry most of the time.
  - The strip is under water only 0.9 to 5 % of the time, but each wetting takes about 1.2 τ to read dry again: 72 to
    120 s across these values.
  - Only the strip's bottom reads dry over half the time, and seed 12 reads drier than seed 7 even though its bottom
    row is wet a little more often (1.1 % against 0.9 %). I didn't look into why.
- **Clips** (seed 7, 30 s, 60 fps, 1800 × 1170, warm-up 136 s, x264 `-crf 16 -preset slow -tune animation`, BT.709,
  the crab hanging out with `crabTest.hangOut(855, 150)` as in beach2k):
  - `clips/frame-final.mp4`: 17.2 MB.
  - `clips/frame-final-side-by-side.mp4`: 24.8 MB, 3604 × 1170, beach2k's `dry-zoom.mp4` on the left (from its
    lossless capture), a 4 px divider, the new one on the right, at the same moments.
  - The crab does what it did in beach2k: rest for all 30 s, no startles, ends where it started.
  - True brightness: the mp4's average luma is within 1.2 % of the capture's (beach2k's: 1.1 %).
  - The difference between the two is subtle at a glance. It sits only in the bottom third, where sand that was wet
    turns grainy and dry sooner.
- **Watched:** I can't play video in real time. I looked at frames from both clips and at a difference image of the
  two. Please play them at full speed.
- **Frame time:** not measured. One divisor in the same shader line changes, so the cost can't change.

## Checks run

- **`swash-test.html` with no parameters still opens at camera 2 as before; only the drying time differs:** passed.
  - 20 s, every frame rendered (`?debug=1&freeze=1`). The new page and 2c5c851 with only τ set to 80 give the same
    view (camera 2, 900 pt/m, x 1.5, y 1.3 m), the same picture hash every second, and the same sim state at the end.
  - 2c5c851 unchanged differs from the first second on, through the sand only.
- **`crab-body.html`:** compared the same way (`?test=1&freeze=1`), against 2c5c851 with only τ set to 80:
  - with no parameters it is identical to the old `?camera=2.8`;
  - `?camera=2` is identical to the old default.
- **The capture matches beach2k's:** I rendered 2 s of beach2k's clip from 2c5c851. Frame 60 matches frame 60 of
  `dry-zoom.mp4` best (40.8 dB, against 39.7 / 40.0 dB one frame off). Encoded the same way, it matches at 58 dB.

## Rulings

- **`crab-body.html` takes any `?camera` outside 2.5 to 2.8 as camera 2**, as before. Only a missing `?camera` means
  2.8. Cost if wrong: one line.
- **The side-by-side's left half is beach2k's lossless capture**, not its mp4 re-decoded, so it isn't encoded twice.
  That capture matches `dry-zoom.mp4` at 50 dB.

## Suggestions

None.

## Noticed

- **The crab starts off screen.** With no parameters the crab now starts at its burrow mouth (x 2.45, y 2.9 m), and
  the 2.8 m framing ends at y 2.65 m. So it starts below the screen and walks up into view (in the check run it was on
  screen by 20 s). The burrow itself isn't drawn on screen. The crab plan (no hole, digs in) replaces the burrow, so
  I left it.
- **`crabTest` scenes and runs now record at 2.8 m** unless the URL says `?camera=2`. Re-recording an older scene
  needs `?camera=2`.
- **The scratch tools are not committed**, as in beach2h to 2k (capture server, CDP driver, the cells measure).

Pushed and clean: yes (see the push line).
