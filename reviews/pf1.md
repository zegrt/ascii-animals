# Review pf1

Brief: [pf1](../briefs/pf1.md)

Reviewed commit: 71c12ab14741b36b32f29863df8d31018b703506

Risk: Desktop visibility and first-frame scheduling, Meadow pixel parity, timer tolerance.

## Findings

1. **P2 · The visible Ocean jumps after its first still on a two-display desk.** Start with Low Power still or Reduce Motion, one display visible and the other covered before its first frame. Let the visible display draw, then deliver the covered display's first-frame callback. [OceanDirector](../Sources/ASCIIAnimals/OceanDirector.swift#L136) calls `visibilityChanged()`, which reapplies `.still` to every screen and queues another frame on the visible one. In an offscreen replay of the director methods with separate scenes and real Metal output, base drew once. The reviewed commit drew twice under both settings. The visible Ocean advanced from about 4 s to 8 s, the first shark's snout moved 93 points, and the frame hash changed from `6d90719b72fb` to `0ec718e63a56`. Small fix in the covered-first-frame path.

## Checks

- Traced launch, hot-plug, wake, unlock, both still modes, habitat switches, welcome and card. A covered display pauses after its first frame and resumes on a visible occlusion notice. Lock and sleep take precedence, and the welcome and card previews have their own visibility policy. Replayed covered launch, unlock, wake, and exposure offscreen with AppKit stand-ins.
- `Tools/golden.sh full` at the reviewed commit and base `2f74775` produced byte-identical manifests for all eight groups (17,677 frames), 34 app snapshots, and the timelines. Both runs reported the same Meadow differences against the recorded fixtures.
- `swift build` passed. `OceanChecks` passed with Metal (324) and with `OCEAN_SKIP_GPU=1` (300). `ENERGY_DRY=1 Tools/energy.sh selftest` reported zero failures. Reviewed the new typed literals and closures against CI's Swift 6.3.3 constraint. This Mac has Swift 6.4.
- Mutations failed as expected. Removing the first-frame visibility reapply request failed `screenCoveredBeforeFirstFrame`. Leaving stale ground or overlay in a ring slot failed the canvas check on frames 4 and 7 respectively. In the offscreen handler replay, restoring the old registration installed a handler on a frame after the first-frame callback.
- The system timer's 5 s tolerance applies to session recovery after a missed notice. The update timer's 60 s tolerance applies to the hourly background tick. The notification paths and initial update delay are unaffected.

## Noticed

- A hot-plug replay from an all-covered desk left the new visible link paused when its only visibility callback arrived during window construction. `screensChanged()` uses the previous aggregate until a later notice. A subsequent notice restores drawing. Live AppKit delivery order was outside this review.
- Multiple frames submitted before the main queue handles the first-frame callback can still register a handler each. The checks exercise `ScreenSight` and canvas output. Reinstating the unnecessary clear and uploads passed the canvas check.
