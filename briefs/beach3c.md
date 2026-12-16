# beach3c · Tracks and drying sand

Cyril on 16 Dec 2026, “ok better whats next” then “ok go” to starting with
tracks gradually washed away without reappearing and wet sand drying unevenly.
Approved design. Manager on WORKBOARD. Builder Codex gpt-6.3-astra.
Base beach3b @ 3cda67a. Board commit introduces this brief. Manager publishes beach3c.
Inspect reports/beach3b.md and use 6.3 Video Understanding on high-c4 right side.
Reproduce distant mark reappearance on base in Chrome before editing.

Web sketch only. wetMap currently erases inside the crab's moving window. Track
wash exposure wherever marks persist, even with the crab offscreen. Let weak wash
soften prints, deeper or repeated wash remove them. A retreat, redraw or fresh
print must never restore the lost part. Dry tracks retain normal lifetime.
Keep the sand quiet. Use the local wetting history and beach surface to vary
drying gently in place. Retain the brief sheen and longer damp phase, avoid
flickering noise or a uniform timer. Preserve water, tide, new swell, animal
behaviour and controls. No streams, depressions or new animals. Avoid full-grid
CPU readback. Limit changes to Tools/beach-sketch/ and reports/beach3c.md.
Preserve all prior clips. No app changes. Named review risk none.

Verify near and distant tracks, partial wash, full wash then retreat and redraw,
new marks on washed sand, dry controls and drying after repeated wetting.
Check both tide extremes, tide off, water parity, crab and manta and live frame
cost at 1800x1169 and 1800x1012. Show matched old/new at normal speed through
retreat and a drying example at original brightness. Label any time compression.
60 fps, under 50 MB per clip. Check continuity and inspect videos with 6.3
Video Understanding. Report URLs, timings, measurements and limits. Commit
locally only, no push, no private paths in commits. Stop for director review.
End with report in: beach3c, status, commit, changed files and clip paths.

## Correction 1 · black sand A

Cyril chose “keep it a” from the low-tide preview. Apply A exactly on 5b7c19c,
no warmth from B. In tide mode only, swash-test.html ground shader, RGB dry
(23,21,21), wet (7,10,14). Replace the ground sheen mix with
`ground = mix(ground, rgb(44., 66., 79.), (0.44 + 0.22*hash(c,6)) * sheen);`
Keep FILM for sea unchanged. Grain cutoff 0.36 and grain opacity factor 0.36.
Sheen contribution to lum 0.27. Preserve tide-off, wear, drying and motion.
Verify against the supplied A captures at steps 175, 330 and 425. Same low URL
as report with freeze=1, sense.wait=true, stepFrame and render every step, no
immediate manta call. Check high tide, tide off parity and performance. Append
measurements to reports/beach3c.md. No new clip required. Local commits only.
