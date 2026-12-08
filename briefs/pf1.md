# Brief pf1: performance fixes that change no pixels, and where our frame time goes

Size: Content. Branch `perf-pf1` made from lean-final @ 2f74775. Worktree: given in the dispatch message.
Why: the director, 2026-12-08, after the measured session (WORKBOARD.md step 4, session results): "wat is the
fixes?", then "ok" to the manager's three items. Plan: `docs/plans/2026-11-27-performance-plan.md` ("What saves the
most without touching the motion"; "Proposed order" 4).

## Do
1. **Covered before the first frame.** A display that is covered (occluded, or the screen locked or asleep) before
   its first frame is presented must pause like one covered later, and draw again when it becomes visible. Today
   `OceanDirector`'s first-frame path can leave such a display drawing at full rate. Find the real cause in the
   code (the occlusion notice arriving before `presented`, or the state it sets being overwritten) and fix that.
   Name `OceanDirector` in the report (the sprint plan's proof item 2).
2. **Waste that changes no pixels:**
   - attach the scheduled handler only to the first frame of a screen, not every frame;
   - the Meadow skips the Ocean's ground clear and overlay upload it never uses;
   - a repeating timer without tolerance gets one where a late fire changes nothing a user sees.
   Keep `framesByDisplay`: the energy readings use it.
3. **Where our own frame time goes.** Profile the frame path offscreen (`OceanTool bench --desk` for each habitat,
   with `sample` or Instruments' Time Profiler on OceanTool): simulation, painting cells, encoding, the GPU wait.
   Give the top costs per habitat in a small table. Say what only a live run can show (presenting to the screen,
   WindowServer); the manager runs that with the director.

## Proof
- `Tools/golden.sh full` identical in every group, snapshots included: nothing here changes a pixel.
- `swift build`; OceanChecks with the GPU and with `OCEAN_SKIP_GPU=1`; `ENERGY_DRY=1 Tools/energy.sh selftest`;
  CI's Swift 6.3.3 rules.
- Item 1: a check that a screen covered before its first frame ends up paused and draws again when shown, using the
  hosted rigs if they can express it; show it fails on the old code. If no rig can, say so; the manager tests it
  live with the director.
- `OceanTool bench --desk` CPU before and after for each habitat.
- Report `reports/pf1.md`, one page.

## Review
One blind Codex review. Only findings a user would hit go to the one fix round; the rest are noted for 3.1.1.

End with `report in: pf1, <status>, <branch @ commit>` to the manager. Write no summary.
