# Report s1b: the Space you're on always matches; restores read back after macOS lands them

Status: done
Brief: `briefs/s1b.md` on main. Branch `s1b`, made from `spaces-s1` @ 9a24724 (spaces-s1 is checked out elsewhere;
the manager moves it).
Commits: 081d1ca (code and the new checks), then this report.

This run resumed an earlier one that stopped on an API error with uncommitted changes. Kept: the fake's delayed
landing and fake time, `DesktopImages.pause`/`later`, the restore's read-back loop, the still set's later read-back.
Changed: the Space-change wiring moved into a small rule in OceanKit so a check can prove it; the checks were missing
and are added.

## What changed

- **Space change refresh.** `WallpaperEvent` (OceanKit, `WallpaperMemory.swift`): `.spaceChanged` and `.wake` both
  reconcile, as before; `.spaceChanged` with matching on also refreshes with a 0.5 s debounce (`scheduleApply` cancels
  the pending one, so a burst of swipes is one refresh). `main.swift` routes both notifications through
  `AppDelegate.wallpaperEvent`. The refresh is s1's own: same recipe showing = nothing; our other file holds the
  recipe = set it, no render; else render. Wake and the matching-off reconcile are unchanged.
- **Read-back after landing.** `restoreAll` sets every display first, then reads them back together every 0.05 s for
  up to `WallpaperKeeper.landingWait` (1 s) in all, before counting a display as not restored. Nothing to restore:
  no wait. A still's set never waits: if it doesn't read back at once it logs "not landed yet" and reads again 1 s
  later through `DesktopImages.later` (main queue, async), for the log only; nothing depends on it.
- `DesktopImages.pause` (default `Thread.sleep`, restores only) and `later` (default `DispatchQueue.main.asyncAfter`).
- Checks' fake: `landsAfterReads` / `landsAfterSeconds` per display, fake time (`pause` waits nothing), `runLater`.

## Checks

`swift build -c release`: Build complete. `swift run -c release OceanChecks`: 344 passed, 0 failed (339 before + 5).
No existing check edited. No check waits in real time (the fake's clock).

New checks, each failing with the behaviour reverted (Space change refreshes nothing; `landingWait` 0, i.e. one
read; a set's late read logged at once as "another picture"): 340 passed, 4 failed, then 341 passed, 3 failed after
tightening B4's bound to a literal ~1 s:

- B1 `wallpaperSpaceChangeShowsCurrentRecipeWithoutRender`: back onto a Space showing our older still, our file with
  the current recipe goes up, one set, no render; a wake refreshes nothing. Reverted: "refreshed false, 0 sets".
- B2 `wallpaperSpaceChangeOntoCurrentDoesNothing`: onto a Space showing the current recipe: no render, set, log line or
  memory change; matching off refreshes nothing and the still comes down. Reverted: "didn't refresh".
- B3 `wallpaperRestoreLandingLateCountsAsRestored`: two displays landing after 0.3 s (and after 4 reads) both count as
  restored, within 1 s in all. Reverted: "restored [], failed [S, T]".
- B4 `wallpaperRestoreNeverLandingCountsAsNotRestored`: never lands: not restored, after 0.9-1.05 s of reading back,
  logged; nothing to restore waits not at all. Reverted: "read back for 0.0 s".
- B5 `wallpaperStillSetNeverWaitsForLanding`: a late-landing set pauses nothing, isn't logged as another picture,
  reads back on the later pass; afterwards an unchanged scene does nothing. Reverted: "logged as another picture".

Not run: the app (forbidden by the brief). The live check is the manager's.

## Noticed

- With matching off, a Space change onto a Space showing a still now blocks the main thread up to ~1 s if the restore
  never lands (it was one read before). Only when a still shows there; a landed restore ends at the first matching
  read (~0.3 s on macOS).
- s1's known limit still holds: a hidden Space showing a reused A or B file whose recipe changed meanwhile matches the
  current recipe by name, so a Space change there does nothing while macOS may show its cached older picture.
