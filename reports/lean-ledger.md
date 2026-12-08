# Lean: the ledger

Lines of code and scripts (Swift, shell, Python, JS/TS, Metal, HTML; the director's sketch and the golden manifests
excluded). Before: perf-e1 @ 706d418. After: lean-final (lean-lm @ f0d9274 plus the Web reference scripts moved to the
tag `tools/web-reference-2026-12` and release.yml pinned). The plan's ~27.4k was not reached; see "Step back" in
`docs/plans/2026-11-30-lean-sprints.md`.

| Part | 3.0.1 | Before | After | Change |
|---|---:|---:|---:|---:|
| App (`Sources/ASCIIAnimals`) | 4,511 | 7,125 | 6,468 | −657 |
| Engine (`Sources/OceanKit`) | 7,025 | 16,082 | 14,718 | −1,364 |
| of which the Meadow | 0 | 6,672 | 5,210 | −1,462 |
| Checks (`Sources/OceanChecks`) | 2,848 | 9,247 | 7,502 | −1,745 |
| OceanTool | 534 | 837 | 665 | −172 |
| Golden (reference frames, new) | 0 | 0 | 859 | +859 |
| Tools | 1,049 | 2,081 | 1,684 | −397 |
| **Total** | **15,967** | **35,372** | **31,896** | **−3,476 (−10%)** |
| Shipped code (app + engine) | 11,536 | 23,207 | 21,186 | −2,021 (−9%) |

Also: test and measuring code left the app (the card probe, the Meadow's probes, tool input and sheets); the Meadow's
simulation runs at about half its CPU (sprint 2); the reference frames (17,677 frames, 34 snapshots) guard what
follows. Where the size still is: the Meadow's drawing (about 2,300 lines of tuned look) and the checks.

Deferred, each waiting on something live: `Tools/energy.sh` (~1,000 lines, to ~750) and AppIdentity's preview and
built-in-only flags and the frame meter in `main.swift`, after the performance session; PointerTrace and
PointerRouter's trace counters, after the banner re-test. For 3.1.1 (review-lm): a leaving butterfly can stay off
screen up to ~3 s after a relayout; a flight chord under 4 pt can clip a screen gap's corner.
