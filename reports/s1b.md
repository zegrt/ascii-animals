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

## Fix round

Review `review-s1b` @ 30e516e, routes on main's board: finding 1 fix, 2 fix (drop the late read-back), 3 note (no
change). Status: done with concerns (B5, below).

- **1, a restore before a still lands.** The keeper keeps each still set that didn't read back at once
  (`unlanded`, per display; cleared when a set reads back and by every restore). `restoreAll` (quit, matching off,
  uninstall) treats such a display as one to restore: if it reads the person's picture that still covers, it sets
  that picture again over the pending set and reads it back in the same ~1 s loop as the others. It never sets over
  any other picture of the person's own. No new waits: one shared bound as before.
- **2, the late read-back is gone.** `put` logs "not landed yet" and returns; no async work after a set, so nothing
  logs after uninstall began. `DesktopImages.later` is removed (nothing else used it). The fake's own `later`,
  `deferred` and `runLater` stay (B5 uses them).

New checks (each fails on eba78e6, all variants):
- B6 `wallpaperRestoreCoversStillNotLandedYet`: the reviewer's repro. Still r1 on Space 0, Space 1 in view, its
  set lands after 0.3 s; restore before it lands (quit, matching off, uninstall), then the fake clock passes 1 s.
  On eba78e6: "quit / matching off / uninstall: the still landed after the restore: Space 1 shows S-…-A.png".
  Now: Space 1 shows the original; the restore waited within 1 s.
- B7 `wallpaperStillSetReadsNothingBackLater`: after a late-landing set (and after `beginUninstall()`), no later
  work is asked and nothing is logged. On eba78e6: "1 later read-backs asked, logged after the set: still on S
  (first still) reads back a second later" (both).

`swift build -c release`: Build complete. `swift run -c release OceanChecks`: 345 passed, 1 failed:
`FAIL wallpaperStillSetNeverWaitsForLanding: no later read-back asked (0)`.

### Noticed (fix round)

- **B5 contradicts the option now chosen.** B5 asserts a later read-back is asked and logs "reads back" after
  `runLater`; the brief's other option (drop it) is now the route, so B5 fails on that line. Not edited. Its intent
  still holds and its earlier lines pass: a set never waits (0 pauses) and a late landing isn't logged as another
  picture. The manager decides whether B5's last part is retired.
- The fix assumes macOS applies two sets to the same display in call order (the restore, called later, wins over
  the still still landing). The fake does; not verifiable without the real API.
- If the person swipes between the still's set and a restore, the Space in view may show another own picture: the
  restore then leaves it (finding 3's limit: no Space identity in public reads).

## Double check fix (the director: "Fix crop first", 2026-12-10)

Double check finding 1: a restore over a still set but not read back compared only the photo, so a Space showing the
same photo with another crop got the first Space's crop. Fixed by the manager: `WallpaperMemory.sameLook` (same file,
no known difference in scaling, clipping or fill colour) guards that set. New check B8
`wallpaperRestoreKeepsAnotherSpacesCrop` fails on a801cda and passes now. `swift run -c release OceanChecks`: 347
passed, 0 failed. Findings 2 to 4: noted on the board, not fixed.

Recheck of that fix (Codex): a read caught mid-landing (the photo read before the still landed, its options after;
the two are read apart) has our still's options, so the crop guard skipped the restore and the still stayed up. Fixed
by the manager: a read with our still's options over the person's photo counts as mid-landing and gets the person's
picture back. New check B9 `wallpaperRestoreCoversTornReadMidLanding` (fake `tornRead`) fails on a4d8538 in all
three paths (quit, matching off, uninstall) and passes now: 348 passed, 0 failed. Left as limits: another Space whose
same photo has exactly our still's options (fill screen, black fill) still gets the first Space's crop; an option
macOS doesn't report counts as no difference.
