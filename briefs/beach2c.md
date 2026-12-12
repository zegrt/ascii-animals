# Brief beach2c: the crab drawn sharp, the way the spiders are drawn

Size: Content (a drawing change on the approved body; the director's "ok" 2026-12-12)
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, from its tip 87551b3. Commit and push only there.

## Why
The director on beach2b: "a bit too blurry now". On the round before (part A4): "but also last one was too
blocky". Both rounds drew every crab cell as a full tile, A4 sharp, beach2b faded by coverage and motion-blurred.
The spiders are neither: solid tiles only in the middle of a body, bare glyphs at its edge, legs as bright stroke
glyphs on dim tiles. The director: "ok" to drawing the crab the same way. Spec: the look section of
`docs/plans/2026-12-12-crab-fundamentals.md` (changed today, see the Legs and Edges lines).

## Do
Change only how `crab-body.html` paints the crab. The body, gait, headings, threat stance, brightness and the clip
script stay as in 87551b3.
1. **Body cells** (shell, claws, arms): follow the spider painter in `Sources/OceanKit/Web/WebPainter.swift` (the
   body pass near line 740). A cell the body covers mostly gets a solid lit tile with a carved glyph from the ramp,
   carved as dark as in part A4 (`stills/crab-lit.png`). A cell it covers partly gets a bare edge glyph with no tile
   (`: ;` for more, `. ' ,` for less). A cell is either a tile, a bare glyph or empty: no grey tiles faded by
   coverage.
2. **Legs:** a pale stroke glyph that follows the segment (`/ \ | - _ ¯`) on a dim tile, one cell wide, like the
   spiders' legs (`legLevel`, `legBlock`). The glyph as pale as the shell; joints a little darker; tips end on the
   glyph alone.
3. **Eyes:** a dark eye glyph in one whole cell on its pale stalk, as the spiders' eyes are. No half beads.
4. **No motion blur** anywhere, the burst included.
5. **The clip** `clips/crab-body-v2.mp4`, the same script and seed as v1, encoded sharp: the v1 file is 2.8 Mbit/s,
   which softens glyphs on its own. Use a quality setting where a frame of the clip and the same frame drawn
   straight from the page look the same at 2x zoom.
6. **Stills:** `stills/crab-body-v2-headings.png` and `crab-body-v2-poses.png` as before, plus
   `stills/crab-sharp-compare.png`: the same moment from A4, v1 and v2 side by side at viewing size.

## Checks
- Every crab cell in a sampled frame is a tile, a bare glyph or empty: count any cell that is none of these.
- A frame of the encoded clip against the page's own frame at 2x zoom: say whether they match.
- The smoothness measure at 60 and 30 fps, by part, as in beach2b, for the record only. Don't add blur or fading to
  bring it down; the director judges motion by eye.
- Frame time at 2560 x 1440.

## Rules
Only `Tools/beach-sketch/` files, the clip, the stills and `reports/beach2c.md`. No app code. Don't launch the app or
touch the wallpaper, ~/Applications or the app's defaults. No local paths, names or emails in files or commits.

## Output and done when
Commit and push on `beach-sketch`; end with `report in: beach2c, <status>, beach-sketch @ <hash>`.
