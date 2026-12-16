# Beach handoff

Use `beach3f` at `6dbd9b5` for the web sketch. The [board](../WORKBOARD.md)
tracks open work. The earlier fish question is closed. No build is queued.

## Run the current beach

From the repository root, extract the six files into a fresh folder.
This leaves the current checkout alone and skips the review media.

```sh
dest=$(mktemp -d)
git archive 6dbd9b5:Tools/beach-sketch crab-body.html swash-test.html crab-mind.js crab-flea.js crab-test.js reference.md | tar -x -C "$dest"
```

Serve that folder over local HTTP. Open this path for the combined scene.

```text
crab-body.html?manta=1&visits=1&repeat=1&seed=7&screen=1800x1169&dpr=1&ui=0&tide=1&tideStart=600
```

Use `tideStart=0` for low tide and `screen=1800x1012` for the shorter view.
The first visitor takes a few minutes. For a quick visual check only,
`crabLife.callManta()` skips the wait. Leave it alone for unattended tests.

## What to preserve

- The fixed 3.4 m view crops animals at the edges. The scene continues offscreen.
- The crab moves sideways and leaves tracks that water wears away. The manta
  banks into turns, avoids fast approaches and returns after quiet intervals.
- Keep the deep blacks, soft wet sand, thin incoming crest and faint open water
  reflections. The tide rises and falls over 20 minutes.
- For comparisons, match seed, time, tide, framing and brightness. Use Video
  Understanding to judge movement. Measure live pacing separately from capture.

## Where to check a change

On the sketch branch, `crab-body.html` hosts the scene and `swash-test.html`
runs the water, manta and rendering. `crab-mind.js` controls behaviour,
`crab-flea.js` handles fleas and `crab-test.js` contains the test harness.
Read `reports/beach3a.md` through `reports/beach3f.md` on that branch for
visits, tides, sand, drainage, reflections and code cleanup respectively. Some older clips
show superseded palettes.

For complex builds use Codex gpt-6.3-astra in a separate worktree. Keep the
app and sketch separate pending the director's decision. Follow the board's
safety and publishing rules. Never push to the frozen Sharks remote.
