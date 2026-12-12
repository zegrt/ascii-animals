# Report beach2h

Status: done with concerns
Board commit: a6541c6 (brief)
Work commit: see the push line (the commit that adds this report)
Files changed: `Tools/beach-sketch/` only, and only new outputs: `clips/frame-50.mp4`, `frame-55.mp4`, `frame-60.mp4`,
`clips/frame-options.json` (every number below, wet share per row per seed), `stills/frame-50.png`, `frame-55.png`,
`frame-60.png`, `stills/frame-options.png`. No page or script changed: `swash-test.html`'s existing `?shore` does it.
Observed before editing: 4d6907f. With `?shore=1.43` (beach2g) the still water line sat 13 cm above the screen's top.

## The three framings

`?shore` is the metres from the screen's bottom up to the still water line, and the screen is 1.299 m tall. Each still
on the sheet is seed 7 at 10 s, with its brightness lifted × 2.5 so the frame reads at sheet size. The clips are shown
at true brightness.

| | 50 % | 55 % | 60 % |
|---|---|---|---|
| `?shore` | 0.65 | 0.585 | 0.52 |
| Still water line from the top | 49.96 % | 54.96 % | 59.97 % |
| **Sea** (always water) | 43 % | 48 % | 53 % |
| **Swash** (sometimes wet) | 57 % | 52 % | 47 % |
| **Never-wet sand** | 0 % | 0 % | 0 % |
| Screen wet at an instant, mean | 74 % | 78 % | 82 % |
| Sea's edge (water 99 % of the time) | 40 % from the top | 45 % | 52 % |
| Row where the wet share drops under 25 % | row 58 of 62 (seed 7: 60, seed 12: 57) | row 61 (seed 12 only; seed 7: none) | none on screen |
| Row where it drops under 10 % | none on screen | none | none |
| Bottom row wet (seed 7 / 12) | 19 / 12 % | 26 / 19 % | 32 / 28 % |
| Crab's rows wet (seed 7 / 12) | 37 / 33 % | 44 / 41 % | 51 / 49 % |

- **How the shares are counted:** each sea, swash and sand share is a share of the screen's cells. Each cell is
  classed over 2 minutes and both seeds: sea is wet in at least 99 % of samples, never-wet sand in none, and swash is
  in between.
- **What counts as wet:** a cell is wet when its drawn water coverage is over 0.5. That is the eased `water` channel
  the picture is drawn from, `smoothstep(0.3 mm, 2 mm)` of the depth, averaged over the cell. In effect, water about
  1 mm deep or more.
- **Sampling:** 10 times a second over 2 minutes from the clip's start, so 1,200 samples per seed and framing.
- **The Dock:** its top edge, 70 pt above the bottom, falls in row 58 of 62. At 55 % the 25 % line (row 61) is under
  the Dock.
- **The crab outline:** the 15 cm shell with the legs out, from `crab-body.html`'s `SH` and `LEG` constants. It uses
  the rest pose at full stand, faces the sea, and spans 39 × 20 cm. It is placed in the lowest band above the Dock
  line, 8 pt clear of it, and covers rows 48 to 57. No band on screen is dry between waves at any of the three
  framings. That is the main concern below.

**The open sea at the top, over the clips:**

- It is a dark band with no breaking and no foam.
  - Mean foam is 0 down to row 27 at 50 % (44 % of the height), row 30 at 55 % (48 %) and row 34 at 60 % (55 %).
  - Glow there averages 0.03, a faint even level with no peak.
- At true brightness the band reads as near-black water: faint broad swell shading and a few single sparkles.
- The bores first light up about 7 to 9 cm seaward of the still water line, and the lit foam and glyph tiles live on
  the run-up below it.
- The sim has no breaker zone: waves enter at the inflow edge as already-broken bores (the scale sheet: inner surf,
  2.5 to 6 cm). Moving the camera up shows more of that calm water, not breaking waves.

## Checks
- **The water is identical across the three:** the same URL except `?shore`, the same seed 7, warm-up and settings.
  The sim never reads `VIEW`, which is used only in `render()` and the pointer.
  - A hash of the sim's depth and velocity at the end of each 30 s clip, down 19 columns (x 1.55 to 3.45 m), is
    -174075322 for all three.
- **`swash-test.html` without `?shore`:** the file is unchanged. `git diff 4d6907f -- Tools/beach-sketch/swash-test.html`
  is empty, so its output is byte-identical by construction.
- **Clips:**
  - x264 `-crf 16 -preset slow -tune animation`, yuv420p, 1800 × 1170 (padded from 1169 as in beach2g), 60 fps;
  - 1,800 frames each, 30.0 s, seed 7, DPR 1;
  - 12.2, 11.3 and 10.4 MB.
- **Target:** Chrome headless, ANGLE Metal (Apple M5 Pro). Frames were stepped deterministically through the page's own
  `?debug=1` hooks (`stepFrame`, `render`, `_cells`). Timing was not measured: this step changes no code.

## Rulings
- **The still for each panel is 10 s into seed 7,** the same moment for all three. It shows a run-up in the lower half.
  If wrong: other moments are one re-run away.
- **"The lowest band where it could sit between waves"** is read as the lowest band above the Dock line, since no
  band is dry. The crab's rows there are wet 33 to 51 % of the time.

## Concerns (for the director)
- **No dry sand at any of the three.** Run-ups reach about 1.1 m above the still water line, and the screen shows
  0.52 to 0.65 m of beach. So the whole beach part of the screen is swash, and even the bottom row is wet 12 to 32 %
  of the time. A crab anywhere on screen gets water over it often, more so the more sea is shown.
  - This is the trade from the beach2g ruling: a 1.3 m screen cannot hold the sea, the run-up and dry sand at once.
  - It suits the proposed burrowless crab that digs itself in, if that is the redesign. Otherwise the crab's spot is
    under the Dock, or off screen.
- **The sea at the top is a dark, quiet band** (43 to 53 % of the screen), not breaking surf.

## Suggestions
None.

## Noticed
- The capture server and driver are scratch tools, as in beach2g. They are not committed.

Pushed and clean: yes (see the push line).
