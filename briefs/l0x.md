# Brief l0x: another language? A measured answer (research, read-only)

Size: Review (one researcher; no code changes). Code: `perf-e1` @ 706d418. Branch `lean-l0x` from main; commit only
`reports/l0x.md`.

## Why
The director (2026-11-30): "maybe even rewrite the whole thing in a more performant or better language even?", then
"also dont just say no about the lauguage i was serius". The lean plan's one-paragraph "no" isn't good enough. Answer
with measurements and sources, and recommend what's actually best, whatever it is.

## Do
1. **Where the app's time goes today, measured offscreen:** `swift run -c release OceanTool bench` (and `--desk`,
   each habitat) under `sample` or `xctrace`, split into simulation, building cells, packing, Metal encoding and
   the rest. Peak memory and binary size too.
2. **How much is the language:** rebuild with Swift's safety checks off (`-Ounchecked`,
   `-enforce-exclusivity=unchecked`) and measure the change; port one hot loop (the heaviest you find) to C in a
   scratch C target and measure it. That bounds what any faster language could save on our own work.
3. **What no language changes:** macOS's compositing of each frame (`docs/plans/2026-11-27-performance-plan.md`,
   `docs/plans/2026-11-27-perf-research-macos.md`, `git show origin/review-a2:reviews/a2.md`). Check those numbers'
   sources rather than taking them as given.
4. **The options, one row each:** Rust (objc2 and its Metal and AppKit bindings, as they stand today), C++ or
   Objective-C++, Zig, a C core under the Swift shell, moving the simulation and drawing into Metal compute shaders,
   and staying in Swift with tighter hot paths. For each: CPU, memory, binary size and launch time saved (measured
   or estimated with reasoning), code size, effort in weeks, and risks (the menu bar, Settings and the card are
   SwiftUI/AppKit; signing and notarization; CI; matching today's frames exactly).
5. **What comparable Mac apps use** (live wallpapers, terminal and game renderers), with sources.
6. **A recommendation**, with the conditions under which a rewrite would be worth it.

## Rules
Read-only. Experiments only in throwaway detached worktrees or a scratch folder outside the repo, removed at the
end (`git worktree remove`, no `--force`). Profile only `OceanTool` and `OceanChecks` runs, never the owner's apps
or WindowServer. Never launch the app or a test copy, never run `Tools/energy.sh` in a live mode, never touch
`~/Applications`, the owner's apps or defaults. No local folder paths in what you commit. Commit only; the manager
scans and pushes. End with one line: `report in: l0x, <status>, <branch @ commit>`.
