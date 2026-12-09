# Brief s1b: the Space you're on always matches; restores read back after macOS lands them

Size: Content
Board commit: the commit that adds this brief (main)
Branch: spaces-s1 (PR #20), from its tip 9a24724; commit on top of it

## Objective
Two things the live films on 2026-12-09 showed (`WORKBOARD.md`, "Next fix update"):
1. Mission Control shows a desktop that wasn't in view at a habitat change with the old habitat, even after the
   person visits it: s1 refreshes only on a scene change, never on a Space change. The rule now (the manager's step
   back, the director's "ok"): the Space you're on always shows the current still, public API only; desktops not
   visited since a change keep their old picture (a macOS limit, accepted). No private Spaces API.
2. macOS lands a wallpaper change about 0.3 s after the call. Every set and restore reads back at once, so the log
   says "reads back another picture" / "restored wallpaper did not read back" / "restore: 0 back, 2 not" on every
   quit although the picture does come back.

## Do
1. **Space change refresh.** When the active Space changes and matching is on, run s1's normal refresh for the Space
   in view (`refreshSystemWallpaper`, short debounce so a burst of swipes is one refresh). s1's rules already make
   it cheap: same recipe showing = nothing; our other file holds the recipe = set it, no render; else render. Keep
   the matching-off reconcile as it is. Wake keeps its current behaviour.
2. **Read-back after landing.** A restore (quit, matching off, uninstall) re-reads for up to about 1 s per display
   before it counts a display as not restored. A still's set never blocks the main thread while the app runs: its
   read-back for the log may come later (asynchronously) or be dropped; nothing may depend on it being immediate.
3. Everything else from s1 stays (recipes, A/B files, uninstall, the handover).

## Checks
With the fake `DesktopImages` (add a delayed-landing mode: a set shows on read only after N reads or a delay):
a Space change onto a Space showing our older still sets the file with the current recipe with no render; a Space
change onto a Space already showing the current recipe does nothing; a restore that lands late counts as restored;
one that never lands still counts as not restored; no check needs a real wait longer than about 1 s. Every existing
check passes unchanged (never edit an existing check to pass). `swift build -c release`,
`swift run -c release OceanChecks`.

## Rules
Do NOT launch the app, set the real desktop picture, touch ~/Applications, the app's real defaults, or macOS's
wallpaper store or cache. Checks only. CI Swift 6.3.3: type long check expressions. No local folder paths in commits
or files.

## Output and done when
Commits on `spaces-s1`, `reports/s1b.md` (what changed, check output, anything noticed), committed. End with
`report in: s1b, <status>, <where>`.

## Files
`Sources/ASCIIAnimals/main.swift` (the Space-change call), `Sources/ASCIIAnimals/SystemWallpaper.swift`,
`Sources/OceanKit/Domain/WallpaperMemory.swift`, `Sources/OceanChecks/WallpaperChecks.swift` (new checks and the
fake's delayed mode only), `reports/s1b.md`.
