Archived 16 December 2026. See the [live board](../../WORKBOARD.md) for current work.

Team rules: the agent-team skill; read it first.

# ASCII Animals: work board

<!-- Only the manager edits this file. Basis: the director, 9 Nov 2026. History up to 2026-11-25 (Corrections,
Decisions, Review routing, the full task ledger): docs/history/3.1-workboard.md. -->

## Where files go

| File | Branch | Written by |
|---|---|---|
| WORKBOARD.md, briefs/<id>.md, everything merged | main | manager only |
| the work, reports/<id>.md (one page at most) | the task's branch | its builder |
| reviews/<id>.md | review-<id>, made from main | its reviewer |

Last approved state: tag `v3.0.1`.

## Roles

| Role | Who | Where |
|---|---|---|
| Director | the owner | the owner's Mac |
| Manager | Claude (Opus) | the main T3 thread for this project |
| Builder | one Claude agent per task, one at a time | its own worktree |
| Reviewer | one Codex agent (medium) per review | its own worktree |

## Project rules

- The plan: `docs/plans/2026-11-19-meadow-3.1-plan.md` as cut back by `docs/plans/2026-11-20-meadow-port-plan.md`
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

## 3.1 candidate

| Part | Branch @ SHA | State |
|---|---|---|
| Meadow, card, welcome, energy (t11 stack) | meadow-t11 @ 20cdb3c | approved (review-t11-r3 @ b03d17f); live card look at the join |
| Pointer input (r1b) | meadow-r1b @ afa861f | approved (review-r1b-r2 @ d158c7c); banner re-test passed 2026-12-08 |
| Updates, settings, diagnostics (r3) | meadow-r3 @ 655e787 | approved 2026-11-27 (privacy re-check review-r3-r3 @ 8ade43f; 314 checks, selftest 0 failed). The log starts fresh on a format change, not every version (the director: "ok go", 2026-11-27) |
| Wallpaper recovery (r2) | meadow-r2 @ 7d9c8d8 | approved 2026-11-27 (re-check review-r2-r4 @ d5340ef; 301 checks, selftest 0 failed) |

## Next, in order

All four parts approved 2026-11-27. Go for the join: the director's "ok", 2026-11-27.
3. The join: `meadow-3.1` @ 0dfbb9a: approved b763f6a (review-join @ 2f93435) plus the copy (0dfbb9a: the director's
   /unslop, its uninstall lines dropped for r2's sentence; the card, battery and uninstall wording, the director's
   "ok", 2026-11-27); 354 checks, selftest 0 failed; draft PR #10.
4. Performance before 3.1 ships (the director, 2026-11-27: "before we push 3.1 we need to massively improve
   performance and reduce cost without sacrificing the motion and quality and fidelity"; then "research and think
   and plan and getback to me"). Plan: `docs/plans/2026-11-27-performance-plan.md`. The director, 2026-11-30: "ok
   dbblchek and do only step 1". The double check added a 25 fps launch flag and a quarter-area flag for the test copy.
   - e1, the measuring tools (`briefs/e1.md`): built, perf-e1 @ 706d418 (355 checks, energy selftest 0 failed,
     rerun by the manager); test copy built, not opened. Held until the distill (step 4a) is done.
4a. Distill, debloat, deslop, before the performance work (the director, 2026-11-30: "ok go file by file be thorough
   do this before performance stuff"). Code: perf-e1 @ 706d418.
   - d1, a file-by-file audit (`briefs/d1.md`), three Codex auditors: d1a the Meadow, d1b the engine, Ocean and Web,
     d1c the app. Reviewed: review-d1a @ 2d8b339, review-d1b @ 430aa76, review-d1c @ a549d81. Identical cuts total
     about 525-625 lines of ~40k (each auditor proved a sample byte-identical, 355 checks); plus a duplicate 588-line
     fixture and an optional move of ~390 card-probe lines out of the app.
   - The director wanted more ("this is now what i was expecting"; "ours has to be a lean mean professionall
     machine"; "think plan and prep properly first"). Step 0 done: l0 budgets (lean-l0 @ dc274dd), l0r blind review
     (review-l0r @ 60e2d9b), l0x language measured (lean-l0x @ 028572f; Swift stays). Revised plan:
     `docs/plans/2026-11-30-lean-plan.md` (~35.3k → ~27.4k, golden frames + CPU digests + timelines, CI on 6.3.3).
     The director, 2026-11-30: calls 1–5 "ok", and "just build the detailed plan and sprints for now not go for
     editing and working". Sprints: `docs/plans/2026-11-30-lean-sprints.md`, briefs `briefs/l1.md`–`l6.md`
     (golden frames; Meadow pilot; card and welcome; engine, Ocean, Web; updates, wallpaper, settings; the rest and
     the ledger). The director, 2026-12-07: "go" (sprint 1).
   - l1, golden frames, timelines, CI pin (`briefs/l1.md`): built, lean-l1 @ 7550afe (done with concerns: +896 lines of
     tools and checks against ~+300, no app code; 486 cases, 16,777 frames, full 235 s, identical three times; 357
     checks, selftest 0 failed; CI on 6.3.3 not yet seen). Held 2026-12-07 for the director's render, resumed
     2026-12-08. Reviewed: review-l1 @ 097f26e (also e1). Routes, the manager 2026-12-08:
     1 timelines restate OceanDirector (pass with its live pointer path cut): known limit; rule added to the sprint
       plan's proof item 2 (no director check goes on the timelines' word). 2 energy.sh `rate_ok` accepts half rate
       for a 60 fps run (e1): fix round, with parser fixtures. 3 quick passes with a group missing: fix round, pin
       per-group frame keys. 4 Calm covered at one size, dark, one seed: fix round, add l0's Calm cases.
     Fix round: the l1 builder. CI on 6.3.3 not seen (the runner is macOS 26.7.2, the baseline 26.6.2); the director:
     "decide yourself" (2026-12-08); the manager opened a draft PR (lean-l1 into perf-e1) only to run CI; never merged,
     closed after l1's CI result. PR #11 CI on 7550afe: green, Swift 6.3.3, goldenCPUDigestsMatch and
     goldenTimelinesMatch pass on the runner (334 passed); rerun after the fix round.
     Fix round: lean-l1 @ 3a6e42c (findings 2-4 fixed, each break shown; 489 cases, 17,677 frames; +930 lines; no
     manifest line changed, 900 added). Manager rerun at 3a6e42c: 357 checks with the GPU, `golden.sh quick` identical,
     selftest 0 failed. CI on PR #11 at 3a6e42c: green (Swift 6.3.3, golden checks
     pass, 334); PR #11 closed. Approved 2026-12-08 (the director: "dblchk and go"):
     lean-l1 @ 3a6e42c, review-l1 @ 097f26e; the manager's double check reran `golden.sh full` at 3a6e42c: identical,
     17,677 frames, 263 s.
   - l2, the Meadow pilot (`briefs/l2.md`, amended 734522a: l1's reference stays fixed): building, one Claude builder
     on `lean-l2` from lean-l1 @ 3a6e42c. Built: lean-l2 @ f39a14d (done with concerns: Meadow 6,672 → 5,517, over
     the 4,600 budget and the 5,250 fallback, reasons per file; golden full identical, golden manifests untouched; 382
     checks GPU, 359 without; 25 new checks each caught a break; sim 1.12 → 0.61 ms/s; `@exclusivity(unchecked)` on
     the sim's state; films in scratch). Not pushed yet: its report names scratch paths (fix round). Reviewed: review-l2 @ 136ebec (changes
     requested). Routes, the manager 2026-12-08, all to the fix round:
     1 the pointer re-entry guard (flush on a second leave) is caught only by the old meadowStirAcrossReentry: carry it
       into the compact checks. 2 the compact sketch replay misses flower geometry (leaf ×1.10 passes) and accepts
       null or missing wind rows: keep independent geometry coverage, validate row counts and finite values.
     3 live butterflies gained public setters: back to internal(set), privileged writes behind SPI.
     4 budget: take the concrete cuts named (MeadowPainter's duplicate cell pointers; FlowerPainter's REC check and
       uncalled recordShimmer fallback); the rest of the gap to 5,250 is reported, not padded.
     Also: carry forward input-rate parity, low-flight downwash, the spring/growth/feeding envelopes and the held
     frame's `kept` assertion; then delete the old Meadow checks and probe fixtures; drop scratch paths from the report.
     Thread note for the performance work: the sim's unchecked state is main-thread only today; moving a sim's step
     or paint to a worker would race pointer, relayout and settings writes.
     Fix round: lean-l2 @ 6b864dc (findings 1-4 fixed, each break shown; old Meadow checks deleted after their
     guards were carried forward; Meadow 5,540, 290 over the fallback, reasons per file; Meadow checks 3,110 → 1,704
     against ~1,170, the carried guards ~+350). Pushed; CI-only draft PR #12. Manager rerun at 6b864dc: golden full identical; 331 checks GPU, 308 without (old Meadow checks merged); selftest 0 failed. CI on PR #12 at 6b864dc: green (Swift 6.3.3); PR #12 closed. Approved 2026-12-08 (the director: "ok", to "approve sprint 2 and say go"):
     lean-l2 @ 6b864dc, review-l2 @ 136ebec.
   - l3, the card and the welcome (`briefs/l3.md`, amended: the snapshot group recorded alone at 6b864dc first; the
     rest of the reference fixed): building, one Claude builder on `lean-l3` from lean-l2 @ 6b864dc.
     Built: lean-l3 @ 1b2f717 (done with concerns: app 7,125 → 6,520, 220 over ~6,300, reasons per file; golden full
     and the new 34-case snapshot group identical; 326 checks GPU, 303 without; each merged check's break shown;
     OceanDirector untouched; live-session list in the report). Pushed; CI-only draft PR. CI on 1b2f717 green (Swift 6.3.3).
     Reviewed: review-l3 @ b7b28bf (changes requested). Routes, the manager 2026-12-08, all to the fix round:
     1 a malformed or retired snapshot option falls through to uninstall or normal startup: reject them before either
       branch. 2 (pre-existing) a snapshot run from an installed bundle reads that bundle's real defaults: transient
       defaults for every snapshot. 3 the welcome's menu-step words are unpinned (the step is skipped for its bobbing
       arrow): a check pins its copy. 4 nothing ties the preview's EnergyLog lines to energy.sh's parser: a
       producer-to-parser check outside the app. Budget: take the two small cuts; the rest of the gap is reported.
     Fix round: lean-l3 @ 89e83ce (findings 1-4 fixed, each break shown; malformed snapshot flags refused by
     `LaunchCommand.parse` before uninstall or startup; snapshots read no saved defaults; app 6,468, 168 over ~6,300;
     all reference files and the 34 snapshot hashes unchanged). Manager rerun at 89e83ce: golden full identical (and
     the 34 snapshots); 329 checks GPU, 306 without; selftest 0 failed. Approved 2026-12-08 with the step back
     (the director: "ok"), lean-l3 @ 89e83ce, review-l3 @ b7b28bf; CI on PR #13 at 89e83ce green (Swift 6.3.3); PR #13 closed.
   - Step back (the director, 2026-12-08: "take a step back", then "ok" to the recommendation): see
     `docs/plans/2026-11-30-lean-sprints.md` "Step back". Sprints 4 and 5 dropped; sprint 6's small items become a
     Small task for the manager.
   - lm, the Meadow judged by eye (`briefs/lm.md`): building, one Claude builder on `lean-lm` from lean-l3 @ 89e83ce.
     Then one Codex review (user-facing findings only to the fix round); then films for the director.
     Built: lean-lm @ f0d9274 (done with concerns: Meadow 5,540 → 5,210 against ≤4,600, its checks 1,704 → 1,245;
     CPU slightly down; the 60 s table matches before and after on four seeds; Ocean, Web and timelines identical,
     a few Meadow frames differ; 322 checks GPU, 299 without). Noticed: with the per-area count on (as the app runs),
     89e83ce fails two kept checks on some seeds (a leaver stuck off screen after a relayout; a gap corner crossed).
     CI on PR #14 green (Swift 6.3.3); PR #14 closed. Reviewed: review-lm @ aeb3361: no
     finding a user would hit, so no fix round; Ocean, Web and timelines identical; CPU down. Noticed, both already in
     89e83ce, for 3.1.1: after a relayout a leaving butterfly can stay off screen up to ~3 s before it returns; a
     flight chord under 4 pt can clip a gap's corner (both ends outside it). Approved 2026-12-08 (the director: "ok", to
     "approve the Meadow sprint and go to performance"): lean-lm @ f0d9274, review-lm @ aeb3361. Totals at f0d9274: app 6,468, OceanKit 14,718, checks 7,502, OceanTool 665, Golden 859,
     Tools 1,810 (32,022, from 34,936 at 706d418, −8%).
   - Sprint 6's small items (Small, the manager): lean-final @ 84e5a6c from lean-lm: the Web reference scripts moved
     to the tag `tools/web-reference-2026-12` (pushed; README says how to restore), release.yml pinned to Xcode 26.6
     and Swift 6.3 like CI, the ledger (`reports/lean-ledger.md`: 35,372 → 31,896, −10%; shipped 23,207 → 21,186).
     swift build, 299 checks without the GPU. Lean is done.
   - Next (step 4 resumes): the performance plan's session with the director (`docs/plans/2026-11-27-performance-plan.md`
     a, b, c), with a test copy built from lean-final. The director, 2026-12-08: "1. now 2. if that is best
     only". meadow-3.1 fast-forwarded to lean-final @ 84e5a6c (PR #10 follows). Session running now: test copy built
     from 84e5a6c (`build/ASCII Animals Test.app` in the lean-final worktree); the director's apps not running; AC power.
     Results (built-in display only, 3024×1964 at 120 Hz; the system wallpaper is an Aerial, moving): baseline,
     desktop covered 1.31%; covered by the director's window, the test copy reported paused, 0 frames (question a,
     for a plain window). Desktop shown, no app: WindowServer 46.4% (the Aerial; Finder ~25% too). Meadow 30 fps full:
     app 5.6%, WindowServer 49.2%, 164 MB; quarter area: app 4.75%, WindowServer 43.4%, 108 MB. So the Aerial seems to
     keep animating under our window; our own added cost is within the noise. energy.sh fixed on lean-final @ 2f74775
     (a live run's label ended the script silently under set -e).
     The director, 2026-12-08: "ok sure" to a still wallpaper for clean numbers, then "do it with codex computer use":
     a Codex agent switches the real wallpaper to a still built-in picture for this round only (the director's
     explicit ask, over the standing "never change the real wallpaper" rule), notes the Aerial it replaces, and
     restores it after.
     Codex computer use was blocked twice (cgWindowNotFound); the director changed it by hand. Correction: the Aerial
     is only the idle (screen saver) choice; the desktop was a still image before too. Clean round with "show
     desktop" (fn+F11): baseline, no app, WindowServer 41.2% and Finder ~23% (the show-desktop state itself, not us);
     Meadow 30 full: app 5.49%, WindowServer 45.8% (+4.6), 164 MB; quarter: app 4.73%, WindowServer 43.4% (+2.2),
     108 MB. Windows hidden (Cmd+H), no app: WindowServer 34.4%, Finder ~20% (the visible desktop itself on this Mac);
     Meadow 30 full: app 5.70%, WindowServer 39.6% (+5.2), 165 MB; quarter: app 4.93%, WindowServer 35.7% (+1.3),
     108 MB. Answers: (a) a plain window covering the desktop pauses the app (0 frames); a full-screen app untested.
     (b) WindowServer's added cost follows the area drawn (quarter area ≈ quarter of it); our own CPU doesn't
     (5.7 vs 4.9). (c) not run: no 100 Hz external attached today. Session ended; nothing running.
   - pf1, fixes that change no pixels and where our frame time goes (`briefs/pf1.md`; the director, 2026-12-08:
     "wat is the fixes?", then "ok"): building, one Claude builder on `perf-pf1` from lean-final @ 2f74775. Built:
     perf-pf1 @ 71c12ab (done: covered-before-first-frame fixed via OceanKit `ScreenSight`, check fails on the old
     rule; the director wiring line needs the live test; Meadow skips its unused clear and overlay, first-frame
     handler only on first frames, timer tolerance; golden identical to 2f74775; 324 checks GPU, 300 without; the
     profile: Ocean's time is simulation, Web's and the Meadow's is painting cells). Pushed; CI-only draft PR.
     Reviewed: review-pf1 @ 5d357f4 (changes requested). Routes, the manager
     2026-12-08: 1 (user-visible) in a still mode on two displays, a covered display's first-frame re-apply redraws
     the visible display's still (the picture jumps once): fix round, re-apply only for the covered display.
     Noticed 1 (possibly user-visible): after a hot-plug from an all-covered desk the new visible display can stay
     paused until a later notice: fix round, find whether pf1 caused it and fix if a user would see a blank screen.
     Noticed 2 (handlers on frames queued before the first callback): 3.1.1.
     Fix round: perf-pf1 @ f23e782 (finding 1 fixed: a covered first frame pauses that display alone; noticed 1 was
     pre-existing, a user would see a black new display, fixed: `screensChanged` sets the aggregate; checks fail on
     the old code; golden identical to 2f74775's run; 326 checks GPU, 302 without). Manager: golden quick identical,
     302 without the GPU. Test copy built from f23e782 for the live check with the director. CI on PR #15 at f23e782 green; PR #15 closed.
     Live check 2026-12-08 (the director: "yo do it"; the manager hid the director's five visible apps with System
     Events for 30 s, then showed them again): `covered meadow 30 70` at f23e782 read paused for all 17 readings, 0
     frames, 13 MB, including the 30 s with the apps hidden. Not yet known whether the hide uncovered the desktop or
     a display paused at launch never resumes (that would be a broken habitat). pf1 held, not approved; the builder
     investigates offline. The director is busy: no more live steps until they say.
     Re-check: perf-pf1 @ 44dc421 (no app change; no path leaves a visible display paused; the covered launch now
     replayed in `attachToCoveredDeskDraws`, which fails at 2f74775; the live run's display was off: the power log
     shows it turned off before the run and WindowServer read 1.29%, the covered baseline). Approved 2026-12-08 (the
     director: "ok"): perf-pf1 @ 44dc421, review-pf1 @ 5d357f4; the live reveal check at the next session.
     meadow-3.1 fast-forwarded to 44dc421 (PR #10 follows). Small (manager): re-record the Meadow's golden cases for
     lm (approved) on `golden-meadow` from 44dc421; only Meadow lines may change. Done: golden-meadow @ b3b9b8e (364 Meadow lines
     re-recorded, no other line changed; quick identical).
   - Research (the director, 2026-12-08: "take a step back… research… forums and reddit… and report"):
     `docs/research/2026-12-08-live-wallpaper-energy/report.md` with its notes. Nothing dispatched from it.
   - Scope frozen (the director, 2026-12-08: "ok" to "freeze and ship"): performance work ends. Covered cost is ~0;
     the visible cost (~11 points on a ~54-point desktop) is the motion itself. meadow-3.1 @ b3b9b8e is 3.1.
5. Release notes and the 3.1.1 list. Done: the Fixes line (the director: ok) @ 7226c8d; the version 3.1, build 9
   @ afbd346 (it still said 3.0.1). Double-check at afbd346: 326 checks passed; golden full identical (17,677 frames,
   34 snapshots); the release build and package; the update zip passes 3.0.1's rules (identifier, version 3.1 newer
   than 3.0.1, strict signature on both architectures). The director's calls (2026-12-08): the card look shown as
   pictures; the separate-account check left to users; the OTA check: 3.0.1 to 3.1 live on the director's own copy
   after publishing; 3.1's own updater (changed since 3.0.1) is offered as a local rehearsal.
   Banner re-test passed (2026-12-08, the director: "reacted"): the 3.1 test copy @ afbd346, the Ocean, banners up;
   the trace: 2,881 desktop moves routed, 1,903 events over app windows blocked, none lost to the banner.
   Update rehearsal passed (2026-12-08, the director: "updated", the blue dot and the update notice work): a test copy
   of 3.1 @ afbd346 with its feed pointed at a local fake 3.1.99 (throwaway patch, never committed; the two guard
   checks it disables failed as designed) found, downloaded, checked, swapped and relaunched as 3.1.99 in 1 s
   ("installing v3.1.99", "installed v3.1.99, restarting", "launch 3.1.99 (99)"); signature valid after. Cleaned up.
6. Released (the director: "go", 2026-12-08): PR #10 merged into main @ 68ebd3f (app files identical to afbd346);
   tag v3.1; the release workflow passed; releases/latest is v3.1 with the DMG and the zip (digest present) and the
   CHANGELOG notes. The director's own 3.0.1 updated to 3.1 live (the director: "updated", 2026-12-08). 3.1 done.
7. Cleanup (the director: "ok cleanup", 2026-12-08): every branch not merged into main kept as a tag `archive/<name>`
   at its tip (53; 44 on GitHub, 9 local only because their commits were never pushed and one holds local paths);
   the r3 privacy proof's uncommitted setup saved as `archive/r3-privacy-proof`. Removed: 46 worktrees, 65 GitHub
   branches (PRs #9 and #1 closed with a note), 183 local branches. Left: main. A SHA this board cites on a removed
   branch is reachable from main or from its archive tag.

## With the director

- One live session on the joined test copy: the card, the welcome, Report a Problem's text (then Cancel), the
  "couldn't restart" message if it can be shown safely.

## 3.2 (the director, 2026-12-08)

- First: plan a sauce pass on the app (sauce = intention, flow and life, not more stuff; the motion playbook's
  `profiles/cyril.md`). Plan only, until the director says go.
- The cell grid off by default: PR #17 (`grid-off-default` @ da4bb8e; three checks now state the grid, waiting on
  the director's review). To add: a one-time switch-off for existing installs (the director: yes), since every
  install saved the old default.
- The README revamp is merged (PR #16, 2026-12-09). The DMG keeps its fixed name (the director, 2026-12-09: PR #18,
  so `releases/latest/download/ASCII-Animals.dmg` and shared links keep working); the opened disk is named
  "ASCII Animals <version>". The release stops unless the README says the tag's version and links its DMG: bump
  the version, the link and the what's-new link in the release commit.

## Next fix update: Spaces and full-screen apps (the director, 2026-12-09; plan only until go)

- Goal: smooth between Spaces, full-screen apps (many people live in them) and Mission Control; the old wallpaper
  flashes on Space switches. Research done 2026-12-09 (two agents, web and open source; the director's Mac read only).
- Found: macOS slides Spaces as snapshots and shows each Space's own system picture during swipes, the Spaces bar
  and full-screen swipes; no public flag keeps our window drawn. Public API sets only the Space in view (Apple: no API
  for all Spaces); a private per-Space call exists (WallpaperMachine ships it, public fallback). Our still is a
  random-seed render, re-rendered on every settle, display change (each display wake) and theme change, and set only
  after a Space switch ends. macOS 26 keeps a full-size cache copy of every picture shown, forever: 8.6 GB on the
  director's Mac, 7.2 GB since the app (Nov 17), ~350 MB on 2026-12-09 alone (18 copies). The Index lists 26
  Space-displays: 2 show our current still, 12 the director's own picture, 12 deleted old stills.
- Plan `docs/plans/2026-12-09-spaces-plan.md` (the director: "take a step back and review and dblchk and go").
  Double check: Codex, revise before building; routes in the plan. Rows:
  - s1, stop the needless stills (`briefs/s1.md`): built, spaces-s1 @ f482553 (done; 7 new checks, 5 fail on the old
    behaviour). Reviewed: review-s1 @ 7b1fc77, changes requested, 6 findings. Routes (the manager): all fix, one
    round, inside Files: 1 a request id for success and failure callbacks; 2 render to a temp file, move it into the
    slot only at commit after the checks; 3 a refresh invalidates a different in-flight recipe at once; 4 the
    strict path throws on a missing render pass; 5 the recipe keys what changes pixels (accent only where the
    habitat shows it, Ocean by fish count); 6 log each set attempt with display and reason. Live risk for the film:
    a Space not in view may keep a cached older picture of a reused A or B. Fix round 1 done: spaces-s1 @ cacbafa;
    re-check review-s1 @ af24969: the six fixed, four new edge cases. Routes (the manager; one review, one fix round):
    1 an interrupted commit and 3 the Meadow's capped count fixed by the manager (spaces-s1 @ 9a24724, 339 checks);
    2 a display reattached mid-render and 4 an uninstall mid-render: no user would hit them, noted, not fixed.
    Draft PR #20 for CI. Next: the live film with the director, then the director's approval.
  - Film 2026-12-09 (the director: "go now"), s1 build at 9a24724 with the app's own settings (backed up, restored
    after): renders only on first launch and the habitat change (one per display); changing back reused the other
    file; cache +4 stills. Laptop: no old-habitat frame after the change (saturation of every frame). Limit: each
    display had one desktop Space, so the hidden-Space flash wasn't testable. The build was SIGKILLed at 17:41:17
    (no crash report; cause asked). Noticed: read-back right after a set reports "another picture" (the ~0.3 s
    landing), in 3.1.1's restore too.
    The kill: the manager's session restarted (its process exited 12 ms before), not s1. Later launches go through
    a launchd job. Retest (laptop, a second desktop, Meadow to Ocean): swipes show no flash (our window stays put
    through the slide); Mission Control's Spaces bar shows the desktop not in view at the change with the old
    habitat, even after visiting it (s1 sets only on a scene change). Proposed s1b: on a Space change, put the
    current still on the Space in view if it shows an older one of ours (no render, no new file).
  - s1b (`briefs/s1b.md`; the director: "ok we can do"): built, spaces-s1 @ eba78e6 (first run stopped on an API
    error, resumed on branch s1b, fast-forwarded onto spaces-s1; 344 checks, 5 new, each fails reverted). In review
    (one Codex reviewer). Noticed: a hidden Space showing a reused A/B file rewritten by two later scene changes
    matches by name, so a visit doesn't refresh it (s1's known limit; uncommon, not fixed).
    Reviewed: review-s1b @ 30e516e, changes requested. Routes (the manager, one fix round): 1 a restore right after an
    unlanded still set (quit or matching off within ~0.3 s of a swipe) sees the original, then the still lands: fix,
    a restore covers any display with a still set not yet read back. 2 the late read-back mislogs after a swipe and
    can recreate the log after uninstall: fix, drop it (the brief allows). 3 public reads have no Space identity, a
    swipe during the restore wait can misjudge: note. Full-screen Spaces take the same route, untested: note.
    Fix round: s1b @ 0bdac3d (1 and 2 fixed, B6 and B7 fail on eba78e6; manager rerun: 345 passed, 1 failed). The
    failing check is s1b's own B5, which asserts the late read-back that route 2 removed; B7 now asserts the opposite.
    B5's read-back lines retired (the director: "ok", 2026-12-10; its no-wait and no-mislog lines stay): spaces-s1 @
    a801cda, manager rerun 346 passed, 0 failed; CI green on PR #20 at a801cda. The director, 2026-12-10:
    "dblchek and then merge": approved on the double check. Double check: one Codex agent, spaces-s1 @ a801cda
    against main (user-facing issues only); then merge PR #20 and record the hash.
    Double check (Codex, a801cda): "fix first"; build and 346 checks pass; 4 findings, reproduced with a fake.
    Routes (the manager): 1 a restore over an unlanded still compares only the photo, so a Space showing the same
    photo with another crop gets the first Space's crop (confirmed at WallpaperMemory.swift restoreAll): rare (same
    photo, different crop per Space), one-line fix possible; asked the director (it would be a second fix round).
    2 a restore during the ~0.3 s landing reads success at once and relies on macOS applying sets in call order
    (s1b report's noted assumption; the repro had the fake drop our set): note. 3 a repeat set of the same file
    during landing, no render or file: note. 4 a Space with a different original photo renders its own still on
    visit (s1b's planned fallback, one file per original): note. The director, 2026-12-10: "Fix crop first" (a
    second fix round). Fixed by the manager: spaces-s1 @ a4d8538 (`sameLook` guards that set; new check B8 fails on
    a801cda; 347 passed, 0 failed). Recheck (Codex, a4d8538): "fix needs change": a read caught mid-landing (photo
    before, options after) skipped the restore and left the still up. Fixed by the manager: such a read gets the
    person's picture back (new check B9 fails on a4d8538; 348 passed, 0 failed). Limits noted: a Space with the same
    photo and exactly our still's options; an option not reported. No third review: CI, then merge (the director's
    "then merge").
    CI green on 4c66ea3. Merged 2026-12-10: PR #20, spaces-s1 @ 4c66ea3, merge 809ff2d (s1 and s1b closed). Next:
    3.1.2 (version bump, changelog) on the director's go. Worktrees ../ascii-s1-fix and ../ascii-sharks-wallpaper-s1b
    removed. 3.1.2: the director's "ok" to the changelog draft, 2026-12-10: version 3.1.2 (build 11), CHANGELOG,
    README links; 348 passed. CI on 9b7a7fe cancelled five times (GitHub had no macOS runner), passed on the
    sixth (2026-12-11). Released 2026-12-11: tag v3.1.2 on 9b7a7fe, release workflow green, DMG and zip up.
    After the update the director saw the old wallpaper when swiping up from a full-screen app: matching was off,
    from their "Restore Original Wallpaper" click on 2026-12-10 (that item also stops matching). Back on: "it works
    now". Noticed (suggestion, not approved): say in the menu that Restore Original Wallpaper stops matching, for 3.2.
    Open with the director: two memory notes (3.1.2 status; live checks a minute or two at most), no answer yet.
  - All-Spaces writer: dropped (the manager's step back: swipes don't flash; it would only fix thumbnails of desktops
    not visited since a change).
  - All-Spaces design: Codex double check says redesign (scope of a private write incl. "Show on all Spaces",
    exact restorability, a durable journal before writes, unresolved writes, cache with several originals, ABI).
  - Visibility re-checks, full-screen trails: after the film.
  - The all-Spaces private writer: the director, 2026-12-09, "ok to the 2" (use it, with the public fallback).
    Design-sized. Design written: `docs/plans/2026-12-09-all-spaces-writer.md` (pending the director's approval;
    a read-only Spaces probe and one live write in the film session come first), then build after s1. pending: automatic cleanup of macOS cache copies (the director approved; the double check recommends
    holding it: hidden Spaces' use can't be known; asked the director again).
  - Done: the director's one-time cache cleanup (409 copies, 8.6 GB, 2026-12-09).
- New habitats (the director, 2026-12-11: "do it one at a time and think properly about the fundementals"; shortlist:
  murmuration, tide pool, jellyfish, penguins, koi, coral reef, black beach). Fundamentals written:
  `docs/plans/2026-12-11-habitat-fundamentals.md`. First, the black beach, in words:
  `docs/plans/2026-12-11-black-beach.md`. The director: "ok" (2026-12-11), asked whether it needs a fluid sim
  (the manager: no; a ballistic run-up per column, a glow field like the wake, cell ripples at most). Rows:
  - beach1, the sketch's stage 1, shore, waves and glow (`briefs/beach1.md`): building (one Claude builder,
    branch beach-sketch). Stages 2 (one crab) and 3 (the rest) after the director sees stage 1.
    Correction 2026-12-11 (the director: "i want the beach to be at the bottome dge and the oean to come from the
    top"): sea from the top, beach along the bottom edge, shoreline height a slider. Brief and concept updated;
    sent to the builder mid-run (a layout change, the rest of the build stands).
    Correction 2026-12-11 (the director: "also keep in ming multiple screens"): one beach across the desk (along
    the lowest screen's bottom edge, sea above; the monitor above the laptop is all sea), a desk-layout choice in
    the sketch. Brief Do 6 and the concept's "Screens and edges" updated; sent with the first correction.
    Built: beach-sketch @ d12db65 (done with concerns: 60 s live watch at laptop size, 35 s at 2560x1440, plus
    logged 15 min of simulated waves; frame time 0.6 ms at 2560x1440). The manager's look (headless stills): glow
    reads as a dotted line of light along each break; very dark between waves (builder's Noticed 3); on the
    director's desk the monitor's overhangs past the laptop get beach wedges at its bottom corners (Noticed 1, looks
    wrong; recommend the whole monitor be sea). No review: a sketch for the director's eye, no app code.
    The director: "nipe doesnt look or feel right the water stuff". The manager's diagnosis (agreed: "yeah i hope
    so"): no body to the water, waves as thin lines not foam masses, glow as pinpricks not light, stiff motion, a
    straight shore; the water is the hero here and needs its own look.
  - beach1b, reference then three still studies of the water (`briefs/beach1b.md`: A foam as mass, B plus a flow
    field, C plus light falloff): building (the beach1 builder, new run, branch beach-sketch). Added before
    dispatch, the director: "it also felt stop motion and not smooth enough even at 60 fps" (cause to measure:
    cell-snapped crests and the 8 Hz re-roll; fix by coverage like the sharks' edges).
    Built: beach-sketch @ 4fca19c (done with concerns). Stepping measured: stage 1 about 58 cell jumps a second
    and 11 % flicker at any fps; A, B, C 0 jumps at 60 and 30 fps (up to 1.8 at 15), about 2.5 % flicker. Frame
    time at 2560x1440: A 1.8 ms, B 3.4 ms (the flow; a GPU pass in the app), C under 1 ms. The manager's look at
    the stills: foam now has mass and the hard tint steps are gone, but the wave still reads as a horizontal strip
    two or three cells deep, the cusps barely show, and A, B and C look almost alike as stills (B differs in
    motion). Shown to the director to judge in motion.
    The director: "still needs work take a step back and think and report to me first", then on the pointer:
    "the cursor hover rn is atrocious". The manager's step back (the director: "ok"): no camera was chosen (waves at
    a 30 m view, crabs at 2 m); the water drawn like a trace; the pointer drawn as a paintbrush; the whole place
    before the core look. Decision: the close camera (about 2 m across a laptop), one small motion test first.
  - beach1c, one motion test of a wave cycle at the 2 m and 5 m cameras, with the pointer, clips at full speed
    (`briefs/beach1c.md`): building (the same builder, new run). Correction (the director: "buld from scratch with
    the fluid sim shit in already"): brief rewritten (a shallow-water sim with foam and glow as dye carried by the
    flow, GPU if possible, nothing reused from beach.html); the builder's run restarted on it.
    Built: beach-sketch @ 865e3b0 (done with concerns): shallow water on WebGL2 (800 x 560, 8 substeps), foam and
    glow as dye, the finger as an obstacle; 0 cell jumps at 60 and 30 fps (8.5 a second at 15); 2.3 to 5.5 ms a
    frame at 2560x1440; while a sheet moves a quarter to a third of the cells change (camera 2). The builder could
    not play the clips in real time. The manager's look (frames every 1.5 s): the water now behaves like water
    (lobed fronts, drain fingers, lace); the moving front is a uniform band of tiles 4 to 6 rows deep; everything
    is dim and sand and sea barely differ. Shown to the director (clips and live page).
    The director: "rest looks good but the water wave coming in looks like a line in both sizes"; "ok" to the
    manager's fix (waves at an angle and in pieces, foam by how hard it breaks, variety in the band) and to the
    2 m camera.
  - beach1d, the incoming wave stops being a line (`briefs/beach1d.md`): building (the same builder, new run).
    Added mid-run (the director: "also needs to be a bit slower the waves and water receeding especially"): Do 4,
    about 0.8 x incoming and 0.6 x drain to start, both as URL parameters; sent to the builder.
    Built: beach-sketch @ 0664271 (done with concerns, `reports/beach1d.md`): waves arrive at 5 to 15 degrees
    and peel, crest height varies along the wave, foam comes from how hard it breaks, glow follows the foam;
    `?wave=0.8&drain=0.6` gives run-up 0.79 x and drain 1.56 x as long; clip `clips/swash-camera2-v2.mp4`; 0
    jumps at 60 and 30 fps. Manager's look (frame sheets 8.5 to 22.5 s): wave 2 arrives in pieces with gaps, wave 3
    at a clear angle peeling, the drain leaves fingers and patches; the lit sea's leading edge can still read as one
    clean slanted edge before the foam reaches it; unbroken waves stay dark. Concerns: the clip's pointer crosses
    a film, not an arriving sheet; camera 5 shows the skew as a bow. Shown to the director.
    The director: "mm the backwash isnt visible now".
  - beach1e, the backwash shows again and every wave shows coming in (`briefs/beach1e.md`): building (the same
    builder, new run). The director: "ok" to both fixes in one brief (lace that slides back, glow at the slower
    pace, a wet sheen; a ragged edge, a faint glow on unbroken waves).
    Built: beach-sketch @ 812b684 (done with concerns, `reports/beach1e.md`): foam on the thin film lasts 5 s and
    rides the drain back as lace; the drain's glow speed is divided by `drain`; a wet sheen on the face fading over
    about 4 s; runnels in the bed (about 2.5 mm, drifting) make the edge tongued; unbroken fronts glow at 30 % of
    white water; pace unchanged; clip `clips/swash-camera2-v3.mp4`, pointer through an arriving sheet; 0 jumps at 60
    and 30 fps; 2.5 ms at 2560 x 1440. The drain's light is back to about beach1c's. Manager's look (wave 2's drain,
    v2 against v3): v3's draining film shows lit fingers where v2's was dark; still subtle, below the arrival.
    Concerns: one blob, not lace, in wave 1's drain; the sheen may read as water lasting longer. Shown to the
    director.
    The director: "cool" (2026-12-11): the water is done. Next: stage 2, one ghost crab; the manager's plan in words
    to the director first.
  - beach2, one ghost crab (`briefs/beach2.md`): building part A, stills (the same builder, new run). The director:
    "ok" (2026-12-12) to the plan: true size at 2 m, drawn like the spiders, behaviour from the real water, all
    three gestures; stills first and a stop, then behaviour and a clip.
    Part A built: beach-sketch @ d226dc5 (`reports/beach2.md`, `Tools/beach-sketch/crab.html`, stills): the
    spider painter carried over, legs as glyphs without blocks, no cyan accent on the crab, the burrow drawn by its
    spoil. Manager's look: reads as a crab at true size, eyes up and down clear; poses close to each other (alert
    and picking, dash a wide stance), the resting crouch untidy, the 4 cm crab breaks up. Concern for part B: the
    shell draws as one, two or three rows depending on where it sits, so it would flicker walking. Shown to the
    director.
    The director: "too small"; then "1" to the manager's options (a bigger crab, about 10 cm, at the same 2 m
    camera; not a closer camera, not a crab drawn bigger than its body). Part A2 (`briefs/beach2.md`): a size still
    at 7.5 and 10 cm, the pose sheet at 10 cm with the resting crouch tidied; building (the same builder).
    Part A2 built: beach-sketch @ 867fd30 (`stills/crab-sizes.png`, the 10 cm `crab-poses.png`): legs shorter and
    straighter, the resting crouch tidied, poses read apart except alert and picking; the grid wobble a third of
    the 5 cm one. Manager's look: 10 cm reads as an animal worth watching; the shell reads taller than wide (more
    beetle than crab), the claws don't read as claws, accents look like stains on a body this size. Shown to the
    director.
    The director: "looks like a box", then "no think first" (a step back, in words), then "also even biger crab",
    then "ok" to the plan. Part A3 (`briefs/beach2.md`): the outline first, three silhouettes at 15 cm (real,
    leg-led, claw-led) beside a spider's and a butterfly's, the same at 20 cm, then stop; light, a walk loop and
    behaviour after. Building (the same builder).
    Part A3 built: beach-sketch @ 175f610 (`stills/crab-outlines.png`, `crab-outlines-scene.png`): three flat
    outlines designed from the crab, beside the Web's spider and the Meadow's monarch. Builder and manager agree:
    the claw-led one reads as a crab fastest; the real one reads as a wide bug, the leg-led one as near the spider.
    Manager's look: the claw-led outline reads at both sizes; its shell is still a rectangle in the middle (the
    narrowing shows only at the corners), for the light and structure step. Shown to the director.
    The director: "ok" to the claw-led crab at 15 cm. Part A4 (`briefs/beach2.md`): light and structure on that
    outline (a dome, real marks, legs as lit blocks, clear claws, fewer accents; alert, moving, resting poses), then
    stop. Building (the same builder).
    Part A4 built: beach-sketch @ 915923c (`stills/crab-lit.png`, `-grey`, `crab-lit-scene.png`): a dome lit from
    the front left, the front edge, eye sockets and H groove as marks, legs as lit blocks with darker joints, accents
    about 1 %; the outline kept (133 blocks against 135). Manager's look: reads as a crab and as family with the
    spider; the claws float apart from the body (dim arms), the rows of `-` on the front edge and legs make it look
    mechanical, the big claw's gap is a soft notch. Shown to the director.
    The director: "also they dont need to be like paralel to the screen", then "takestep back and think more about
    the result and the proicess", then "ok" to the manager's step back: reference first, then the crab's
    fundamentals on one page, one body like the spiders at any heading, judged in a clip from the first showing.
    Reference board (photos, kept local) and `docs/plans/2026-12-12-crab-fundamentals.md`: shown to the director.
    The director: "ok" to the page as written (claws tucked by default, the claw-led shape as the threat stance, two
    crabs on a laptop, quieter, any heading, one body, judged in a clip).
  - beach2b, the crab as one body in motion (`briefs/beach2b.md`): building (the same builder thread, fresh
    context). One scripted clip at true size: walk, every heading, burst and freeze, threat stance, settle.
    Built: beach-sketch @ 87551b3 (done with concerns, `reports/beach2b.md`, `crab-body.html`, clip
    `clips/crab-body-v1.mp4`, stills of eight headings and the poses). Builder's check against the page: true size,
    every heading, limbs pass; jumps a second (60 / 30 fps): walk 1.5 / 14.7, turns 3.4 / 3.8, burst 45 / 53,
    threat 6.5 / 12; the crab's brightest cell 142 to 152 (foam 147 to 180); 3.6 ms walking at 2560 x 1440.
    Manager's check: a body at any heading, quieter, dark eyes, and the threat stance reads as a crab at a glance;
    walking and resting it reads as a pale bug with legs (the tucked claws don't show, the shell still a tile field,
    the legs a step too dim); diagonals read lumpy; the burst smears to a slab and jumps. Shown to the director.
    The director: "a bit too blurry now", then "but also last one was too blocky" (of A4), then "ok after dbl chek
    and a holsitc thought" to drawing the crab as the spiders are drawn. Fundamentals look section changed (legs,
    edges). Manager's double check: the blur comes from coverage-faded tiles, the three-frame motion blur, faint
    carving, and a 2.8 Mbit/s clip encode.
  - beach2c, the crab drawn sharp, the spiders' way (`briefs/beach2c.md`): building (the same builder thread, fresh
    context). Painter only: tiles inside, bare glyphs at edges, legs as stroke glyphs on dim tiles, no blur, a sharp
    clip v2.
    Built: beach-sketch @ d17bb49 (done with concerns, `reports/beach2c.md`, clip `clips/crab-body-v2.mp4` at
    5.2 Mbit/s, stills v2 and `crab-sharp-compare.png`): 0 cells other than tile, bare glyph, leg or eye over the
    clip; clip frames match the page's; 2.6 ms walking at 2560 x 1440. Jumps now 381 a second walking at 60 fps
    (every cell changes whole), kept by the brief. Manager's check: sharp in the clip; the outline softer than A4; the
    legs thin strokes; the shell still a solid tile block; flat legs read as broken rows of `- _ ¯`; tucked claws still
    don't show. Shown to the director.
    The director: "mm nice good direction, ofc refinement in the behavior and life and a a poilish pass on the
    underlying elemtns and the visuals", "dbblchk then ok", "also motion needs work". Plan: polish the parts and
    motion first (beach2d), then behaviour and life (part B) in its own round.
  - beach2d, polish the crab's parts and its motion (`briefs/beach2d.md`): building (the same builder thread, fresh
    context). Shell carved across the ramp, legs as stable strokes, tucked claws visible, legs hold still between
    steps, no burst streaks, claws rise as claws. Clip v3 and walk/burst strips.
    Correction 2026-12-12 (the director: "also like movement felt linera"): not linear, speed surges with the steps,
    eased starts, stops and turns, a bending path; brief updated and the run restarted on it.
    Built: beach-sketch @ 7d7e777 (done with concerns, `reports/beach2d.md`, clip `clips/crab-body-v3.mp4`, stills
    v3, `crab-walk-strips.png`, `crab-body-v3-motion.png`): planted-leg shimmer 150 to 25 changes a second at 60 fps;
    walk speed pulses with each step (0.13 to 0.28 m/s), eased starts, a lean past the stop, eased turns; 0 other
    cells; clip matches the page; 2.7 ms walking. Manager's check: the shell reads round and shaded, legs clean
    strokes that hold still, tucked claws show as two lumps, claws rise as claws. Left: the surge is perfectly regular
    (variation belongs to the life round), one trailing leg still streaks in the burst for a few frames, the front
    edge between eyes and claws is a loose band of `. ' , :`, the raised arms read dotted, the back-right of the shell
    runs dark (`S X`). Shown to the director.
    The director: "yewah fix the stuff" (2026-12-12).
  - beach2e, four small fixes on the crab (`briefs/beach2e.md`): building (the same builder thread, fresh context).
    Burst leg streak, the front edge, dotted raised arms, the shell's dark back right. Clip v4.
    Correction 2026-12-12 (the director: "also its fast motion in v3 was not readable like too fast"): the dash
    slowed to about 0.5 to 0.7 m/s, stretched in time; brief updated and the run restarted on it.
    Built: beach-sketch @ 98f1bde (done, `reports/beach2e.md`, clip `clips/crab-body-v4.mp4`, `crab-v3-v4-compare.png`,
    `crab-dash-v3-v4.png`): dash 0.62 m/s for 1.15 s, under a cell a frame (p90 0.81); raised arms joined 99.5 %
    (was 11 %); loose front glyphs halved; shell's darkest end `%`. Manager's check: the dash is followable, the
    raised claws read as solid limbs, the front is one edge, the shell paler. A flat middle leg still makes a 6 to 8
    cell run of `-` at moments, walk and dash alike. Shown to the director.
  - The step back (the director: "like take a step back", then "dsbl chek look from diff angles"): proposed a
    fundamentals page for the crab's life and the water (design the minute, one world with the sim, a small mind in
    the family's state pattern, one speed rule in cells per second, judged in a 2-minute unscripted run; calm
    sidesteps for most waves, cursor only when near and fast; good still pose; build in two steps with a stop).
    The director: "ok" to write it. Draft: `docs/plans/2026-12-12-crab-life.md`, pending the director's approval.
    The director: "did you review?", "ask codex also". Two blind reviews (Claude, Codex), all findings taken into
    the page: speed cap 0.55 m/s by cell width (dash down from 0.62), 15 fps steps back instead of dashing; small
    startles often and big scares rarely (skittish); a stimulus-to-response table with the threat trigger and the
    watch-from-the-mouth beat; burrow and live cursor moved into step 1; non-stalling read-back with a seaward look;
    legs as the obstacle, feet array in the flow shader, a moving-obstacle test first; tumble and wet sheen defined;
    waves 6.5 to 9.5 s (was wrong); still pose only for settle(); 1 ms budget; deferred list (second crab, gestures,
    variation, several screens); repeatable scenes for rare reactions. The director: "ok" (approved 2026-12-12).
  - beach2f, the crab's life step 1, the mind and the water reaching the crab (`briefs/beach2f.md`): building (the
    same builder thread, fresh context). Two 2-minute unscripted runs, five scenes, a live cursor. Stop after step 1.
    Correction 2026-12-12 (the director: "aslo think bloat and pref also from the foundation onwards"): page section 8,
    lean budgets (+1 ms, mind 0.2 ms CPU, cheaper at rest, no per-frame allocation, 32 x 32 read-back, mind about
    weaver-sized, tests in their own file, old paths removed, portable); brief item 8; sent to the builder as a steer.
    Then "nopt fixing briokens hit after everything is done" and "doesnt mean we compromise on visuals and fidelity and
    life": lean never costs what you see; a budget that can only be met by a visible cut is reported missed, not met
    by cutting. Page section 8 updated; sent as a steer.
    Built: beach-sketch @ e012e86 (done with concerns, `reports/beach2f.md`): `crab-mind.js` (377 lines, 12 states,
    the REACT table, nerves, habituation), burrow and cycle, async 32 x 32 read-back, push, tumble, wet sheen, live
    cursor, settle(); two 2-minute runs, five scenes, logs. Startles 4.5 to 6 a minute, scares 0.5 to 1.5; drawn
    peak 0.65 m/s at 60 and 30, 0.35 at 15 fps. Budgets met: +0.1 to 0.3 ms median, mind and read-back 0.12 to
    0.17 ms CPU, cheaper at rest, read-back 32 x 32; allocation near zero (about 100 B a frame, not zero). Manager's
    check: the beats read as intent (hungry and wary, fright, caution); the burrow cycle and peeking eyes read. The
    big problem is framing: at this camera the run-up reaches the screen's bottom edge, so the burrow sits on the
    edge, the resting crab is cut off, waves reach the mouth and it ducks in again and again: in seed A it is hidden
    or peeking 42 of 120 s (35 %), seed B 24 s. Clips are 72 to 91 MB, near GitHub's 100 MB limit. Shown to the
    director with a question on the dry band.
    The director: "yes also the hole looks like a butt and seperately the crab doesnt just hang out". Page section
    4b added (dry band, the burrow as a hole in sand, a busy crab).
  - beach2g, a dry band, a real burrow, a busy crab (`briefs/beach2g.md`): building (the same builder thread, fresh
    context). Shoreline up for about 30 cm of dry sand, the burrow redrawn, dig/wander/groom/feed trips, clips under
    50 MB. Correction 2026-12-12 (the director: "i mmeant i also wanted it to hang out also"; the manager had read
    "doesnt just hang out" the wrong way round): hanging out in view is a real state, about a third of the time,
    besides the busy activities; page 4b and brief item 3 fixed, run restarted.
    Built: beach-sketch @ 4d6907f (done with concerns, `reports/beach2g.md`): dry band by framing (`?shore=1.43`, the
    sim untouched, highest run-up 30.5 cm above the bottom), a round burrow with a lit crest and a one-sided fan,
    dig/haul/fling/wander/groom and hanging out; hang out 31 to 42 %, hidden 0 to 5 %, no water ducks; budgets met
    (mind 464 lines, a little over the weaver's 391); clips 36 to 47 MB. Manager's check: the crab now lives in view
    and busy; the burrow reads as one hole, not two lobes. Concerns for the director: the framing now shows no
    standing sea, the screen's top is the swash zone; the sand balls use the eye glyph `●`; neither 2-minute run has
    a scare, so the burrow cycle shows only in the dig scene. Shown to the director.
    The director: "the hole looks wierd also i dont want there to be a contstn hole on the desktop", "also i want a
    bit more sea than beach . dont start on revisions yet". Held, collecting notes. Proposed (`suggestion`, not
    approved): no burrow; it digs itself into the sand to hide, eyes up, then heaves out; churned sand, dug pits and
    prints fade in about 30 s; disturbed sand drawn as churned glyphs, never black. Without a burrow the 30 cm dry band
    isn't needed, so the view can move back toward the sea.
    The director: "take a step back", then "not smaller waves or steeper beahc just move the camera", "ok go"
    (2026-12-13). Waves, bed and water stay as approved; the frame first, the crab redesigned for it after.
  - beach2h, where the camera sits (`briefs/beach2h.md`): building (the same builder thread, fresh context). Three
    framings with the still water line at 50, 55 and 60 % of the height: 30 s clips, wet share per row over 2 minutes,
    Dock line, a true-size crab outline, a side-by-side sheet. No crab behaviour.
    Built: beach-sketch @ 577c8e8 (done with concerns, `reports/beach2h.md`, `stills/frame-options.png`, clips
    `frame-50/55/60.mp4`): sea (always water) 43 / 48 / 53 %, swash 57 / 52 / 47 %, never-wet sand 0 % at all three;
    bottom row wet 12 to 32 %; the water identical across the three (hash). Manager's check: at true brightness the
    top half is a near-black quiet band (no foam, glow 0.03): the sim's waves enter as already-broken bores and only
    light up near the shore, so more sea shows more dark water, not breaking surf. No dry sand anywhere, so the crab
    lives in the swash and comes and goes through the bottom edge or digs in. Shown to the director.
    The director: "bring the breaking waves in, lik 45%" (2026-12-13): still water line at about 45 % from the top.
  - beach2i, the waves break in view (`briefs/beach2i.md`): building (the same builder thread, fresh context). Waves
    enter as smooth unbroken swells and break where the height reaches about 0.8 of the depth, the crest lighting up
    in pieces, the break the brightest light; the shore (run-up, speed, drain, rhythm) held within about 10 % of
    today's. The sim already covers the view (the top at 45 % is 1.0 m inside the inflow edge). At 45 % the lower
    stretches break in the top 10 to 15 %, the taller just above the edge; a 40 % clip shows the alternative.
    Correction 2026-12-13 (the director: "show em aastill of how itd look first"): a rough first pass and
    `stills/break-first.png` only, then stop for the director; clips, shore tuning and measurements after. Brief
    updated; sent to the builder as a steer (it had just started).
    Stills built: beach-sketch @ 351fefa (`reports/beach2i.md`, `stills/break-first.png`): smooth swell in, breaks
    at H/d 0.7 to 0.9 in the top 5 to 15 %, the crest peels with the wave's angle and lights in clumps, the bore stays
    lit on its way in; swell water 0.7 x the bore's so a quick check holds the shore within 2 to 7 % (not the agreed
    measurement). Builder's concerns: the break is not yet brighter than the bore; pieces come from the peel and
    clumps more than from breaking at different distances (two `suggestion`s, unbuilt). Manager's check: the top of
    the screen now has life where today's is dark; the break reads; it is dim at true brightness. Shown to the director.
    The director: "looks good" (2026-12-13), to the stills and the manager's recommendation: both `suggestion`s
    (a brighter, wider flash at the break; the break threshold varying along the crest), then the full brief. Brief
    updated; sent to the builder (same thread, continuing).
    Correction 2026-12-13 (the director: "i meant this looks better than todays"): not a go for the two
    `suggestion`s or the rest; the manager read it wrong. Held; the builder told to stop and revert (steer).
    Asked the director whether to build the two.
    The director: "ok to recooms tho" (2026-12-13): both `suggestion`s approved, a new still first, then the clips.
    Brief updated; queued to the builder after its held report.
    Held report: nothing changed in the stopped run (beach-sketch @ 351fefa). Second still built: beach-sketch @
    6a98e17 (`stills/break-first.png` redone): each stretch needs 1 to 2.2 x the base H/d to break, so the right
    stretch breaks about 10 % down and the left ones near the still water line; the break lights the front and up to
    25 cm behind it, then fades; the backwash no longer lights a standing patch. Shore not yet re-measured.
    Manager's check: the break is now clearly the brightest light and reads in pieces; the bore after it is dimmer;
    the left stretches break late, close to the still water line. Shown to the director.
    The director: "go ahead with the clipsok" (2026-12-13): the rest of the brief as it is (clips, sheet, row count,
    shore measured at seeds 7 and 12, frame time). Sent to the builder.
    Built: beach-sketch @ d15556d (done with concerns, `reports/beach2i.md`, clips `break-45.mp4`,
    `break-45-before.mp4`, `break-40.mp4` (13 to 21 MB), `stills/break-sheet.png`): shore within 10 % at both seeds
    (reach +2 %, highest +4 to 7 %, speed +3 to 6 %, drain -4 to -7 %, rhythm within 2 %; swell water 0.7 x the bore's);
    breaks: 2 % above the screen, half by 26 to 29 % down, 90 % by about a third, none below the still water line; the
    break the brightest light (2.1 to 3.5 against 1.2 to 1.9 on the swash); frame time median 2.0 to 2.2 ms, p95 3.8
    to 4.0. Concerns: breaks over the top third, not the top 10 to 15 % (the pieces; `K.brkVary` 2.2 would move them
    up); the builder could not watch the clips at full speed. Manager's check: frames at 6 a second through one wave
    show the swell, the peel and the flash moving in order. Shown to the director to play.
    The director: "looks worse in m0otion", then, after a side-by-side and the differences in words: "no now after
    comparing the changes lok good" (2026-12-13). The new water approved at 45 % (beach-sketch @ d15556d). Next: the
    crab redesigned for this frame, plan in words to the director first.
    Plan proposed (no hole, digs in, bottom edge, lives with the waves). The director: "wait i do need a bit of dry
    sand.... also i dont weantr the crab to always be hungry, like it can have shill time before being hungry again,
    ofc not constant" (2026-12-13). Conflict raised: at 45 % with the approved waves the run-up wets the whole beach
    on screen (wet share falls about 1 % a cm, near 0 only past about 1 m; the screen shows 0.71 m), so dry sand needs
    a berm, less sea or smaller waves. Asked the director; recommended a berm.
    The director: "we can change tyhe 45 a bit". Camera alone gives truly dry sand only past about 1 m of beach
    (the still water line near 25 %, half the breaks above the screen); recommended a berm with the camera at about
    40 %. Asked.
    The director: "might kiik wierd", then "show in motion" (2026-12-13).
  - beach2j, a bit of dry sand, two ways, in motion (`briefs/beach2j.md`): building (the same builder thread, fresh
    context). A: a berm (`?berm=1`, crest about 0.55 m up the beach, ragged with cusps, only the biggest run-ups spill
    over) with the camera at 40 %; B: the camera alone at 25 %. 30 s clips and a side-by-side, wet share per row,
    dry band depths, breaks above the screen. No crab. Queued for the crab plan, the director: chill time after
    feeding, hunger coming back slowly, never constant.
    Built: beach-sketch @ 1464977 (done with concerns, `reports/beach2j.md`, clips `dry-berm-40.mp4`,
    `dry-camera-25.mp4`, `dry-side-by-side.mp4`, `stills/dry-sheet.png`). A (berm, 40 %): run-ups stop at a median
    0.43 to 0.45 m, 10 % spill a few cm over the crest; a band wet under 1 % of the time 23 to 27 cm, reading dry
    15 to 21 cm (bottom row dry 86 to 95 % of the time); breaks above the screen 5 %. B (25 %): no sand reads dry
    (wetted too often to dry back); 23 to 28 % of breaks above the screen. Frame time unchanged (2.2 ms median).
    Concerns: on the berm the run-ups are shorter and dimmer (25 to 35 % fewer lit cells on the face); dry sand only
    a little paler than wet (5 against 4 of 255), `suggestion`: paler or grainier dry sand. Manager's check: A shows a
    scalloped dry strip with faint grains at the bottom, B none; the berm's cost is a shorter, dimmer run-up. Shown to
    the director to play.
    The director: "berm doresnt look good" (2026-12-13). Berm dropped; B fails on the numbers. The geometry at
    camera 2 (1.3 m tall): sea and breaks need about 0.5 m, the swash about 1 m, dry sand 0.2 m, 1.7 m in all.
    Proposed: zoom the camera out a little (about 2.6 m wide) so all three fit, at the cost of everything about 23 %
    smaller on screen, the crab included; or the camera lower (still water line about 20 %), thin sea, a third of the
    breaks above the screen. Asked, recommended showing both in motion with the crab sitting on the dry sand.
    The director: "ok but crab should stay the same sizer" (2026-12-13): in the zoom the crab keeps its size in
    points, so it grows in the world (a shell of about 20 cm).
  - beach2k, dry sand by the camera, the crab the same size on screen (`briefs/beach2k.md`): building (the same
    builder thread, fresh context). 1: zoom out to about 2.5 to 2.8 m wide (a strip of about 20 cm wet under 5 %,
    5 % or fewer breaks above the screen, sea at least a third); 2: camera 2 with the still water line at about 20 %.
    The crab sitting on the dry strip in both. Clips and a side-by-side, wet share, frame time.
    Built: beach-sketch @ 2c5c851 (done with concerns, `reports/beach2k.md`, clips `dry-zoom.mp4`, `dry-shore-20.mp4`,
    `dry-zoom-side-by-side.mp4`, `stills/dry-zoom-sheet.png`). 1: `?camera=2.8`, still water line 1.05 m above the
    bottom; the crab 21 cm in the world, 135 pt on screen as before; bottom band wet under 5 % 20.5 cm; sea 31 to 32 %
    always water; breaks above the screen 0.3 %; frame time +0.35 ms (2.5 ms median). 2: sea 5 to 8 %, 54 to 57 %
    of breaks above the screen. Concerns: in both the strip is rarely wet but doesn't read dry, because wet sand takes
    2 to 3 minutes to dry back (`suggestion`: faster drying, or a camera of 2.9 to 3.4 m); the crab is taller than the
    strip, its front in the swash. Manager's check: option 1 keeps the breaking waves and the crab reads the same;
    option 2 loses the sea. Shown to the director to play.
    The director: "ok slight faster drying tho" (2026-12-13): option 1 chosen (2.8 m, shore 1.05 m); sand dries a
    little faster, not 30 s.
  - beach2l, the frame settled, sand dries slightly faster (`briefs/beach2l.md`): building (the same builder thread,
    fresh context). `crab-body.html` opens at 2.8 m; drying τ about 80 s instead of 120 s; a clip and a
    side-by-side against beach2k, the dry share of the strip. Then the crab plan (no hole, digs in, bottom edge,
    lives with the waves, chill time after feeding) in words to the director.
    Built: beach-sketch @ a263c2a (done, `reports/beach2l.md`, clips `frame-final.mp4`, `frame-final-side-by-side.mp4`):
    `crab-body.html` opens at 2.8 m; τ 80 s (sand reads dry about 96 s after its last wetting, was 144 s); the
    bottom row reads dry 41 / 66 % of the time (was 35 / 54 %), the strip's mean 16 / 35 % (was 12 / 18 %); the water
    unchanged (state hash). No τ from 60 to 100 s gets the strip reading dry most of the time. Noticed: the crab's
    burrow now sits just below the frame, so it walks in from the bottom edge. Manager's check: the difference is
    subtle, in the bottom third only. Shown to the director with the crab plan.
    The director: "oj also wher is the fuild sim crab intraction?" (2026-12-13): the sand as it is, the plan ok, and
    the fluid both ways now, not later. Page section 4c added (the new frame, home off screen, dig in, feeding with
    the waves, chill time, the fluid both ways in this build).
  - beach2m, the crab for the new frame and the water both ways (`briefs/beach2m.md`): building (the same builder
    thread, fresh context). Stage 1: a still of the crab dug in, the churned pit and prints, then stop. Stage 2 after
    the director: the moving-obstacle test, feet in the flow, the life for the frame, two 2-minute runs and scenes,
    budgets.
    Stage 1 built: beach-sketch @ f589fee (`reports/beach2m.md`, `stills/crab-dug-in.png`): digs in where it stands
    in about 1.2 s, eyes up, heaves out in a third of a second; sand marks (hump, pit, prints) in glyphs, never black,
    gone in 30 s, cleared by water; prints glow faintly on wet sand. Puppet-driven for the still. Concerns: the hump
    is faint (a denser one read as a flat rectangle); the current mind makes many prints (588 in 90 s). Manager's
    check: dug in reads mostly as two eyes on dark sand; the pit as a loose patch of dots, not clearly a hollow; the
    prints read as a faint cool trail. Shown to the director.
    The director: "in motion and showrter clips" (2026-12-13): stage 2 goes ahead; the hump and pit judged in motion;
    clips 10 to 20 s each plus one 30 s excerpt, the 2-minute runs as logs only. Brief item 4 updated; sent.
    Stage 2 built: beach-sketch @ 3453c7e (done with concerns, `reports/beach2m.md`, clips `crab2m-obstacle`, `-dig`,
    `-feed`, `-tumble`, `-chill`, `-pointer` (10 to 20 s), `-life-seed12-30s`): up to 8 leg posts in the flow (no
    leak, no blow-up, a lit wake), mind rewritten for page 4c (home off the bottom edge, dig in, feeding with the
    waves, braces, tumble, chill 55 to 170 s, sand ball `•`). Runs: hanging out plus chill 30 / 50 %, feed 37 / 18 %,
    dug in 21 / 10 %, home 0 / 14 %, startles 7 / 3 a minute. Budgets: frame +0.1 to 0.2 ms, mind and read-back
    0.14 to 0.16 ms met; allocation 1.6 KB a frame and the mind's 493 lines (weaver about 400) missed. Concerns: the
    parting round one-cell legs is hard to see; run-ups reach the strip at times; clips unwatched at full speed.
    Manager's check (frames once a second): dug in a wave washes over the eyes and it heaves out after; feeding
    follows the drain and dashes back from run-ups. Shown to the director.
    The director: "its claws and bosddy need more distinction also its coming out of burrow is fine but it pops ehen
    it goes it" (2026-12-13).
  - beach2n, claws apart from the body, digging in without a pop (`briefs/beach2n.md`): building (the same builder
    thread, fresh context). Claws break from the shell (a joint or gap, distinct tone or glyph), the spiders' way;
    digging in sinks over 1.5 to 2 s, sand covering cell by cell. A claws still, dig clips and a side-by-side.
    Built: beach-sketch @ 3ef6432 (done with concerns, `reports/beach2n.md`, `stills/crab-claws.png`, clips
    `crab2n-dig`, `-dig-side-by-side`, `-feed`): claw cells drawn the legs' way (dim tile, pale glyph), shell cells
    touching a claw left open as the joint; digging in 1.7 s (brace 1.0 s), legs kicking, sand covering cell by cell
    toward the eyes; the largest per-frame drop 101 -> 6 cells at 60 fps (14 at 15 fps). Mind, frame time and
    allocation unchanged. Concerns: claws over bright water read near white; the joint can be ragged mid-turn; the
    brace sinks in 1.0 s. Manager's check: at true brightness the claws are a little dimmer and a dark row opens
    between them and the shell; at rest and walking that row reads partly as a cut across the shell's front rather
    than as two separate claws. Shown to the director.
    The director: "nope maybe just a diff shade" (2026-12-13), of the claws. The digging in stays.
  - beach2o, the claws, just a different shade (`briefs/beach2o.md`): building (the same builder thread, fresh
    context). beach2n's joint and legs' look undone; the claws in their own shade, three candidates behind `?claws=`,
    a still, then stop for the director's pick.
    Stills built: beach-sketch @ 7593296 (done, `reports/beach2o.md`, `stills/crab-claw-shades.png`): beach2m's claw
    look back, only the claw cells tinted (blended by claw share at the edges): tan (default), cream, bone behind
    `?claws=`; `?claws=0` pixel-identical to beach2m; frame time unchanged; the dig kept. Manager's check: tan reads
    as claws clearly on sand and over water; cream reads on sand, near white over water; bone barely shows. Shown to
    the director to pick.
    The director: "bone" (2026-12-13). Bone the default; a 15 s clip in motion. Brief appended; sent.
    Built: beach-sketch @ 857d941 (done, `reports/beach2o.md`, `clips/crab2o-bone.mp4`, 15 s): bone the default,
    tan and cream behind `?claws=`. Shown to the director.
    The director: "cool" (2026-12-13). beach2m to 2o approved on the branch (beach-sketch @ 857d941).
    The director: "omly one crab aand what is the bloat/size of this habitat rn" (2026-12-13): one crab only, the
    second crab dropped. Sizes reported: runtime about 3,000 lines (water 1,384, crab body 1,142, mind 493) plus tests
    611; old `beach.html` and `crab.html` (2,541 lines) superseded; 784 MB of clips and 27 MB of stills on the branch.
    The director: "yes cleanup first then get back to me" (2026-12-13).
  - beach2p, clean up the beach sketch (`briefs/beach2p.md`): building (the same builder thread, fresh context). Old
    pages, the berm, unchosen claw looks and cameras, unused burrow code and fixed knobs removed; only approved clips
    and stills kept, the rest copied to an archive folder beside the repo (hash-checked) then deleted; no history
    rewrite (squash when it lands). Nothing visible changes (picture hashes against 857d941).
    Built: beach-sketch @ 177d040 (done, `reports/beach2p.md`): code 6,316 -> 3,692 lines (old pages gone, berm,
    unchosen claw shades and cameras, fixed knobs baked in; mind unchanged at 493); clips 75 -> 21 (784 -> 124 MB),
    stills 56 -> 7; branch tip 811 -> 130 MB; 103 files archived beside the repo, SHA-256 checked (manager saw the
    folder, 650 MB). Pictures, sim state, scenes and cellKinds identical to 857d941; frame time unchanged. Noticed:
    the tumble scene's setup finds no run-up on 857d941 either, so `crab2m-tumble.mp4` can't be remade from today's
    code. Shown to the director.
    The director: "ok" (2026-12-14) to the manager's recommendation: gestures next (plan section 4d).
  - beach2q, the gestures (`briefs/beach2q.md`): built, the sand flea and hold still in clips (was: stage 1, a still of the food in two looks (the same builder
    thread, fresh context). Then click offers food (on sand it stays, in the water the waves carry it in; the crab
    comes stop-start, picks, carries a piece off; hungry soon, full in its own time) and hold still (edges over,
    stays beside, bolts on a move), judged in 10 to 20 s clips and the live page.
    Stills built: beach-sketch @ 325e2b9 (done, `reports/beach2q.md`, `stills/crab-food.png`): the scrap as a few
    curled glyphs on dim tiles (about 8 x 6 cm), dark seaweed rgb(92, 84, 54) or pale kelp rgb(142, 134, 94)
    behind `?food=`; the ring of glow stirred in the sim itself (`uRing`); a fixed pool of 3 scraps. No black; water
    state, scenes and cell kinds identical to 177d040 (19 pixels differ by 1 level from the wider glyph atlas).
    Manager's look: kelp reads on dry sand at true brightness, dark seaweed barely does; both read on wet sand and in
    the ring; the picking pose is hard to read in a still. Shown to the director to pick.
    The director: "it doesnt even read as food", "like atleast a greenish color would help" (2026-12-14).
    Correction 1 (`briefs/beach2q.md`): redo the still in two greens (not cyan), same shapes, plus one column of a
    longer ragged strand without tiles; sent to the same run.
    Built: beach-sketch @ 743b72f (done, `reports/beach2q.md`, `stills/crab-food.png` true, `crab-food-lifted.png`):
    deep sea green rgb(50, 112, 60) and leaf green rgb(104, 168, 62) on the old shapes, and the leaf green as an
    18 x 9 cm strand without tiles (`?food=sea|leaf|strand`); no black; water and scenes identical to 177d040.
    Manager's look: both greens read as plant; the small tiled scraps still read as letters; the strand reads as a
    piece of seaweed, on sand and in the water. Shown to the director.
    The director: "take a step back" (2026-12-14). Manager: a still can't show food (the Web's fly reads by what it
    does and what the spider does to it), and ghost crabs hunt at night and barely eat seaweed; proposed a click
    drops a sand flea the crab hunts, judged in clips, no more stills. The director: "ko" (2026-12-14). Plan 4d
    updated; brief rewritten (seaweed dropped, ring kept); a fresh run of the same builder thread.
    The director: "stop once its done" (2026-12-14): when beach2q reports, show it and dispatch nothing further.
    Built: beach-sketch @ 55a905a (done with concerns, `reports/beach2q.md`, five clips `clips/crab2q-*.mp4`, 16 to
    18 s): the flea one pale glyph (ɕ, ' in the air), hops, flees, burrows after 30 to 60 s, carried by the swash
    and strands; the crab stalks, pounces (76 % caught), eats, about 3 fleas a meal; full it watches; hold still:
    beside the pointer 0.27 to 0.34 m off, bolts 0.07 s after a move. No click and no still pointer: water, scenes
    and pictures identical to 177d040 (atlas aside). Frame time, mind CPU and allocation unchanged. Concerns: clips
    not watched at full speed; the mind 493 -> 626 lines (plus crab-flea.js 132). Manager's look (frames): the flea
    is one small glyph, hard to spot in a still frame; motion is what has to carry it. Shown to the director;
    stopped per the director.
    The director opened the live page: "i dont want it to run away to much from the pointer but like also be curious"
    (2026-12-14). Manager's three changes: smaller flinches (only a fast swipe sends it home), curious on its own
    (watches, edges closer; comes over after about 1.5 s still and 4 s calm), a move while beside makes it hop back
    and watch, not bolt. The director: "ok go with all three" (2026-12-14).
  - beach2r, skittish but curious (`briefs/beach2r.md`): held (was building, the same builder thread, fresh context).
    The director: "aslo like the lie and soul of it shoul be emergent not predetermined" (2026-12-14). The brief's
    fixed numbers and scripted reactions are predetermined; held before more is built, plan in words to the director.
    Manager's plan: drives (fear, curiosity, hunger, familiarity) the crab follows; the moves stay as its vocabulary;
    the pointer first with a stop, then waves and food. The director: "the whole scene as a whole( in its essence
    not, dont think too depp about this)" (2026-12-14). beach2r closed (held at 55a905a, nothing built), superseded by beach2s.
  - beach2s, an emergent scene (`briefs/beach2s.md`, plan 4e): building (the same builder thread, fresh context), from 55a905a.
    Stop 1 built: beach-sketch @ ec02566 (done with concerns, `reports/beach2s.md`, clips `crab2s-gentle`, `-move`,
    `-flick`, 12 to 21 s): fear, curiosity and familiarity as continuous drives; it stops where they balance (22 cm
    while the pointer drifts, closing to about 18 cm when it rests); a fright sized by its peak (flinch, hop back,
    run); a fright costs familiarity, so it comes back less close; trust/beside, habit, bolt and the pointer's table
    rows gone. Concerns: frames only, not watched at full speed; the mind 626 -> 673 lines until stop 2. Shown to
    the director.
    Design talk (2026-12-15): another session, for the director, asked the builder (no edits) about attention
    before moving, recent experience changing risk, sand marks telling what happened; it found the crab sits at the
    lower edge and its own life hard to see. Builder's answer (thread, no commit): nerve already changes risk but
    doesn't show; marks already record walks, digs and feeds, add none; the eyes are noise and the 3 to 7 startles a
    minute at nothing hurt readability; first try: the eyes and then the body turn to whatever pulls hardest, so
    "looks, then goes" emerges; check by logging look-then-move in a 2-minute run. Proposed for stop 2; waiting on
    the director.
    The director, in the T3 thread "Project Overview" (Codex): "can you do some of the building?", then chose "Take
    over Stop 2 and build the crab's behavior" (2026-12-15). Stop 2 reassigned to that session; the original
    builder released from beach2s. Stop 2 brief appended (attention before moving, startles only from what it
    senses, the water, hunger and chill in the drives; frame and marks kept).
  - beach2s stop 2: approved 2026-12-15 at fae1c49 (Codex session in "Project Overview"), branch `beach2s-stop2` from ec02566 in its own
    worktree. Files: crab-mind.js, crab-flea.js, crab-body.html, crab-test.js, clips, `reports/beach2s.md`.
    Built: beach2s-stop2 @ 5654156 (done with concerns, `reports/beach2s.md` Stop 2, six clips `crab2s-life` 30 s,
    `-look`, `-feed`, `-chill`, `-caught`, `-hunt`): random alarms, the weighted task picker and the wave table gone;
    gaze tracks the strongest pull and the body follows after 120 ms; hunger against danger; a run-up's contact
    leaves caution (27 s scale); fleas hop toward damp sand. Mind 673 -> 616 lines. Startles 1.5 to 3 a minute, each
    from a flash, a wave or the pointer; 20/21 and 32/34 directed moves follow a look (lead about 0.5 s). Water hash
    matches ec02566; marks fade by 28 s; speed rule held; frame time and allocation unchanged within noise.
    Concerns: frames only, not watched at full speed; at the bottom 20 cm 49 to 61 % of the time; no natural tumble
    seen; the mind still over 400 lines. Shown to the director.
    The director, in "Build Beach Crab Behavior": "it like rotates to move then when it stops it rotates back to
    like flat, that looks wierd" (2026-12-15). Correction 1 (`briefs/beach2s.md`): keep the stance across stops,
    turn only on a deliberate change of attention, eased. Same builder, same branch, from 5654156.
    The director: "not just ghost crabs but a crab in general" (2026-12-15). Added to correction 1: it moves the way
    crabs in general do, sideways or diagonally with the body staying put, turning rarely and only for attention.
    Built: beach2s-stop2 @ 93a4650 (done with concerns, `reports/beach2s.md` correction 1, six clips replaced): no
    steering from travel direction and no idle turns; the eyes track first, after 0.4 s on a new target well off
    to the side the shell turns partway once, spring eased; braking keeps the stance. 0 turn-backs over 92 stops;
    6 and 7 turns in 2 minutes, peak 34 degrees a second. At the bottom 20 cm 28 to 47 % (was 49 to 61). Water hash
    unchanged; marks fade by 28 s; speed rule held. Concerns: frames only, not watched at full speed; allocation
    about 14 B a frame; mind 616 lines. Shown to the director.
    The director: "it should be limited to moving side ways if that is a real thing crab can only do" (2026-12-15).
    Manager: mainly sideways, diagonal too, forward/back only slow short shuffles; the director: "ok send it".
    Correction 2 (`briefs/beach2s.md`), same builder and branch, from 93a4650.
    Ruling (manager, 2026-12-15, builder asked): `crab-body.html` added to Files for a small final limit on the
    crab's own velocity only (the body's wander and acceleration can turn a diagonal forward); water drift, tumble
    and pose unchanged.
    The director: "also the tumbling spining around one it gets caught in the wave looked goofy" (2026-12-15).
    Correction 3: swept with the water, legs scrabbling, only a small eased yaw, no spinning; folded into the
    correction 2 run.
    Built: beach2s-stop2 @ 996b3c8 (done with concerns, `reports/beach2s.md` corrections 2 and 3, six clips): travel
    85 to 95 % diagonal, 5 to 14 % sideways, under 1 % forward/back (longest shuffle 1.3 cm); a catch carries it
    23 cm with a 3 degree turn, legs raking then planting. Concerns: at the bottom 20 cm 53 to 75 % (was 28 to 47);
    similar diagonals repeat; mind 616 -> 663 lines; frames only. Shown to the director.
    The director, in "Build Beach Crab Behavior": "yeah how would you make it feel less repetitive?", "deblaotdistill
    and deslop", "yeah do it" (2026-12-15). Correction 4: simpler decisions, longer pauses, fewer reversals,
    remembered patches, variable urgency, fewer pointless approaches; the mind smaller. Same builder, from 996b3c8.
    Built: beach2s-stop2 @ 9c2d5c9 (done with concerns, `reports/beach2s.md` correction 4, six clips): idle walk timer,
    random pauses, pointer dash cycle and per-frame give-up rolls removed; one-sided search on fresh sand, memory of
    the last patch, breaking off approaches. Reversals 4.5 to 5.5 -> 3.5 a minute, median pause 0.75 to 1 -> 1.5 s.
    Bottom 20 cm: seed 12 75 -> 39 %, seed 7 53 -> 74 %. Mind 663 -> 623 lines; frame time and allocation slightly
    down. Concerns: seed 7 still hugs the bottom; mind over 400; frames only. Shown to the director.
    The director: "yeah also he speds  almost all of the bew behavio clip like parallel to the bottom edge"
    (2026-12-15). Correction 5: the stance turns by sustained attention to patches and wave direction, so sideways
    travel also goes up and down the beach. Same builder, from 9c2d5c9.
    Built: beach2s-stop2 @ 5a71266 (done with concerns, `reports/beach2s.md` correction 5, six clips): it scouts,
    remembers the chosen patch's bearing, and after 0.4 s looking turns once, eased. Life clip shell flat 100 ->
    31 % of the time (median 19 degrees); path median 27 to 42 degrees; bottom 20 cm 21 / 57 / 37 % (life, seed 7,
    seed 12). Median pause 1.5 -> 2.5 to 4.9 s. Mind 623 -> 636 lines. Concerns: the shell stays within about 20
    degrees of level; seed 7 still often at the bottom; frames only. Shown to the director.
    The director: "allow bigger turns" (2026-12-15). Correction 6: the stance may turn up to about 90 degrees so the
    goal lies off its side; still by sustained attention, eased, rare. Same builder, from 5a71266.
    The director: "emergent behavior not scripted" (2026-12-15). Builder found four seeds open with nearly the same
    pivot (same dry patch, fixed search side); folding the live water edge and appetite into patch choice and
    readiness, within correction 6.
    Built: beach2s-stop2 @ fae1c49 (done with concerns, `reports/beach2s.md` correction 6, six clips): lines up the
    nearer side with the goal, up to a quarter turn; patch choice from the sensed waterline, memory, sand age,
    appetite and caution; four seeds now open differently (turns -77, +53, -44, +52 degrees). Shell p90 21 -> 31 to
    45 degrees. Concerns: bottom 20 cm up again, 53 to 62 %; mind 636 -> 664 lines; frames only. Shown to the
    director.
    The director: "cool", then "its good" (2026-12-15). Approved on the branch: beach2s-stop2 @ fae1c49 (beach2q to
    2s). Home stays just off the bottom edge. `beach2s-stop2` is now the sketch's tip (`beach-sketch` stays at
    ec02566; squash when the sketch lands). The stop 2 builder is done; nothing dispatched.
    The director: "cool what next", then "plan the beach move into the app"; mid-plan: "wait", "we need water animals
    also right?" (2026-12-15). Manager: the concept's ray and hatchlings; finish water life in the sketch before the
    port. The director: "ok plan the ray first", then "ok go" (2026-12-15). The port plan is paused.
  - beach2t, the ray in the shallows (`briefs/beach2t.md`): building (Codex, gpt-6.3-astra, own checkout), branch
    `beach2t` from fae1c49. The director: "use astra 6.3 for more complcated stuff" (2026-12-15); the Claude run
    was cancelled before any change (its worktree only fast-forwarded locally to fae1c49, nothing pushed).
    The director, in the beach2t thread: "we should be abot too see the manta a bit and like we can use the shark
    work as reference for its bulding" (2026-12-15). Correction 1: a manta whose body shows a little, built like the
    Ocean's sharks; the glow-only build kept at b8789e3 with its clips. Same builder, same branch.
    Built: beach2t @ e33a7be (done with concerns, `reports/beach2t.md`, clips `ray2t-life` 30 s, `-pass`, `-feed`,
    `-wash`, `-bolt`): a faint submerged manta (8-point spine, stiff disc, flexible tail, head lobes; body dimmer with
    depth, wingtips brightest) whose wing strokes stir the glow; drives: appetite, depth, fear; arrives every 2 to 6
    min (`VISITS` in ray.js), R calls one. No ray: water hash, pictures and crab runs identical to fae1c49. Frame
    time within noise; ray.js 91 lines. Concerns: frames only; shallowest 26.5 mm under its centre. Manager's look
    (one frame): reads as a glowing crescent with a dim body and tail. Shown to the director.
    The director: "not good,,,,, the movement, the flow behing too bright and not the right shape the , swimming all
    bad", then "one bigger step back" (2026-12-15). Manager: third time a creature was specced in words and built
    whole before a look; the manta is the wrong animal for shallows; at night in glowing water the sight is small
    fish streaks; reuse the Ocean's flocking. The director: "fish". beach2t closed (kept on `beach2t`; redone later).
  - beach2u, a fish school seen only by its glow (`briefs/beach2u.md`): building stage 1, a 10 s look clip (Codex,
    gpt-6.3-astra, own checkout), branch `beach2u` from fae1c49.
    The director: "but i liked the idea of a manta tho", then "ok fish first then manta" (2026-12-15). Queued after
    beach2u: the manta redone look-first (deeper water, diamond, slow wingbeats and glides, faint wingtip glow; a 10 s
    clip before any behaviour).
    beach2u stage 1 built: beach2u @ 8b33065 (`reports/beach2u.md`, `clips/beach2u-school.mp4`, 10 s): 26 fish of
    5 to 8 cm on the Ocean's model (blind spot, separation, alignment, cohesion), each burst stirring a narrow strip
    of glow, capped below the breaking crests, about 5 % left after 1 s; matched to bioluminescent-bay footage
    descriptions. No fish: water and crab runs identical to fae1c49; frame time unchanged; no allocation. Frames
    only. Manager's look (one frame): a faint band of short streaks near the top. Shown to the director.
    The director: "nah" (2026-12-15). Asked what's off (too faint / not fish / the idea); no answer yet.
    The director: "habd of to fresh thread" (2026-12-15): manager handoff committed (`handoffs/manager.md`); a fresh
    manager thread takes over; the old manager thread stops dispatching.
    Manager contact (2026-12-15): the T3 thread "ASCII Animals manager", id `mcp:52ef3c0f-087f-4974-87a3-71967eddb2dd`
    (agent-created). Report-ins go there. Waiting on the director's answer about the fish; nothing dispatched.
    The director: "too faint and doesnt read as fiseverything" (2026-12-15). Manager's look (frames every 2.5 s):
    faint bands of parallel dotted dashes, like rain hatching; no single fish, head or tail beat. Asked: redo the look
    once (each fish lit as its own body outline with a tail beat and a short bright wake, fewer and nearer, as
    bright as a crest) or drop the fish for the manta.
    The director: "1" (2026-12-15). Correction 1 (`briefs/beach2u.md`): 8 to 12 fish of 10 to 20 cm, each lit as its
    own outline, head brightest, tail beat, comet wake under 1 s, as bright as a crest; clip, one-fish zoom, sheet.
    Building (Codex gpt-6.3-astra, own checkout), same branch `beach2u`, from 8b33065.
    Built: beach2u @ 4e816d0 (stage 1, `reports/beach2u.md` Correction 1, clips `beach2u-school.mp4` 10 s,
    `beach2u-fish-zoom.mp4`, `beach2u-comparison.png`): ten fish of 15 to 20 cm, spindle body and forked tail lit in
    thirds of a tile, head at a bright crest's cyan, tail bend 1.45 to 3.55 beats a second, tapered wake, ~5 % left
    after 1 s. No fish: water and crab runs identical to fae1c49; frame time 2.0 -> 2.1 ms median; no allocation.
    Frames only. Manager's look (frames): each fish now reads, and the school turns as one; but the bodies are
    solid flat cyan, more drawn than glowing, and the thin forked tail behind a round head leans tadpole. Shown to the director.
    The director: "eww" (2026-12-15). Second failed look on the fish (review.restart): held, no more fixes. Manager
    recommends closing the fish and moving to the queued manta, look first. Asked the director.
    The director: "no but like why so bad"; manager's answer: no real reference (descriptions, then a look made up in
    words), v1 below the grid, v2 flat sprites outside the habitat's lit-glyph language and tadpole-shaped, judged
    from frames, and from above at night a fish is mostly the sparkle it stirs. The director: "ok go to the manta,
    reference first" (2026-12-15). beach2u closed (kept on `beach2u` @ 4e816d0).
  - beach2v, the manta, reference first: step 1, real references (from above, at night, glowing water, the
    wingbeat), gathered by the manager, shown to the director to pick one target frame. Step 2 (after the pick): one
    manta matched to it in a 10 s look clip, Codex gpt-6.3-astra, branch `beach2v` from fae1c49. `beach2t` as
    reference only.
    Step 1 gathered (manager): Commons photos, top-down "Manta Above"
    (https://commons.wikimedia.org/wiki/File:Manta_Above.JPG; the camera's own view: dark diamond, swept curved
    wings, two head lobes, a long thin tail), plus three from below or the side (BIOT 7413024568, Palmyra Atoll
    52922542711 and 53004279275); motion from the literature: stroke about 0.3 Hz, wingtip travel about 0.74 body
    lengths, glides with the wings still.
    Correction: Kona uses artificial feeding lights. Disregard the earlier inference about a glowing wake.
    Director: "thnk more", then "ok go" to studying a complete overhead stroke and glide and building the
    larger manta with its glow off. Manager checked Video S1 (https://www.mdpi.com/2504-446X/6/5/111).
    Built: [beach2v](../../briefs/beach2v.md), Codex gpt-6.3-astra, one 10 s pass only, for director review.
    Director: "use 6.3s video unstranding instaead of looking at frames". Use Video Understanding and
    motion measurements. Manager measured narrowest spans near 3.70, 7.67 and 11.88 s in S1.
    beach2v @ ab02b86 from fae1c49, reports/beach2v.md, clips/beach2v-pass.mp4. Director review pending.
    0.90 m span, 2.8 m camera with shore=0.3 (less sand). No added glow or wake. Disabled water matched.
    Builder measured folds at 3.80 and 7.72 s. Manager verified 600 distinct frames at 60 fps despite two
    browser playback drops. Video Understanding samples and continuous span check show the folds, but the
    outer wings still look stiff during the glide. No merge.
    Director on ab02b86: "still feels stiff like its just sliding across the screen and flat".
    Built [Correction 1](../../briefs/beach2v.md#correction-1--2026-12-15), Codex gpt-6.3-astra. Project curved
    wings into shaded cells, connect propulsion to the stroke, bank gently and trail the tail. Still unlit.
    beach2v @ ddd1fce, replacement beach2v-pass.mp4. Director review pending. Fold minima 3.67 and 7.63 s,
    speed 0.19–0.35 m/s. Disabled parity passed. Manager checked with Video Understanding and verified
    600 distinct frames despite two browser drops. The bank and tail arc show, lower wingtip remains faint.
    No merge.
    Director on ddd1fce: "wierd". Held after two passes. Awaiting clarification on shape or motion
    before any further work. No glow or behaviour added.
    Director: "almost there", "what do you think", "ok go". Reopened S1 and ddd1fce. The visible span
    contracts as a unit despite internal phase delay. Built [wing motion only](../../briefs/beach2v.md#restart--wing-motion-only)
    from ddd1fce, Codex gpt-6.3-astra. Let the tips curl and catch up. Keep size, speed and path. No glow.
    beach2v @ f7cd7ce, replacement beach2v-pass.mp4. Director review pending. Manager checked both
    reversals with Video Understanding. Tips follow the inner wing by about one second. Lower tip faint.
    Body and path matched over 600 steps. All 600 encoded frames distinct, two Chrome playback drops.
    Disabled water matched. No merge.
    Director on f7cd7ce: "wings bend too much or look like they do". Built
    [reduced bow](../../briefs/beach2v.md#wing-motion-correction--reduce-the-bow), Codex gpt-6.3-astra.
    Reduce the extra midwing sweep, keep the tip timing and path.
    beach2v @ b5b286d, replacement beach2v-pass.mp4. Retained as the motion base. Manager checked both strokes
    with Video Understanding. Midwing travel roughly halved. Tip vertices and body path identical, outer
    glyph rows peaked 4 and 2 frames earlier. Lower edge faint. Disabled water matched. No merge.
    Director: "ok better now thing of the fluid inreaction from begining no biases", then "ok go".
  - [beach2w](../../briefs/beach2w.md), built with Codex gpt-6.3-astra from b5b286d. Keep swimming fixed.
    Check a temporary current visualization against unforced water before adding sparse plankton flashes.
    Deliver the current test and the true-brightness pass separately. No merge.
    beach2w @ c9c27f9, reports/beach2w.md. Director review pending. Manager checked both 10 s clips with
    Video Understanding. In beach2w-flow.mp4 amber arrows show differences against unforced water. Eddies
    separate and drift at 5–6 s. In beach2w-pass.mp4 the flashes are faint and stay where triggered.
    2D approximation, no feedback to swimming. Body matched all 600 steps. Disabled parity passed.
    Chrome dropped one frame per playback, files complete.
    Director: "interesting", then "dont overdo it tho" on refining the glow. Built
    [subtle light refinement](../../briefs/beach2w.md#light-refinement--keep-it-subtle) from c9c27f9, Codex
    gpt-6.3-astra. Strongest swirls only. Keep swimming and water motion fixed.
    beach2w @ bba0beb, replacement beach2w-pass.mp4. Director review pending. Five extra flashes in 10 s
    (225 to 230), same peak and dark intervals. Water and swimming matched all 600 steps. Manager compared
    both passes with Video Understanding. No merge.
    Director: "i dont see anything", then "ok go" to small, faint patches that drift and fade.
    Built [drifting patches](../../briefs/beach2w.md#drifting-patches--bba0beb) from bba0beb with Codex
    gpt-6.3-astra. Keep the water and swimming fixed. Check visibility in the normal pass.
    beach2w @ 4a5d63a, replacement beach2w-pass.mp4. Director review pending. Manager checked with Video
    Understanding. Two patches visible at 5–6 s, lower patch drifts up and left and fades by 7 s.
    Natural shear also lights some water near the inflow. Water and swimming matched all 600 steps.
    No merge.
    Director: "ok better lets see it with the crab". Keep 4a5d63a as the combined preview base.
  - [beach2x](../../briefs/beach2x.md), built with Codex gpt-6.3-astra from 4a5d63a. Manta and crab
    together in one live simulation. Preview only, no new behavior or merge.
    beach2x @ 2b00717, reports/beach2x.md, beach2x-together.mp4. Director review pending. Combined view
    widened to 3.4 m so the surge leaves the crab in frame. Manager checked with Video Understanding.
    Crab moves through the breaker at 4–5 s, wake visible at 5–6 s. Solo modes matched. Clip 600 distinct
    frames at 60 fps with no playback drops. Live headless Chrome about 30 fps.
    Director: "let the manta be a bit dimmer". Built [Correction 1](../../briefs/beach2x.md#correction-1--slightly-dimmer-manta)
    from 2b00717 with Codex gpt-6.3-astra. Combined view only, about 10% dimmer skin. Keep wake and crab unchanged.
    beach2x @ 7fd837d, replacement beach2x-together.mp4. Director review pending. Skin luma down 9.81%.
    Pixels outside manta coverage matched before encoding. Manager checked with Video Understanding.
    Lower tip faint but visible. No merge.
  - [beach2y](../../briefs/beach2y.md), optional seabed shadow experiment from 7fd837d. Director: "try".
    Built with Codex gpt-6.3-astra, beach2y @ 17da86d, reports/beach2y.md, beach2y-shadow.mp4.
    Manager compared both clips with Video Understanding. Barely visible at 4–5 s below the lower fin.
    Mean luma drop 2.42/255 in sampled shadow cells. Director: "ok leave it off whats next".
    Closed without merge. Continue from the shadow-free beach2x @ 7fd837d.
  - Manta visits, director: "pln prep and dblchk". [Proposed plan](../../docs/plans/2026-12-15-manta-visits.md)
    from beach2x @ 7fd837d. Director on 16 Dec 2026: "ok go" to step 1.
  - [beach2z](../../briefs/beach2z.md), built with Codex gpt-6.3-astra from 7fd837d. Show two complete
    crossings, one each way. Currents, arrival timing and disturbances later. No merge.
    beach2z @ cffc98e, reports/beach2z.md. Director review pending. Manager checked both clips with
    Video Understanding. Seed 7 right, 13 left. Both enter and clear, light fades and no dry overlap.
    Scripted and solo modes matched. Live Chrome 60 fps, one playback drop on left, encodes intact.
    Clearance check skips the visit at 1800 × 1012. Review wide framing before expanding behavior.
    The director: "ok looks good, how do we fix the 16:9 issue" (2026-12-16). Manager's diagnosis: the 3.4 m frame
    keeps its width and 0.69 m of beach, so a shorter screen loses sea at the top: 1.22 m of sea at 16:9 against
    the 1.33 m the route needs (0.49 m below the top edge for the whole manta, 0.84 m off the still waterline for
    depth). 0.38 m of simulated sea lies above that screen's top. Proposed (`suggestion`): let the route use that
    water, the manta partly past the top edge on short screens, kept as low as depth allows; no visit only where
    almost none of it would show. Frame, crab size and beach unchanged. Asked the director.
    The director: "yeah it doesnt need to be that the manta is fully on screen , it with the crab going of screen
    will give the feeling that this is just a view at a part of a bigger world" (2026-12-16). Correction 1
    (`briefs/beach2z.md`): building (Codex gpt-6.3-astra, own checkout), branch `beach2z` from cffc98e.
    Built: beach2z @ 8b99b16 (done, `reports/beach2z.md` Correction 1, clips `beach2z-169.mp4`, `-169-left.mp4`):
    the deep limit now from the sim's inflow; at 1012 the centre runs 32 to 37 cm below the top, only the far wing
    crops; skips at 651 px tall and below. Six runs (1012, 1125, 1169, both seeds) cross with no dry glyph; 1169
    matches cffc98e at all 25 checkpoints; 60 fps live. Manager's look (frames): the far wing crosses the top edge
    early in the pass, the rest stays in view above the crab. Shown to the director.
    The director: "ok whats next" (2026-12-16): correction 1 accepted on the branch. Next per the visits plan:
    step 2, the water changes the visit (`docs/plans/2026-12-15-manta-visits.md`); plan shown, waiting on a go.
    The director: "ok goalso its notion is like linear and dont feel propelled" (2026-12-16). Step 2
    (`briefs/beach2z.md`): A, speed from the strokes (quick surge on the downstroke, coast under drag; today a constant
    base plus a symmetric bump), then B, the water changes the visit. Building (Codex gpt-6.3-astra, own checkout),
    branch `beach2z` from 8b99b16.
    Built: beach2z @ 474b5f6 (done, `reports/beach2z.md` Step 2, clips `beach2z-propel.mp4` beside 8b99b16,
    `-speed.png`, `-still`, `-against`, `-with`, `-breaker`): A, a 0.40 s surge on the downstroke (peaks 1.79 to
    1.90 x the glide minimum) then a drag coast to 0.18 m/s; same mean speed and cadence; each push sheds wake aft;
    glides hold their bearing. B, drift from a filtered strip 0.32 to 0.87 m ahead (capped 0.06 m/s alongshore):
    mean speed 0.205 against, 0.248 still, 0.292 with; the breaker nudges it. Six default crossings clean, replay and
    old modes match; 60 fps live on M5 Pro. Concern (manager): B runs a second water solve during a visit (the app's
    budget, slower GPUs untested). Manager's look (plot): a clear push and coast, the coast nearly linear. Shown to the director.
    The director: "the speed increase not smooth/natural enough" (2026-12-16). Step 2 correction 1
    (`briefs/beach2z.md`): the surge builds over the whole downstroke with no corner, some upstroke thrust, an eased
    coast, peak about 1.3 to 1.5 x. Building (Codex gpt-6.3-astra, own checkout), branch `beach2z` from 474b5f6.
    Built: beach2z @ e5411cd (done, `reports/beach2z.md` Step 2 correction 1, `beach2z-propel.mp4` 474b5f6 beside
    the new, `beach2z-speed.png`): speed rises over 1.50 s from the outer fins' reversal, peaks 1.35 to 1.44 x the
    0.214 m/s minimum, acceleration zero at both joins, eased coast; mean speed, cadence, drift and crab unchanged;
    both seeds clean at 1169, replay and old modes match, 60 fps live. Manager's look (plot): smooth swells, no
    corners. Noticed: a small kink in the fin velocity just after each downstroke starts (wing motion, pre-existing,
    not in scope). Shown to the director.
    The director: "take a step back", then "shits robotic" (2026-12-16). Held; nothing dispatched. Manager's step
    back: the manta is clockwork (strokes on a fixed seeded cadence and all the same, the route a sine curve
    steered to, the body rigid but for the wings), and the last two rounds tuned a speed curve by plot. Proposed:
    a real top-down swimming video beside ours first, then swimming from intent (it decides when and how hard to
    beat, one wing harder to turn), the sharks' way. Plan in words to the director; no build.
    After the S1 comparison the director said "yeah its turning is wierd, linear and not eased", then
    "ok go". Built [bank into the turn](../../briefs/beach2z.md#restart--bank-into-the-turn) with Codex
    gpt-6.3-astra on beach2z-turn from e5411cd. Wing and bank lead, then eased rotation and tail follow.
    Preserve forward propulsion. No other behaviour changes or merge.
    beach2z-turn @ 7477bb4. Director said "ok better whats next". Keep as the base for step 3.
    Manager checked both turns with Video Understanding.
    Director: "dblchk plan prep and chek again". [Step 3 preparation](../../docs/plans/2026-12-15-manta-visits.md#step-3-preparation--16-dec-2026)
    from 7477bb4. Director on 16 Dec 2026: "ok go".
    Compare 12.35–14.50 s in beach2z-turn.mp4 and 9.30–11.45 s in beach2z-turn-left.mp4.
    Bank leads heading change by 0.25 s. Forward speed matched without drift. Seeds 7 and 13 cleared
    at both heights, live 60 fps on M5 Pro. No merge.
  - [beach3a](../../briefs/beach3a.md), built with Codex gpt-6.3-astra from 7477bb4. First verify repeated
    visits with 2–6 minute intervals, then test one nearby swipe and recovery. No merge.
    beach3a @ 28a3767, reports/beach3a.md. Director review pending. Manager checked beach3a-visit.mp4
    and beach3a-swipe.mp4 with Video Understanding. Fast pass triggers one response at 9–11 s.
    Three full waits replayed, 161/146/138 s. All three rightward with varied routes, both directions
    tested separately. Live 60 fps on M5 Pro. Complete encodes, one comparison playback drop.
    Director on 28a3767: "the intraction is bad". Pointer response held. The swipe triggers a timed
    offshore dodge regardless of approach direction. Asked which part feels off. No change to visits.
    Director: "2 and 3" (scripted reaction and unnatural escape), then "ok go". Built
    [directional avoidance](../../briefs/beach3a.md#correction-1--directional-avoidance) with Codex gpt-6.3-astra
    from 28a3767. Let approach and clearance drive steering, stroke effort and recovery. No merge.
    beach3a @ eb86775, pending director review. Manager checked both comparisons with Video Understanding.
    Direct approaches deflected the swimmer in opposite directions by about 9 cm, near miss 1.6 cm.
    Previous modes and undisturbed crossing matched. Live 60 fps on M5 Pro. Both encodes complete,
    one frame dropped in Chrome comparison playback.
    Director on eb86775, "ok better whats next". Keep as tide base. Web sketch continues.
  - [beach3b](../../briefs/beach3b.md), built with Codex gpt-6.3-astra from beach3a @ eb86775.
    Cyril on 16 Dec 2026, "ok lets start with the tide", then "ok go". Approved 20-minute
    tide, 30 cm shoreline travel, fixed camera. Accelerated cycle and normal speed for review.
    beach3b @ 25a6f08, revision requested. Video Understanding checked both clips. 30.5 cm
    measured travel, eight wet crossings. Distant tracks may reappear on retreat. No merge.
    [Correction 1](../../briefs/beach3b.md#correction-1--lower-high-water-and-show-incoming-swell)
    built from 25a6f08 with Codex gpt-6.3-astra. Lower high water, hold low and fix abrupt wave onset.
    beach3b @ acd0981, revision requested. Manager checked both clips with Video Understanding.
    Swell visible at 1 s before foam at 2.5 s. Travel 20.64 cm, eight wet crossings. No merge.
    [Correction 2](../../briefs/beach3b.md#correction-2--quieter-incoming-swell) built from acd0981
    with Codex gpt-6.3-astra. Dim only the incoming swell, keep the approach visible.
    beach3b @ 48a2e72, revision requested. Manager checked high-c2 with Video Understanding.
    Pre-break glyph weight down 40%, lead 1.52 s. Raw foam identical, slight overlap shading difference.
    [Correction 3](../../briefs/beach3b.md#correction-3--thinner-swell-with-depth) built from 48a2e72
    with Codex gpt-6.3-astra. Slightly thinner, less flat incoming reflection.
    beach3b @ b8ed90b, revision requested. Manager checked high-c3 with Video Understanding.
    Width down 9%, peak within 1%, lead 1.52 s. Slight overlap shading difference persists.
    [Correction 4](../../briefs/beach3b.md#correction-4--broken-light-on-the-approaching-crest) built
    from b8ed90b with Codex gpt-6.3-astra. Night aerial reviewed. Thin irregular glints and a darker back.
    beach3b @ 3cda67a, retained as sand study base. Manager checked both waves with Video Understanding.
    First reflection 52% thinner, 1.27 s lead. Slight overlap shading difference persists.
  - [beach3c](../../briefs/beach3c.md), built from beach3b @ 3cda67a with Codex gpt-6.3-astra.
    Director said “ok go” to tracks and drying sand first. Verify wash after the crab leaves.
    beach3c @ 5b7c19c, palette revision requested. Manager checked both clips with Video Understanding.
    Test trail stays washed away at 8.5 s. Drying demo suppresses later waves at 12×. No merge.
    [Black sand A](../../briefs/beach3c.md#correction-1--black-sand-a) built from 5b7c19c with
    Codex gpt-6.3-astra. Director chose “keep it a”. Match the three low-tide previews.
    beach3c @ 01d4b0a. All three A views and tide-off controls matched pixel-for-pixel.
    Both live sizes averaged 60 fps. Selected palette on sketch branch only.
  - [beach3d](../../briefs/beach3d.md), built with Codex gpt-6.3-astra from beach3c @ 01d4b0a.
    Director “ok go” to a subtle backwash study. Manager watched the night aerial first.
    Use existing runnels, brief pools and occasional faint light in concentrated flow.
    beach3d @ 681f703, dry sand adjustment requested. Manager checked both clips with Video Understanding.
    Threads clearest left of crab at 4.3 s in retreat. Both clips 60 fps, live pacing variable under load.
    Metal median frame cost 7.0 to 9.7 ms. No merge.
    Director “ok go” to darken dry sand halfway back. beach3d @ 9dca883, #0E0D0E in tide mode.
    Chrome low tide steps 175, 330 and 425 changed only below row 909. Grain and sheen settings unchanged.
    Director chose the softened right-hand sand with original blacks restored. beach3d @ 136b221.
    beach3d-blacks.mp4 compares soft preview left to restored dry #050506 and wet #020406 right.
    Same high tide, seed 7, 4–10 s, 360 frames at 60 fps. Live cost of smoothing unmeasured.
    Seed 7 unattended 600 s from high tide, 59.99 fps average, two opposite visits.
    Crab fled or tumbled in 62 of 73 wave intervals. Director prioritized empty upper water.
  - [beach3e](../../briefs/beach3e.md), built with Codex gpt-6.3-astra from beach3d @ 136b221.
    Director “the top of the screen is extremely empty”, then “ok go” to open water first.
    Review quiet surface reflections and a crossing. Hold animal changes.
    beach3e @ fbda640, pending director review. Manager checked both clips with Video Understanding.
    Faint upper reflections visible at 2–6 s. Shore and animal paths matched. Short live tests only.
  - Next: the behaviour and life round (skittishness, critter life, uneven timing, the beach and the water), plan in
    words to the director first.
    Queued for the next round (behaviour and life), the director: "also crab interaction with the beach and with
    water" (2026-12-12): footprints and dug sand, the glow it stirs, dodging or being caught by a wave, wet sheen.
    Also queued, the director: "also like peorper small critter behiaviors and life motion of a vrab" (2026-12-12):
    quick darts and sudden stops, eye stalks flicking and swivelling, mouthparts and claws picking and wiping, legs
    shifting weight at rest, sideways scuttles of a few steps, never the same twice. Then "like its skitishness type things":
    skittishness is the core, startling at small things (a wave arriving, a sparkle, the pointer), freezing, darting
    off, peeking back. Then "also look linto like fuild sims interaction with crab": the crab in the water sim
    both ways (feet and body part the flow, wakes and foam at its legs; depth and flow at the crab read back so it
    senses, is pushed or tumbled, and stays wet). Folded into the round 2 plan.
  - Fact check: done, added to the concept (`docs/plans/2026-12-11-black-beach.md`, "Fact check"). Changes:
    shorter sparkles, glow only while stirred, bluer glow to judge, sets from wave groups; crab freeze is our
    choice, not sourced. For beach1's review, not sent to the builder (sliders cover it).
- Also the stuck pause after unlock: read the 3.1.1 log at the next one.

## 3.1.1 (from the history file)

- Stuck "Paused · Screen Locked" after unlock (the director, 2026-12-09; seen at 09:33 and 12:51, both after the
  display slept while locked). Proven: the 30 s re-check never ran while a menu was open (4m41s this morning).
  Refuted by a real Touch ID test: held-back notices (a backgrounded app heard the real lock and unlock in 0.2 s).
  Cause still unknown. PR #19 (hotfix-unlock @ cfbc4d6, 3.1.1): re-check in the common modes, lock-path logging,
  `.deliverImmediately` kept as a safeguard; Codex review: ship; 326 checks, CI green on b4a24bf. Merged and released
  as v3.1.1 (2026-12-09, the director: "ok go"). Next: read the log at the next stuck pause.

- Dropped from 3.1 by the freeze (2026-12-08): the research's live tests (system settings with no app first); the
  window-list occlusion backstop; the pf1 live reveal check and 25 vs 33 fps on the 100 Hz external; energy.sh
  cut, AppIdentity energy flags and the frame meter; the pointer trace removal after the banner re-test. Cheaper
  motion (slower or banded grass, tiles) is a 3.2 design question for the director's eye.
- lean-l3 noticed: after a relayout a leaving butterfly can stay off screen up to ~3 s; the gap-corner chord;
  pf1 noticed 2 (handlers on frames queued before the first callback).

- a1, deferred by the director's scope call (2026-11-21): findings 3 (sleep, lock, held frames), 6 (display
  relayout), 7 (GPU backpressure, presented frames), 8 (identity and migration side effects), 9 (pacing), and the
  rest of 10 (login approval, hotkey status, theme refresh, locale).
- a2: desktop eligibility, presented-frame counts and pacing as one owner with a1 6, 7, 9 (a2 findings 1-3);
  Settings and About previews' lifecycle (4-5); renderer resources and the Ocean path (5, 6, 9); Web and Meadow
  painters under byte-equality checks (7, 8); the live attribution of the Meadow's WindowServer gap with the
  director; option A (a deadline-driven display link) trialled after eligibility. Later, the director's product
  calls: B, E, H, G.
- Trimmed from the 3.1 briefs (2026-11-21): the reminder checkpoint write; r2's stale-job stage checks.
- r2 rebuild review (review-r2-r2 @ 08884b3), none in normal use: a 3.0 still named for one display but shown on
  another restores that display's original; a Space switch mid-render can show the planned file before it is
  replaced; with the restore table already lost, a still stays in place.
- r2 re-check (review-r2-r3 @ 26fbe17), none in normal use: with blocked paths, staging the Sharks stills can fail
  open or a put-back can leave the old file missing, its backup replaceable by a second hand-over and read as a 3.0
  still; a rollback to 3.0 lets old settings mask the newer file table.
- r2 fix round 2 re-check (review-r2-r4 @ d5340ef): going back to Sharks after the hand-over, letting it cover a
  newer wallpaper, then quitting it before reopening Animals can put the older copy back on a hidden Space.
- r2 finding 4 (a force quit between saving the original and setting the still), if the rebuild leaves it.
- r3 finding 7 (cleanup on the main thread after the split).
- r3 privacy re-check (review-r3-r3 @ 8ade43f), none in normal use: a rollback to 3.0 and back can admit old-format
  log text; a write cut exactly at a multi-line entry's inner newline passes as complete; a failed trash of a Sharks
  copy on a named volume can put the volume name in the handover's log line.
- t11 minor: Reduce Motion turned on during the tour's pointer or splash step leaves that step's words over a still.
- The WhatsNewCard debug probe (about 380 lines) moved out; one copy of `air-flowers.json`; `Tools/energy.sh` cut
  to the modes still used.

## After the release tag (approved 2026-11-25)

- Delete the local branches merged into main or a join head with `git branch -d`, from a list regenerated then.
  The unmerged superseded branches stay; ask the director about them.

## Noticed (still open)


- Source comments and `Sources/OceanChecks/Fixtures/README.md` still point at `meadow-sketch` @ 4e1b869; they can
  point at `Tools/meadow-sketch/` with the next task that touches them.
- The allocation checks' tracker crashes the run instead of reporting a FAIL; fix with the next task in the checks'
  helper.
