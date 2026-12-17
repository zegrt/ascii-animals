# ASCII Animals work board

## Beach

[Crab retreats](briefs/beach3g.md) first pass on `beach3g` at `ab4073e`.
Four matched runs showed 18 flights before and 5 after. Both clips checked.
The stepped seed 7 high run stalled offscreen after 62 s. Manager reproduced
TUMBLE to REST at 62.93 s, 9 cm beyond the edge, bypassing AWAY. Base also
stalled. [Offscreen recovery](briefs/beach3g.md#correction-1--return-after-a-tumble)
in progress with Codex gpt-6.3-astra from ab4073e. No exploration change.

Before the app port, the director wants a visual pass on the crab. "it looks
like a jumble of shapes". Review the silhouette and separation of shell,
claws and legs at wallpaper size after the recovery fix.

[Code cleanup](briefs/beach3f.md) is
complete on `beach3f` at `6dbd9b5`. All 40 comparisons against fbda640 matched
with fallback fonts. A 12-second live crossing sample averaged 60 fps.

The working sketch is on `beach3f` at `6dbd9b5`. The director liked the open water
reflections. The beach remains separate from the released app. No merge requested.

- [Run the sketch and check the baseline](handoffs/manager.md)
- [Beach concept](docs/plans/2026-12-11-black-beach.md) and [manta visits](docs/plans/2026-12-15-manta-visits.md)
- [Latest brief](briefs/beach3f.md) and [test report](https://github.com/zegrt/ascii-animals/blob/6dbd9b5e289c650aeee35bae71d82fbfa062c871/reports/beach3f.md)

### Still open

- The crab fled or tumbled during 62 of 73 wave cycles in one unattended run.
  The retreat planner chooses a diagonal before clipping the inland target.
  Wave freezes lead straight to flight. Wandering begins only on return from
  offscreen. Exploration remains on hold.
- The ten-minute test preceded the reflection change. Only short live checks
  cover the latest shader. The earlier drainage build slowed under load.
- Fish, the manta shadow and the native port are parked.

## App follow-up

- If pause sticks after unlock again, check the lock log.
- Check the status of the 3.2 grid preference and existing installs before resuming.
- The [release backlog](docs/history/2026-12-16-workboard.md#311-from-the-history-file)
  includes deferred checks. [Open findings](docs/history/2026-12-16-workboard.md#noticed-still-open)
  cover the allocation tracker and Meadow fixture references.

## History

[Through 25 November](docs/history/3.1-workboard.md) · [Through 16 December](docs/history/2026-12-16-workboard.md)

## Team

Read the agent-team skill first. Only the manager edits this board.
Manager contact in T3 is `mcp:52ef3c0f-087f-4974-87a3-71967eddb2dd`.

## Where files go

| File | Branch | Written by |
|---|---|---|
| WORKBOARD.md, briefs/<id>.md, everything merged | main | manager only |
| the work, reports/<id>.md (one page at most) | the task's branch | its builder |
| reviews/<id>.md | review-<id>, made from main | its reviewer |

Released app: `v3.1.2` at `9b7a7fe`.

## Roles

| Role | Who | Where |
|---|---|---|
| Director | the owner | the owner's Mac |
| Manager | ASCII Animals manager | the main T3 thread for this project |
| Builder | one agent per task | its own worktree |
| Reviewer | one Codex agent (medium) per review | its own worktree |

## Project rules

- Meadow 3.1 plans: `docs/plans/2026-11-19-meadow-3.1-plan.md` as cut back by `docs/plans/2026-11-20-meadow-port-plan.md`
  and `docs/plans/2026-11-25-cut-the-creep.md`.
- Only the manager pushes, after the private-string scan (the pattern is kept outside the repo). Builders and
  reviewers commit only.
- Safety on the owner's Mac: never launch the app without `ASCII_ANIMALS_NO_HANDOVER=1`; never run the bare binary
  without a `--snapshot-*` flag; never touch `~/Applications` or the app's real defaults domain (only
  `Tools/energy.sh` or the test copy's domain, only with the director); never run the old Sharks uninstaller; no live
  desktop runs and nothing on the owner's display without the director; a test copy never changes the real wallpaper
  (matching off) and never downloads or installs a real update; a test must never raise a real destructive dialog.
- CI's Swift is 6.3.3: give literals and SIMD maths explicit types; long check closures become named local functions.
- Commits use the repo's author identity and end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`
  (Codex reviewers: `Co-Authored-By: Codex <noreply@openai.com>`).
- Plan and prep is not a go. Nothing starts without the director's go.
- Live checks with the director only when unavoidable and a minute or two, never 10-minute sessions (the director,
  2026-12-09: "keep it minium from no won not 10 min ones"). Test builds launch through a launchd job, never the
  manager's shell.
- In force from 2026-11-25 (the director: "ok to all three"): one review and one fix round per task. A re-check
  only for a crash, data loss, a privacy leak or a broken habitat. A finding is fixed in 3.1 only if a user would hit
  it in normal use; the rest goes to 3.1.1. The board holds only what's pending.
