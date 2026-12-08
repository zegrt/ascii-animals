# pf1: fixes that change no pixels, and where our frame time goes

Branch `perf-pf1` from lean-final @ 2f74775. Status: done. Brief: `briefs/pf1.md`.

## 1. Covered before the first frame (`OceanDirector`)

**Cause.** `OceanScreen` runs its link while `visible || !presented`, so a display draws its first frame whatever the
occlusion says. An occlusion notice before that frame is applied while the exception still holds (the link keeps
running). Then `OceanDirector.firstFrame` called `markPresented()` and nothing applied the mode again, so the display
drew at full rate until some unrelated event. A window born covered may get no notice at all, and `visible` started as
an assumed `true`.

**Fix.** The rule lives in a small OceanKit value, `ScreenSight`, which `OceanScreen` now uses. At the first frame,
`markPresented()` reads the window's occlusion again and returns true when the display is unseen; `firstFrame` then
pauses that display alone and sets the aggregate (the desk pauses only if no display is left seen). A display that
is visible at its first frame changes nothing. (Fix round: 71c12ab called `visibilityChanged()` here instead.)

**Check.** `screenCoveredBeforeFirstFrame` (PolicyChecks) drives `ScreenSight` with `PowerPolicy` and `HeldFrame` as the
director does. It covers: covered by a notice, born covered with no notice, two displays with one covered, locked and
covered, and then shown again. With the old rule (no re-read, no re-apply), it fails:
"covered before its first frame: still drawing after it (live(fps: 30))". **Limit:** no rig hosts `OceanDirector`
itself, because OceanChecks can't import the app and the golden timelines only restate it. The one wiring line
(`if s.markPresented() { visibilityChanged() }`) and real AppKit occlusion need the manager's live test with the
director.

## 2. Waste that changes no pixels

- The scheduled handler is attached only while the screen has not presented, not to every frame.
- `CellPainter` gains `fillsGround` and `drawsOverlay`; only `MeadowSim` declares them (true, false). For the Meadow,
  the renderer skips the ground clear, because the blit copies the whole cached ground in. It also clears the overlay
  only while it holds something, and uploads it to each ring slot only until that slot holds the empty overlay.
  `canvasSkipsUnusedClearAndOverlay` runs a Meadow-like and a Web-like painter on one viewport through every ring
  slot. Every frame is byte-equal to a fresh viewport's. It fails at frame 7 if the overlay clear or upload is skipped
  wrongly, and at frame 4 if the ground clear is skipped for every painter.
- Tolerance on the SystemSignals 30 s reconcile timer (5 s) and the hourly update timer (60 s).
- `framesByDisplay` kept.

## 3. Where our frame time goes (offscreen, `OceanTool bench --desk`, 30 fps, two-screen desk)

CPU per second comes from the bench. The shares come from `sample` on the main thread, about 400–630 samples per
habitat, so allow ±3 points. Sample shares are wall time, so they include waiting.

| Habitat | Simulation | Drawing (CPU) | Inside drawing |
|---|---|---|---|
| Ocean | 13.2 ms/s (82%) | 2.0 ms/s | GPU wait on the 3-frame ring 40%, Metal encode and commit 34%, pack 22%, upload 1% |
| Web | 9.3 ms/s (61%) | 7.5 ms/s | painting cells 87%, uploads 6%, Metal 3%, clear 1% |
| Meadow | 0.6 ms/s (5%) | 11.2 ms/s | painting 91% (butterflies and shadows 49%, blit 16%, flowers 11%, grass 9%, air 6%), uploads 4%, Metal 4% |

In the Ocean, the ring wait appears only because the bench issues frames back to back: the GPU passes outlast the
CPU encode. At a paced 30 fps the wait should not occur. GPU time per frame was not measured, because xctrace and
Instruments are not installed here (Command Line Tools only).

**Only a live run can show:** `nextDrawable` blocking on the main thread, present and vsync timing, presented against
dropped frames, the display link's own cost, and WindowServer's composite. The session showed the composite is the
bulk of the cost (+1.3 to +5.2 WindowServer points against our ~5%).

## Proof

- **`Tools/golden.sh full`:** every group, the 34 snapshots and `timelines.txt` are byte-identical to the same run
  at 2f74775 (all 18 manifests compared with `cmp`). Against the recorded manifests, both runs report the same Meadow
  differences that lm's report lists (approved, not re-recorded). Nothing was recorded.
- **`swift build`:** passes.
- **OceanChecks:** 324 passed with the GPU (322 at baseline) and 300 with `OCEAN_SKIP_GPU=1` (299). The added checks
  are the two above.
- **`ENERGY_DRY=1 Tools/energy.sh selftest`:** 0 failed.
- **Swift 6.3.3 rules:** typed literals and SIMD, and named check functions.
- **Bench CPU before and after** (median of 3 interleaved runs, total ms/s at 30 / 15 fps):

  | Habitat | 30 fps | 15 fps |
  |---|---|---|
  | Ocean | 15.21 → 15.22 | 14.57 → 14.19 |
  | Web | 16.92 → 16.91 | 12.98 → 13.05 |
  | Meadow | 12.02 → 11.81 | 7.18 → 7.09 |

  The Meadow is down 0.2 ms/s (about 1.7%) in every run. Ocean and Web are within noise; their savings (the
  scheduled handler, the timers) are app-side and outside the bench.

## Fix round (review-pf1 @ 5d357f4)

- **Finding 1, the visible display's still drawn twice.** Reproduced in the check's director model with 71c12ab's
  action: "Low Power still: stills drawn [2, 1], want one each". `firstFrame` now pauses only the covered display
  and sets the aggregate; `coveredFirstFrameLeavesOtherStills` (Low Power still and Reduce Motion, two displays) draws
  one still each.
- **Noticed 1, a display attached to an all-covered desk stays paused.** This is not caused by pf1: 2f74775 also
  kept the old aggregate in `screensChanged`, and the new screen's notice can arrive before it is in `screens`. A user
  would see a black new display until the next notice, so it is fixed. `screensChanged` sets the aggregate from the
  screens it laid out before choosing the mode. A desk left with only covered screens after a detach now pauses too.
  `attachToCoveredDeskDraws` fails with the old aggregate ("attached display: paused, runs false").
- Same limit as above: the checks model the director, because the app can't be hosted.
- **Checks:** `swift build`; OceanChecks 326 with the GPU, 302 with `OCEAN_SKIP_GPU=1`; energy selftest 0 failed;
  `golden.sh full` byte-identical to a fresh 2f74775 run (all 18 manifests, 34 snapshots, timelines).

## Re-check: the covered launch that never drew (live run at f23e782)

No path found where a visible display stays paused; no app code changed.
1. **f23e782, a display covered at launch** draws one frame and then pauses. If the notice arrives while the window
   is being made, before the screen is in `screens`, it pauses the desk. `screensChanged` then sets the aggregate
   again, with the new screen counted as seen until its first frame, so the mode goes live. It draws one frame,
   then `firstFrame` re-reads the occlusion and pauses.
2. **When its window later shows,** the occlusion notice sets it visible. `visibilityChanged` then goes live and its
   link runs.
3. **At 2f74775,** the notice during construction left the aggregate false and nothing recomputed it, so a covered
   launch stayed paused with no first frame. That matches the earlier covered-launch reading. The next notice, when
   the desktop showed, counted the screen as seen and went live.

`attachToCoveredDeskDraws` now replays this launch: a notice while the window is made, the first frame, then the
desktop shown. With 2f74775's layout it fails ("covered launch: no first frame (paused)").

**What the live run most likely shows:** the display was off. The power log records "Display is turned off" at
16:49:24 local and no "turned on" before the run (17:06–17:07). The run's WindowServer mean was 1.29%, matching the
covered baseline (1.31%). A shown desktop costs about 34% on this Mac, so the 30 s with apps hidden never showed
it. `paused` from the first reading, with no frame and 13 MB, fits a lock or saver input (they pause before any
frame), not visibility. With visibility alone, f23e782 would have drawn one frame. The reading does not log which
input paused it.

**Checks:** OceanChecks 326 with the GPU and 302 with `OCEAN_SKIP_GPU=1`; energy selftest 0 failed; `swift build`.
Golden: only OceanChecks changed since f23e782, so the earlier run that matched 2f74775 still stands.

## Noticed

- `OceanDirector.framesDrawn` is written every frame and never read.
- The app was never launched. The fix in item 1 is offscreen-proven only.
