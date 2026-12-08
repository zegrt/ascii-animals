# Brief lm: the Meadow, judged by eye (the last lean sprint)

Size: Content. Branch `lean-lm` made from lean-l3 @ 89e83ce. Worktree: given in the dispatch message.
Why: the director, 2026-12-08, after the manager's step back ("take a step back", then "ok" to its recommendation).
Sprints 1–3 cut ~6%; the Meadow stopped at 5,540 lines because byte-identical frames forbid any change to the order
of its arithmetic or random draws. That rule was the manager's, not the director's: the director judges the
animals by eye. Sprints 4 and 5 are dropped; their small trims fold into the performance work.

## Do
1. **Simplify the Meadow** (`Sources/OceanKit/Meadow`, 5,540 lines) toward **4,600 or less**. Keep what the director
   sees and the sketch does: the species and their look, wing beats, flight, landing on flowers and the pointer, the
   flowers and their growth, the breeze and stir, the click limit of 12, the screens and gaps. Free to change: the
   order of arithmetic and random draws, term-for-term copies of the sketch that can be said more simply, caches that
   don't pay for themselves. Keep the CPU at or under today's (`OceanTool bench --desk --habitat meadow`).
2. **The Meadow's checks** (1,704 lines) to **about 1,000**, guarding only what can hurt a user: no crash or
   non-finite value on any input, butterflies and flowers stay where they belong, the cap of 12, every screen starts
   and keeps its meadow, other habitats unaffected, CPU and allocations. Checks that pin a tuning number or the
   sketch's exact arithmetic go (list them). Keep one sketch replay as a coarse guard (the director's call 3): its
   tolerances set from what the eye can see, written next to it.
3. **The reference:** the Ocean's and the Web's golden groups and the timelines stay byte-identical (this sprint
   doesn't touch them). The Meadow's golden cases are re-recorded only after the director approves the films; until
   then `golden.sh full` is expected to differ only in Meadow cases, and the report lists which.

## Proof
- **Films for the director** (the checkpoint): before (89e83ce) and after side by side, 20 s each, the same seeds
  and the Meadow script's pointer and clicks: laptop 1800×1169 and the two-screen desk, dark and light. A chaotic
  sim drifts apart after a few seconds even from a rounding change, so the films are judged as "the same meadow",
  not the same pixels.
- **A short table** beside the films, before and after over 60 s: butterflies on screen, landings per minute, mean
  flight speed, flowers alive, CPU per second.
- Ocean and Web golden groups and timelines identical; `swift build`; OceanChecks with the GPU and with
  `OCEAN_SKIP_GPU=1`; `ENERGY_DRY=1 Tools/energy.sh selftest`; CI's Swift 6.3.3 rules (explicit types, named check
  functions).
- Report `reports/lm.md`, one page: the ledger, the table, the films' location (scratch, outside the repo), the checks
  that went.

## Review
One blind Codex review. Findings a user would hit in normal use (a crash, a visible fault, other habitats changed,
CPU up) go to the one fix round; everything else is listed under Noticed for 3.1.1, not fixed.

End with `report in: lm, <status>, <branch @ commit>` to the manager. Write no summary.
