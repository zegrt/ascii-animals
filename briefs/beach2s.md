# Brief beach2s: an emergent scene (drives, not scripts)

Size: Content (the director, 2026-12-14: "aslo like the lie and soul of it shoul be emergent not predetermined",
then "the whole scene as a whole( in its essence not, dont think too depp about this)")
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, from its tip 55a905a (beach2r built nothing).
Page: `docs/plans/2026-12-12-crab-life.md` on main, section 4e (new), with 1 to 8. Read it whole first.
Replaces beach2r (held): its intent stays (skittish but curious, not running away too much), its fixed numbers go.

## Why
The crab's mind is a script: each situation has a set response, and only random rolls make it vary. Nothing it lives
through changes it. The director wants the life of the whole scene to emerge, in essence, without overthinking it.

## Build: keep it simple
- **A few drives in the crab**, each rising and falling continuously with what it senses and what happened:
  fear (speed, closeness, something coming at it, water), curiosity (something new: the pointer still or gentle, a
  flea, a sparkle; fades as it gets familiar), hunger (rises with time, falls with food), and familiarity with the
  pointer (grows when it's near and nothing bad happens, shrinks with each fright).
- **It goes where they pull:** toward what it's curious about or hungry for, away from what it fears. How close it
  comes to the pointer is where they balance, never a set distance. Hopping back on a move and returning, flinches,
  getting bolder over a session, feeding with the waves, chill after eating: these should fall out of the drives,
  not be scripted one by one.
- **The body's moves stay as its vocabulary** (dash, freeze, sidestep, dig in, heave out, eat, groom, the eyes).
  The drives pick what and when; the moves are how.
- **The flea the same way, lighter:** it hops toward wet sand and away from what's near, no script.
- **The water is already physics;** leave it.
- Fewer special cases than today. Expect the mind to get smaller. Seeded runs stay repeatable.

## Stop 1: the pointer first
Build the drives with the pointer in them and show 2 or 3 short clips (10 to 20 s, 2.8 m, true brightness,
scripted pointer with an arrow drawn): a gentle pointer (watches, edges in), a still one (comes close, closer over
time), a move then stop (backs off, returns), a fast flick (runs). Commit, push,
`report in: beach2s, stop 1, beach-sketch @ <hash>`, and wait.

## Then (after the director has seen stop 1)
Waves, fleas, hunger and chill in the same drives. Short clips: a stretch of ordinary life, feeding with the waves,
a flea hunt; one 30 s unscripted excerpt; each next to today's (55a905a) where it helps.

## Measure (light)
Frame time, the mind's CPU and allocation against 55a905a; line counts before and after. Time shares over the two
2-minute seeded runs (hang out, feed, dug in, home, near the pointer), logged, not as clips.

## Checks
- The behaviour is expected to change; judge by eye, not hashes. The water's state hash with the crab and pointer
  off must still match 55a905a.
- No black on screen; nothing it digs stays past about 30 s.
- If you can't watch the clips at full speed, say so; the director will.

## Rules
Only `Tools/beach-sketch/` files, clips and `reports/beach2s.md`. No app code. Don't launch the app or touch the
wallpaper, ~/Applications or the app's defaults. No local paths, names or emails. Clips under 50 MB. Port 8766 is a
server for the director; leave it.

## Output and done when
Stop 1: `report in: beach2s, stop 1, beach-sketch @ <hash>`. Then commit and push on `beach-sketch`; end with
`report in: beach2s, <status>, beach-sketch @ <hash>`.

## Stop 2 (reassigned, 2026-12-15)
The director, in the T3 thread "Project Overview" (Codex): "can you do some of the building?", then chose "Take over
Stop 2 and build the crab's behavior". Stop 2 is built there. The original builder is released from beach2s.
Branch: `beach2s-stop2`, new, from ec02566, in its own worktree (`git worktree add ../ascii-sharks-wallpaper-beach2s
-b beach2s-stop2 ec02566`); never switch branches in the shared project folder. Push only that branch.

Build, in the same drives as stop 1 (section 4e):
1. **Attention before moving:** the eyes, then the body, turn to whatever pulls hardest right now: the draining
   edge when hungry, a run-up as fear rises, a flash or sparkle, a flea, the pointer. The body moves only once that
   pull is strong enough, so "looks, then goes" and hesitation fall out of it. The eyes wander only when nothing pulls.
2. **Startles only from something sensed:** a sparkle, a flash, a run-up felt coming, the pointer. No unprompted
   startles (today 3 to 7 a minute from a random alarm).
3. **The water in the drives:** a run-up coming is fear; a run-up that catches or tumbles it makes it warier of the
   edge for a while, the way a fright with the pointer costs familiarity. Feeding with the waves comes from hunger
   against that fear, not the wave table.
4. **Hunger and chill in the drives:** hunger pulls it up the wet sand to feed; a hungry crab takes more risk near
   the water; fed, it chills (grooms, rests, sits dug in) and hunger returns slowly, varying. Hunger also weighs
   against curiosity, so a hungry crab doesn't leave a good feed for the pointer.
5. **The flea the same way, lighter:** hops toward wet sand and away from what's near; the hunt from hunger.
6. Replace the old script (`choose()`'s weighted picks, the wave table and its timers) with the drives where they
   cover it; keep the moves (dash, freeze, sidestep, dig in, heave out, eat, groom, the eyes) as the vocabulary.
   Expect the mind to get smaller than 673 lines.
Kept: the frame (2.8 m, the dry strip about one crab tall, home just off the bottom edge), the water, the speed rule,
the sand marks as they are (add none), the look. Changing any of those is a separate decision for the director.

Show: short clips, 10 to 20 s, 2.8 m, true brightness: a look-then-go moment, feeding with the waves, being caught by
a run-up and warier after, chill after a feed, a flea hunt; one 30 s unscripted excerpt with waves (the main
judgement), each next to ec02566 where it helps. Live page as before.

Measure: frame time median and p95, the mind's CPU per frame and allocation per frame against ec02566; line counts
before and after; over the two 2-minute seeded runs (seeds 7 and 12, scripted cursor as in the plan): time shares
(hang out, feed, dug in, home, near the pointer, at the bottom edge), startles a minute and what caused each, and
look-then-move (share of moves preceded by a look at their target, and the lag).

Checks: the water's state hash with the crab and pointer off matches ec02566 (`swash-test.html` untouched); no black
on screen; nothing dug stays past about 30 s; seeded runs repeat state for state; no exceptions over the two
2-minute runs and the flea scenes. Judge by eye, not hashes, for the crab. If you can't watch the clips at full
speed, say so.

Files: `Tools/beach-sketch/crab-mind.js`, `crab-flea.js`, `crab-body.html`, `crab-test.js`, new clips under
`Tools/beach-sketch/clips/`, `reports/beach2s.md` (append a "Stop 2" section). Not `swash-test.html`, no app code.
Rules: don't launch the app or touch the wallpaper, ~/Applications or the app's defaults; no local paths, names or
emails in committed files; clips under 50 MB; no history rewrite or force push.
Output: commit and push on `beach2s-stop2`; end with `report in: beach2s, <status>, beach2s-stop2 @ <hash>` to the
manager thread.

## Stop 2, correction 1 (the director, 2026-12-15)
The director, in the T3 thread "Build Beach Crab Behavior": "it like rotates to move then when it stops it rotates back
to  like flat, that looks wierd". The stop 2 builder found `plan()` switches from sideways to absolute attention
below 0.05 m/s. Fix: the body keeps its stance when it stops; it turns only for a deliberate change of attention
(a stronger pull somewhere else), eased, never a snap back to facing the sea just because it stopped.
On `beach2s-stop2` from 5654156. Files: `crab-mind.js`, `crab-test.js`, the stop 2 clips re-encoded where the stops
show (at least `crab2s-life`), `reports/beach2s.md` (append "Stop 2, correction 1"). Checks as stop 2, plus: over the
two 2-minute runs, count body turns at a stop with no change of attention target (expect none), and the largest turn
rate. End with `report in: beach2s, <status>, beach2s-stop2 @ <hash>`.
Addition (the director, 2026-12-15): "not just ghost crabs but a crab in general". Move it the way crabs in general
move: sideways or diagonally in any direction with the body staying put, not swinging the body to face where it
goes. The body turns rarely, slowly, and only for attention. Draw from how crabs in general behave, not only ghost
crab facts.

## Stop 2, correction 2 (the director, 2026-12-15)
The director: "it should be limited to moving side ways if that is a real thing crab can only do", then "ok send it" to
the manager's answer: true crabs move mainly sideways (leg joints), diagonally too; forward and back only as slow,
short shuffles. So:
- All real travel, and every fast move, is sideways or diagonal-sideways (the sideways part dominant).
- Straight forward or back only as short, slow shuffles of a few centimetres.
- To reach somewhere straight ahead or behind, it angles its sideways path, or turns once (slowly, as correction 1)
  and then goes sideways.
On `beach2s-stop2` from 93a4650. Files: `crab-mind.js`, `crab-test.js`, the clips where travel shows (at least
`crab2s-life`), `reports/beach2s.md` (append "Stop 2, correction 2"). Checks as correction 1, plus: over the two
2-minute runs, the share of travel distance by direction relative to the body (sideways, diagonal, forward/back) and
the longest forward/back move. End with `report in: beach2s, <status>, beach2s-stop2 @ <hash>`.

## Stop 2, correction 3 (the director, 2026-12-15)
The director: "also the tumbling spining around one it gets caught in the wave looked goofy". When a run-up catches
it: swept along with the water, legs splayed and scrabbling for grip, the body yawing only a little (a partial turn
at most, eased), then it digs its legs in and stops; no spinning round. Folded into correction 2's run (same files,
including `crab-body.html` for the tumble's pose); re-encode `crab2s-caught`. Report the largest body turn during a
tumble.

## Stop 2, correction 4 (the director, 2026-12-15)
The director, in "Build Beach Crab Behavior": "yeah how would you make it feel less repetitive?", "deblaotdistill and
deslop", then "yeah do it" to the builder's list: simpler decisions, longer watchful pauses, fewer reversals,
remembering searched patches, variable urgency, dropping uninteresting approaches. Distill means doing it with less:
replace mechanisms, don't stack them; the mind should come out smaller than 663 lines (the goal is about 400).
On `beach2s-stop2` from 996b3c8. Files: `crab-mind.js`, `crab-test.js`, the affected stop 2 clips (at least
`crab2s-life`), `reports/beach2s.md` (append "Stop 2, correction 4"). Checks as correction 3, plus a repetition
comparison against 996b3c8 (e.g. path and heading variety, reversals a minute, pause lengths, revisits) and the
bottom-20 cm share (53 to 75 % at 996b3c8). End with `report in: beach2s, <status>, beach2s-stop2 @ <hash>`.

## Stop 2, correction 5 (the director, 2026-12-15)
The director, on 9c2d5c9's life clip: "yeah also he speds  almost all of the bew behavio clip like parallel to the
bottom edge". Body facing the sea plus sideways travel keeps it running along the strip. Fix: its stance turns, by
sustained attention to real things (the patch it means to work, the wave's direction), so its sideways travel can go
up and down the beach too. Keep the sideways gait, no turn-backs at stops, no arbitrary turns. On `beach2s-stop2`
from 9c2d5c9. Same files and checks as correction 4, plus over the same life clip and both 2-minute runs: shell angle
and path angle spread against 9c2d5c9, and the bottom-20 cm share. End with
`report in: beach2s, <status>, beach2s-stop2 @ <hash>`.

## Stop 2, correction 6 (the director, 2026-12-15)
The director: "allow bigger turns" (on 5a71266, where the shell stays within about 20 degrees of level). Let the
stance turn as far as it needs, up to about 90 degrees, so the place it means to go lies off its side and its
sideways travel heads there, the way a real crab lines up a run. Still only by sustained attention, eased, rare; no
turn-backs at stops, no spinning, sideways gait kept. On `beach2s-stop2` from 5a71266. Same files and checks as
correction 5 (shell and path angle spread, bottom-20 cm share, against 5a71266). End with
`report in: beach2s, <status>, beach2s-stop2 @ <hash>`.
