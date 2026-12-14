# Report beach2s, stop 1: the pointer in the drives

Status: done with concerns (stop 1 of 2). Concerns: the clips were checked as frame sheets, not watched at full
speed; the mind is 21 code lines bigger, not smaller, until stop 2 folds the water, fleas and hunger in.
Board commit: 1651e90
Work commit: the commit that adds this report on `beach-sketch` (parent 55a905a).
Files changed: `Tools/beach-sketch/crab-mind.js`, `crab-body.html` (two dead pointer lines out), `crab-test.js`,
  `clips/crab2s-{gentle,move,flick}.mp4` and `.log.json`, this report. Nothing outside Files; `swash-test.html`
  untouched, so the water is as it was.
Observed before editing: 55a905a in headless Chrome, `crabTest.gesture('move')`: trust 6.0 s, beside 9.3 s, startle,
  step back, beside again, then the scripted 12 pt move at 13.35 s and flee 0.07 s later.

## Show (seed 12 from 30 s, 2.8 m camera, true brightness, 1800 × 1169, 60 fps, the pointer drawn as an arrow)
Seed 12 from 30 s is used because no run-up reaches the strip for 22 s there. On seed 7 a run-up landed in every
window tried, at 13 cm and at 8 cm above the bottom edge.
- `clips/crab2s-gentle.mp4` (20 s): gentle, then still. The pointer drifts slowly over the sand and stops at 11 s.
  - From about 1.3 s the crab turns its body and eyes to it (curiosity rising), and goes to it at 3.0 s, stop-start.
  - While the pointer drifts, the crab keeps about 22 cm off, because a moving pointer keeps fear at about 0.08.
  - Once it rests, fear falls and the balance point closes in: 0.27 → 0.18 m. At the end the crab is 20 cm off.
  - A glow flash nearby at 8 s gives a flinch (the water's own, not scripted).
- `clips/crab2s-move.mp4` (21 s): still, a move, then still.
  - The pointer glides in and stops at 3.3 s. The crab goes to it at 3.2 s.
  - It is beside it at 0.19 m by about 8 s, and the balance point closes to 0.19 m.
  - At 12.7 s the pointer moves 12 cm in 0.25 s. Fear peaks at 0.34: a hop back to 0.40 m (12.9 s).
  - It watches. As fear decays (0.37 → 0.02 over 7 s) it comes back stop-start: 0.28, 0.25, 0.23, then 0.21 m at
    21 s. It is not as close as before, because the fright cost it familiarity (0.21 → 0.17).
- `clips/crab2s-flick.mp4` (12 s): the same start. Once it has sat by the pointer 2 s (9.7 s), the pointer swipes
  50 cm across it in 0.3 s. Fear 1.0: it runs home off the bottom edge (9.85 s) and is gone by 11.35 s.
- Each `.log.json` has the states, the track, the events that fired (`events`: table events and frights with size),
  and the drives every 0.25 s (`drives`: distance, fear, curiosity, familiarity, balance distance, nerve).
- Reproduce: serve `Tools/beach-sketch/`, open `crab-body.html?test=1&ui=0&seed=12`, then run
  `await crabTest.pointer('gentle' | 'still' | 'move' | 'flick', 'name-to-encode')`.
- Live page: move the pointer gently or hold it still on the sand to see the same drives with the real pointer.

## What was built (`crab-mind.js`, the page's 4e, the pointer only)
- **Drives** (`drives()`, each 0 to 1, continuous):
  - **Fear** = pointer motion (its speed plus how fast it comes at the crab, full at 1.2 m/s) × nearness
    (e^(−d / 0.35 m)) × 1.5, less with familiarity, more when nervous. It jumps at once and decays over
    1.5 to 5.5 s, slower when nervous.
  - **Curiosity:** a slow or still pointer on the beach within 1.3 m, more the nearer. It rises over about 1.2 s and
    falls over about 4 s. It wears off with boredom, which grows while the crab sits by the pointer (about 2.5 min)
    and fades away from it.
  - **Familiarity** grows while the crab is within 0.6 m and calm (about 20 s scale). Each fright cuts it by up to
    60 %, and it fades over about 10 min without the pointer.
- **A fright** (`fright()`) is fear rising 0.12 above what it has already reacted to. After 0.05 to 0.12 s reaction
  time, it is sized by the peak:
  - a flinch (the startle move);
  - over 0.25, a hop back away from the pointer, 6 cm + 0.6 × peak;
  - over 0.5, a run (home if near the edge, else away). Cut off from home, the threat stance instead.
  - Dug in, it stays down. Each fright costs familiarity and adds nerve.
- **Where it stops is where the pulls balance:** balance = √(wariness / curiosity), with wariness = 0.004 +
  0.03 × (1 − familiarity) + 0.2 × fear + 0.03 × motion, clamped 0.13 to 1.2 m.
  - From further off it comes in stop-start, with longer freezes when warier or less curious.
  - Too close, it sidesteps back. At the balance, it lives its small life.
  - It leaves when curiosity runs out.
- **Gone:**
  - the trust and beside states, the 10 s calm gate, the fixed 0.23 to 0.38 m stopping distances;
  - habit, `bolt()`, the 5 pt move rule;
  - the table's three pointer rows (near, far, between), "still right there when the freeze ends, it hides";
  - the host's still-pointer timer.
  - One `curious` state replaces trust and beside. Its moves are the existing vocabulary.

## Checks run
- Deterministic: each clip's encoded run matches its dry run of the same seed, state for state.
- Frame sheets (crops ×2.2) at key moments of each clip: watching, edging in, beside, mid-hop, returning, running.
- No exceptions with `crabTest.gesture('catch')` (stalk, pounce, eat as before).
- Also no exceptions in a 120 s seed 7 run with the old far and near passes:
  - Near and fast (74 s): it runs home.
  - Far and slow (28 s): it flinches, then turns curious and goes over. Before, its eyes only followed. This is
    4e's gentle pointer.
  - Shares: curious 11 %, reaction 16 %, 5.5 startles and 1 scare a minute.
- Water untouched (`swash-test.html` not changed), so its state hash with the crab and pointer off is 55a905a's by
  construction. The hash run itself is left for the final stop with the other measures.
- Line counts, 55a905a → now:
  - `crab-mind.js`: 626 → 673 lines (code alone 515 → 536);
  - `crab-test.js`: 668 → 700;
  - `crab-body.html`: 1238 → 1236.
- Not run at stop 1 (brief: at the end): frame time, mind CPU and allocation, the 2-minute time shares.

Target check: headless Chrome (WebGL over Metal, this Mac), not the app. The clips have not been watched at full
speed, only as frame sheets; the director will watch them.

Rulings:
- **Scenes on seed 12 at 30 s,** so the pointer is shown without run-ups landing mid-scene. Cost if wrong: one URL
  parameter.
- **The move is 12 cm in 0.25 s,** not beach2q's 12 pt. A 9 cm move peaked at fear 0.248, just under a hop: a
  flinch. Smaller moves flinch, bigger ones hop, a flick runs. That is the drives, not a script.
- **A slow pointer anywhere near now draws it over,** not only the eyes (section 2's "far or slow: at most the
  eyes turn" was the old script). Boredom keeps it from staying forever.
- **Hunger is not in the curiosity yet** (stop 2). A hungry crab can leave a feed for the pointer.

Suggestions: none.
Noticed: none.
Pushed and clean: yes (see the commit).
