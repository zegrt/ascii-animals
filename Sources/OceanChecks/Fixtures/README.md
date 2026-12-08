# Check fixtures

`golden/`: the golden frames' manifests and timelines (`Tools/golden.sh`); record them again only with the director's
say.

The Meadow's sketch fixtures are not here. The checks read the single copies in `Tools/meadow-sketch/fixtures`
(`meadowSketchFixtureURL`, found from the checks' source path, so from any working directory). They were recorded
from the Meadow sketch (`Tools/meadow-sketch/meadow.html` on `meadow-sketch` at 4e1b869), never edited by hand.

- `air-flowers.json`: the sketch's own replay fixture (`meadowSketchReplay`). Its format is documented at the top of
  the sketch's export code ("Replay fixture").
- `meadow-probe-1600x913.json` (`meadowSketchGeometry` reads its planted flowers and kinds): the m1 builder's probe of
  the sketch at 4e1b869. A copy of the sketch with `meadow-probe.js.txt` (beside it) appended before `</body>`, and two
  hooks added before its `if (FIXTURE)` line (`window.__makeFlower`, the sketch's `makeFlower` run on a given stream,
  and `window.__stream`, a fresh `mulberry32`), was opened in headless Chrome (`--headless=old`, a fresh profile, so
  the sketch's defaults) with `?seed=4242&debug=1&freeze=1&panel=0` at window size 1600 x 1000 (viewport 1600 x 913),
  and the JSON it writes into the page read with `--dump-dom`. It records the planted flowers and their leaf and
  floret geometry, then a run of air, a stir, clicks and their geometry, and one flower of each of the seven kinds made
  by `makeFlower` on the stream `mulberry32(777)`. Numbers are rounded to 6 decimals. A flower row is `[id, kind, x, y,
  R, rot, seed, n, f0, leaves, florets, ox, oy, age, clicked, fade or -1]`; a geometry row `[id, [[a, len, wid, k]…],
  [[x, y, s, open, rot]…]]`; a kind row `[id, kind, R, rot, seed, n, f0, reach, leaves, florets]`.
