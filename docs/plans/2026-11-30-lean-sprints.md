# Lean: the sprints

Plan: `docs/plans/2026-11-30-lean-plan.md`. The director (2026-11-30): calls 1–5 "ok", and "just build the detailed
plan and sprints for now not go for editing and working". Status: ready to dispatch; nothing starts without the
director's go, one sprint at a time.

Evidence the briefs build on: `lean-l0:reports/l0.md` (per-file budgets, the check list, the frame matrix, the
constants test), `review-l0r:reviews/l0r.md` (gates), `lean-l0x:reports/l0x.md` (hot loops, stripping),
`review-d1a/b/c:reviews/d1*.md` (line-level cuts).

## Step back, 2026-12-08

After sprints 1–3 (~34.9k → ~32.8k, −6%) the director said "take a step back". The manager's findings: byte-identical
frames (the manager's rule, not the director's) stopped the Meadow at 5,540 lines; fix rounds hardened things no user
hits, against the rule in force; the proof tools grew; the performance work waits. The director's "ok" to the
recommendation: keep sprints 1–3; drop sprints 4 and 5 (their trims fold into the performance work); one last sprint,
the Meadow judged by eye (`briefs/lm.md`, films and a stats table, review findings fixed only if a user would hit
them); then the performance work. Sprint 6's small items (the release.yml pin, the reference scripts to a tag, the
ledger) become a Small task for the manager.

## The six sprints (as first planned; 4–6 superseded above)

| # | Sprint | Brief | Branch (made from) | Lines now → budget | Director checkpoint |
|---|---|---|---|---|---|
| 1 | Golden frames, timelines, CI pin | `briefs/l1.md` | lean-l1 (perf-e1 @ 706d418) | +~300 (tools, checks) | the baseline manifests |
| 2 | Meadow pilot | `briefs/l2.md` | lean-l2 (l1's approved tip) | Meadow 6,672 → 4,600 (fallback 5,250); its checks 3,110 → ~1,170 | **films, before sprint 3** |
| 3 | The card and the welcome | `briefs/l3.md` | lean-l3 | App 7,125 → ~6,300 | card, welcome and Settings snapshots |
| 4 | Engine, Ocean, Web | `briefs/l4.md` | lean-l4 | Web, Render 5,069 → 4,990; Ocean world 667 → ~650; hot loops; stripped binary | none (frames identical) |
| 5 | Updates, wallpaper, settings | `briefs/l5.md` | lean-l5 | Domain 4,336 → ~3,950; their checks 2,082 → ~1,355 | none |
| 6 | The rest, and the ledger | `briefs/l6.md` | lean-l6 | everything to budget: ~27.4k (~26.9k with the reference scripts tagged) | **films of all three habitats; the final ledger** |

Each sprint: one builder (Claude Opus 5.5, high), one blind Codex review (medium), one fix round (the rules in force).
The next sprint starts from the previous one's approved tip. At the end, `meadow-3.1` moves to lean-l6's tip with the
director's approval, and draft PR #10 follows it.

Deferred, not in these sprints (each waits on something live):
- `energy.sh` to ~750 lines, AppIdentity's preview and built-in-only flags, the frame meter in `main.swift`: after
  the performance session's before/after (call 4).
- PointerTrace and PointerRouter's trace counters: after the banner re-test with the director.

e1 (perf-e1, the measuring flags) was never reviewed. Sprint 1's review covers its diff too
(`origin/meadow-3.1...706d418`), so it needs no separate step.

## What every brief shares

**The lean rules** (the plan): no setting nobody changes; no test or measuring code in the shipped app; comments say
why, once (one pointer per file to its reference, no task or round names, no `html:N`); checks guard what can hurt a
user; budgets are targets, and a builder who can't meet one reports why instead of padding.

**The proof, every sprint:**
1. `Tools/golden.sh full` reproduces the baseline manifests byte for byte on this Mac (PNG and CPU digests), and
   `Tools/golden.sh quick` while working.
2. Timelines (sprint 1's trace checks) unchanged. They restate `OceanDirector`'s rules on OceanKit's parts rather
   than run it (review-l1 finding 1), so no check of the director's own behaviour (the policy, pointer and hosted
   checks) goes or merges on the strength of the timelines; a sprint that touches `OceanDirector` names it.
3. `swift build`, `swift run -c release OceanChecks` all pass, GPU included; CI green on Swift 6.3.3.
4. **Checks that go or merge:** list each one with its replacement. For each replacement, break the code on purpose
   (a scratch commit, never kept) and show the new check fails where the old one did. A check is never edited or
   removed to make a failing build pass.
5. A one-page report with the line ledger: each touched file, before → after, against its budget.

**Never:** launch the app, a test copy or the bare binary without a `--snapshot-*` flag; run `Tools/energy.sh` in a
live mode; touch `~/Applications`, the owner's apps or defaults; put anything on the owner's display; push. CI's
Swift 6.3.3: give literals and SIMD maths explicit types; long check closures become named local functions.

**Review (Codex):** reads the brief and the diff (`git diff <base>...<tip> -- . ':(exclude)reports/'`), not the
report. Reruns `golden.sh full` and the checks in a detached worktree at the tip, tries to make a removed check's
harm slip through, and checks the ledger. Findings go to the manager.

## Time

Roughly: sprint 1 half a day, sprint 2 a day, sprints 3–6 half a day each, plus a review and fix round per sprint
and the two director checkpoints. About four to five working days in all; 3.1 waits for it.
