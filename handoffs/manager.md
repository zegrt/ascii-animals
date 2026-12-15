# Manager handoff

Updated: 2026-12-15 (the director: "habd of to fresh thread"; the old manager thread stops dispatching)
Resume: a fresh T3 manager thread for this project (the old one, compacted 2026-11-27 to 2026-12-13, is retired)
Finished:
- 3.1, 3.1.1, 3.1.2 released.
- The beach sketch, approved on its branch through beach2s: the water, breaking waves, the 2.8 m frame, one crab
  (drives: fear, curiosity, hunger, familiarity; sideways gait; no spin in a tumble), the sand flea (click), hold
  still. Approved tip: `beach2s-stop2` @ fae1c49 ("its good", 2026-12-15). `beach-sketch` is at ec02566 (older).
  Squash when the sketch lands on main.
In progress:
- beach2u, a fish school seen only by its glow (`briefs/beach2u.md`), stage 1 built at `beach2u` @ 8b33065 (Codex
  gpt-6.3-astra, own worktree). The director: "nah". The manager asked what's off (too faint / doesn't read as fish /
  the idea itself); no answer yet. If 1 or 2: brighter, longer comet-like streaks so each path and the school's turns
  read. If 3: go to the manta.
- Queued: the manta redone look-first (the director liked the idea; "ok fish first then manta"): deeper water only,
  a wide diamond with head lobes and a whip tail, slow wingbeats with long glides, wings narrowing and widening, body
  steady, only a faint wingtip stir; a 10 s look clip before any behaviour. The first try (`beach2t`, e33a7be, built
  from the sharks' spine) was rejected: "the movement, the flow behing too bright and not the right shape ...
  swimming all bad".
- Paused: the plan to move the beach into the app (Swift; the water sim needs new Metal passes; several screens per
  the concept; light and calm themes; settings; budget no more than the Ocean). Resume after the water life.
Next: the director's answer on the fish.

<!-- Board: WORKBOARD.md on main, beach section (rows beach2q to beach2u). Plans: docs/plans/2026-12-11-black-beach.md
(concept), docs/plans/2026-12-12-crab-life.md (4c frame, 4d gestures, 4e emergent, 8 lean).
Builders: complicated work on Codex gpt-6.3-astra (the director: "use astra 6.3 for more complcated stuff");
delegate_task with isolation worktree, each task on its own branch from the approved tip fae1c49. The original
Claude builder thread (beach1) and the Codex session "Build Beach Crab Behavior" are both done and idle.
Process lessons from this stretch: judge creatures in motion with a short look clip before building behaviour;
check against the real animal; don't stack mechanisms; keep messages to the director short ("dont get distracted or
cloged up"). Standing: no merge without the director; push with the gh credential helper; scan for private strings
before every push; never push to the frozen sharks remote. -->
