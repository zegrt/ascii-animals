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

## Stop 2

Status: done with concerns. Board 945b505. Work is the commit adding this section on beach2s-stop2 from ec02566.
Files: crab-mind.js (673 → 616 lines), crab-flea.js (132 → 137), crab-body.html (1236 → 1238),
crab-test.js (700 → 748), six clips and this report. Frame, water solver, marks and app unchanged.

Before editing, seed 7 on ec02566 foraged at 2 s and startled at 4.93 s. Its random alarms, weighted task
picker and wave response table are gone. The eyes now track the strongest stimulus. The body starts to turn
after 120 ms of sustained attention. Hunger competes with danger and distraction. Contact leaves caution that
decays over a 27 s time scale. Fleas bias hops toward damp sand and away from the crab.

### Playback

Start with [30 seconds unattended](../Tools/beach-sketch/clips/crab2s-life.mp4), seed 12 from 0 s.
All clips are 2.8 m, normal brightness, 60 fps, one row of padding for H.264. Under Tools/beach-sketch/clips:
- crab2s-look, 12 s. Compare crab2s-gentle at ec02566. Seed 12, pointer('gentle'), first stride at 5.55 s.
- crab2s-feed and crab2s-chill, seed 7 from 8 and 30 s. Meal ends at 3.67 s in chill, digs in at 17 s.
- crab2s-caught, seed 12 from 26 s. Contact at 2.93 and 3.67 s, back to feeding at 9.77 s.
- crab2s-hunt, seed 7, gesture('catch'). Stalk at 1.48 s, pounce at 4.35 s, eats from 4.52 s.

### Checks

Headless Chrome, WebGL over Metal. Live page without test code received a click and the crab stalked the flea.
Inspected sampled frames, not uninterrupted full-speed playback. Fresh crab-body.html?test=1&freeze=1&ui=0
with each seed, default warm-up. Repeated crabTest.run({secs:120, passes:crabTest.PASSES()}) gave byte-identical
JSON per seed. Shares are percentages. Hang includes chill. Within 30 cm of the pointer and the last 20 cm of
visible sand overlap other categories.

| Seed | Hang | Feed | Dug | Home | Near | Bottom | Startles/min | Prior focus | Median lead |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 7 | 38.1 | 20.1 | 15.3 | 15.4 | 2.9 | 61.4 | 3 | 20/21 | 550 ms |
| 12 | 31.3 | 34.9 | 10.3 | 16.4 | 0.3 | 49.0 | 1.5 | 32/34 | 483 ms |

Lead uses the intended gaze target during a pause of at least 100 ms before a directed stride, capped at
the pause length. Excludes six untargeted departures per seed. This measures intent, not visible eye pixels.
Startles (seconds): 7 flashes 5.07/10.33/98.27, wave 6.53, pointer 74.20/74.38. 12 flashes 5.53/43.93, pointer 74.25.
The five flea scenes completed, including catch, escape and full watching. In beside the incoming pointer scares
it off before the hunt. Pointer move and flick still give retreat/return and flight respectively.
driveChecks passed, including paired water contact, quiet, hunger and forced loss of grip. The old tumble search
found no qualifying wave in its window. At 51.52 s it stepped back as in beach2p. No natural tumble verified.
Peak drawn speed 0.65 m/s at 60 fps, 0.532/0.386 in 20 s at 30/15 fps. markCheck(120,2) sampled 2821 mark
cells, minimum luma 2.3, oldest 27.8 s. Water SHA-256 after 300 steps with host and pointer off matched ec02566:
7c60ee2ac0a822daf4d32f2b62b74ed5b45e4ac440f06a6017eea9c7fd1f4264.

Seed 7, 2560 × 1440, timing(450), ec02566 → Stop 2 in ms: frame median 7.9 → 8.0, p95 10.4 → 9.9,
mind mean 0.052 → 0.060, read-back 0.114 → 0.116. Chrome allocation sampling (128 B interval, including
collected objects, 60k warm then 120k isolated dry steps with sense every fourth frame) estimated 18.6 → 14.4
bytes/frame attributed to the mind. Zero allocation unproven. Mind still exceeds the roughly 400-line goal.

## Stop 2, correction 1

Board 6c57b1e. Work is the commit adding this section on beach2s-stop2 from 5654156.
At 3.92 s on seed 12, stopping changed the requested angle by 49° and the shell swung 43° in
0.37 s with the same focus. Removed steering from travel direction and idle turns. The eyes track
first. After 0.4 s on a new target more than 0.55 rad away, the shell can turn partway once
(up to 0.48 rad, spring eased). Braking retains the stance. Mind 616 lines, tests 748 → 779.

Replaced all six clips at 60 fps. Start with [life](../Tools/beach-sketch/clips/crab2s-life.mp4)
(seed 12, 0–30 s). One change of heading near 7.8 s. The new angle holds through the next bouts.
Chill starts at 24 s on that seed. Feed and caught start at 8 and 15 s on seed 7. Look and hunt
use the same gestures as before. Checked sampled frames and timings, not continuous playback.

Fresh Chrome runs with the same passes and settings as Stop 2, twice each. Logs identical per seed.
A stop crosses 0.05 m/s downward. Count a reset if a new heading is commanded before focus changes
or motion resumes. An already turning shell can finish easing. Peak uses actual wrapped body angle.

| Seed | Stops | Resets | Turns in 120 s | Peak °/s | Hang / feed / dug / home % | Near / bottom % | Prior focus / median |
|---|---:|---:|---:|---:|---|---|---|
| 7 | 49 | 0 | 6 | 33.45 | 30.4 / 35.5 / 9.6 / 15.6 | 3.7 / 46.8 | 26 of 29 / 483 ms |
| 12 | 43 | 0 | 7 | 34.11 | 38.9 / 30.5 / 0 / 16.7 | 0.3 / 27.8 | 31 of 33 / 567 ms |

Startles per minute and times in seconds
- 7, 4.5/min. Flashes 3.73, 10.40, 13.60, 49.60, 59.60, 98.33. Pointer 31.48, 74.20, 74.42.
- 12, 3/min. Flashes 5.07, 56, 102.20. Waves 7.40, 118.20. Pointer 74.22.

driveChecks passed including eight travel directions and loss of focus. Live click led to a pounce.
Move and flick still produced retreat and flight. All five flea scenes ran. The escape seed now ends
in a catch. In the separate 51.52 s crest test the water tumbled the crab at 399.34°/s, then it fled.
Speed peaks 0.65/0.564/0.365 m/s at 60/30/15 fps. Water hash unchanged. 3379 mark cells sampled,
minimum luma 2.2, oldest 27.8 s. Same timing test, median/p95 6.1/8.1 ms, mean mind/read-back
0.036/0.099 ms. Allocation sampling estimated 14.2 bytes/frame, still above the zero target.

## Stop 2, correction 2

For food or higher ground the crab picks a reachable patch along the strip. For a specific
point it keeps leading with one side until it can reach the point on the other diagonal.
The shell keeps its stance. After acceleration and wander, leg propulsion permits a final
shuffle up to 3 cm at 6 cm/s. Water push is measured separately.

Two fresh Chrome runs per seed with the same 120 s scripted passes. Logs matched within
each pair. Distance uses leg velocity with stride modulation relative to the shell.
Side is within 15° of lateral, diagonal through 45°, forward/back beyond 45°.

| Seed | Legs m | Side % | Diagonal % | Forward/back % | Longest shuffle cm | Peak shuffle cm/s | Water m |
|---|---:|---:|---:|---:|---:|---:|---:|
| 7 | 5.79 | 14.08 | 85.39 | 0.53 | 1.29 | 5.79 | 0.105 |
| 12 | 4.29 | 4.79 | 95.11 | 0.10 | 0.42 | 5.41 | 0 |

| Seed | Stops / resets | Turns | Peak °/s | Hang incl. chill / feed / dug / home % | Near / bottom % | Prior focus / median |
|---|---|---:|---:|---|---|---|
| 7 | 38 / 0 | 6 | 29.11 | 33.6 / 24.8 / 14.6 / 17.8 | 0.5 / 53.3 | 21 of 24 / 483 ms |
| 12 | 30 / 0 | 3 | 32.09 | 45.7 / 25.7 / 22.1 / 0 | 0.3 / 75.0 | 23 of 24 / 500 ms |

- Seed 7 had 3 startles/min. Flashes at 4.67, 13.4, 61.4, 101.13 s and pointer at 74.2, 74.4 s.
- Seed 12 had 2/min. Wave at 7.6 s and flashes at 29.13, 35.13, 58.33 s.

driveChecks passed. travelChecks reached all 216 goals, longest shuffle 2.41 cm.
No exceptions in either seed or the five flea scenes. Both catch and escape led to a meal
in the gesture tests. A live click led to a pounce. Move and flick led to a step back.
Drawn speed peaked at 0.65/0.577/0.533 m/s at 60/30/15 fps. Water hash matched ec02566.
Across 60 samples, 2383 marked cells, minimum mark/plain luma 3.2/1.8, oldest mark 28 s.

Same 450-frame test against ec02566 in ms, median 7.9 → 8.0, p95 10.4 → 9.7,
mean mind 0.052 → 0.070, read-back 0.114 → 0.122. Same dry allocation sampling
estimated 18.6 → 17.4 bytes/frame. Still above zero. Lines from 93a4650 to this build
were mind 616 → 663, body 1238 → 1270, tests 779 → 828, flea unchanged at 137.

## Stop 2, correction 3

A glancing wave eases the shell through at most 0.25 rad. Loose legs spread and rake
in alternating groups, then plant as the current loses its grip. Neither scripted run
caught the crab. In the staged seed 7 crest at 51.7 s, one catch carried it 23.0 cm,
total shell turn 3.04°, residual push below 0.001 m/s while braced.

Re-encoded six full-speed 60 fps clips. Life is the first 30 s of unattended seed 12,
chill starts at 34 s, feed opens seed 7, hunt uses catch, look uses gentle, caught uses
the staged crest. I inspected sampled frames of life and caught and verified all six
durations. I could not watch continuous full-speed playback. The shell stays steady
through the wash. The main concern is how often the crab takes similar diagonals,
especially on seed 12 where it also spends much of the run along the bottom.

## Stop 2, correction 4

Removed the idle walk timer, random mid-walk pauses, pointer dash cycle and rolling
chance of abandoning a patch each frame. Search follows one side along fresh sand.
The crab remembers where it last picked, spends fewer picks on dry sand, slows with
caution and can break off an approach. A fed crab can stay where it ate. Digging to
sit now needs a sensed front instead of repeating every eight seconds.

Same 120 s passes as 996b3c8, twice each in Chrome. Each pair produced identical logs.
Compared both versions with rhythm() on quarter-second tracks, including trips home.
Reversals need 6 cm across screen from an extreme. Pauses are completed stretches of
at least 0.5 s below 4 cm/s. A revisit ends a pause within 6 cm of a location left by
at least 20 cm. Moving samples count distinct 10 cm cells and 15° travel directions.

| Seed | Reversals/min | Median pause s | Revisits / pauses | Cells | Directions | Bottom 20 cm % |
|---|---|---|---|---|---|---|
| 7 | 5.5 → 3.5 | 1 → 1.5 | 3/14 → 5/10 | 48 → 31 | 18 → 18 | 53.3 → 73.8 |
| 12 | 4.5 → 3.5 | 0.75 → 1.5 | 11/17 → 2/13 | 15 → 43 | 11 → 15 | 75 → 39 |

Both finished one meal. Seed 7 still spends a long time near the bottom and revisits
more often. Seed 12 covers more beach. The pause and reversal changes held in both.

| Seed | Side / diagonal / axial % | Longest axial cm | Legs / water m | Stops / resets | Turns / peak °/s |
|---|---|---:|---|---|---|
| 7 | 5.85 / 93.75 / 0.41 | 0.98 | 4.83 / 0.247 | 19 / 0 | 4 / 27.36 |
| 12 | 35.67 / 63.60 / 0.73 | 1.54 | 5.65 / 0 | 19 / 0 | 1 / 29.15 |

| Seed | Hang incl. chill / feed / dug / home % | Near % | Prior focus / median | Startles/min |
|---|---|---:|---|---:|
| 7 | 51.2 / 20.7 / 14.8 / 0 | 0.3 | 10/12 / 492 ms | 3.5 |
| 12 | 49.9 / 33.1 / 0 / 12.2 | 0.5 | 13/13 / 1017 ms | 2 |

Seed 7 flashes at 4.13, 11.73, 52.47, 62.67, 96.87, 114.73 and 117.8 s.
Seed 12 flashes at 8.73, 20.27 and 37.27 s, pointer at 74.22 s.
driveChecks includes commitment, memory, slower approach and giving up. All passed.
216 travel goals reached. No exceptions in the passes or five flea scenes. Both catch
and escape missed on seed 7. Beside caught on the second pounce. A live click led to
eating. Move caused retreat, flick caused flight. Peak drawn speeds at 60/30/15 fps
were 0.65/0.44/0.364 m/s. Staged crest carried the crab 27.5 cm with 3.00° total yaw.
Water hash matched ec02566. Across 60 samples, 883 marked cells, minimum mark/plain
luma 3.3/1.8, oldest mark 27.7 s.

Same timing run as correction 3, ec02566 → current in ms, median 7.9 → 7.3, p95
10.4 → 8.6, mean mind 0.052 → 0.033, read-back 0.114 → 0.072. Activity differs.
Dry allocation sampling estimated 18.6 → 13.5 bytes/frame, still above zero.
Mind 663 → 623 lines including shorter comments, still above the rough 400 goal.
Tests 828 → 873. No body, water, frame or flea changes.

Six 60 fps clips as in correction 3, with hunt now using beside on seed 7. Life is
unattended seed 12 from 0 to 30 s. I checked frame counts and sampled life, hunt and
caught. I could not judge continuous full-speed playback.

## Stop 2, correction 5

The original seed 12 clip had diagonal steps but a level shell for all 30 s.
Sand had already claimed the one turn allowed for a new interest before the
crab picked a patch. Now it scouts the search side, then remembers the bearing
of the chosen patch. Looking at it for 0.4 s allows one eased adjustment.
It still watches for the wave, keeps its stance on braking and can switch
lead feet without turning. No changes to body, camera, water or marks.

Compared 9c2d5c9 → this build. Same seed 12 opening without input, then
two minutes each with the scripted passes. Angles are unsigned degrees from
parallel to the bottom edge, p10 / median / p90. Shell weights visible time,
path weights leg distance in view excluding external drift and tumbles.
Flat means within 10°. Bottom means time in the last 20 cm of beach.

| Scene | Shell ° | Flat shell % | Path ° | Flat path % | Bottom % |
|---|---|---|---|---|---|
| Life | 0/0/0 → 2/19/21 | 100 → 30.7 | 4/29/42 → 7/27/55 | 16.3 → 15.3 | 13.3 → 20.7 |
| 7 | 5/5/18 → 15/19/19 | 66.3 → 1.7 | 11/35/51 → 5/23/61 | 8.4 → 18.3 | 73.8 → 56.9 |
| 12 | 0/0/28 → 7/17/19 | 73.7 → 10.9 | 5/25/41 → 7/42/57 | 18.8 → 15.2 | 39 → 37.1 |

Seed 7 holds a similar oblique stance for much of its run. Both paths include
steeper crossings, though seed 7 also covers more distance parallel to shore.

| Seed | Reversals/min | Median pause s | Revisits / pauses | Cells | Directions |
|---|---|---|---|---|---|
| 7 | 3.5 → 2.5 | 1.5 → 4.88 | 5/10 → 0/8 | 31 → 37 | 18 → 16 |
| 12 | 3.5 → 3.5 | 1.5 → 2.5 | 2/13 → 4/11 | 43 → 39 | 15 → 20 |

| Seed | Side / diagonal / axial % | Longest axial cm | Legs / water m | Stops / resets | Turns / peak °/s |
|---|---|---:|---|---|---|
| 7 | 9.35 / 90.27 / 0.38 | 1.24 | 3.92 / 0.020 | 11 / 0 | 3 / 26.30 |
| 12 | 7.97 / 91.02 / 1.02 | 2.54 | 5.00 / 0 | 15 / 0 | 6 / 31.29 |

| Seed | Hang incl. chill / feed / dug / home % | Near % | Prior focus / median | Startles/min |
|---|---|---:|---|---:|
| 7 | 34.8 / 14.6 / 19.5 / 19.3 | 0.5 | 7/7 / 617 ms | 1.5 |
| 12 | 49.8 / 24.8 / 0 / 15.5 | 0.4 | 10/10 / 525 ms | 2 |

Seed 7 flash at 22.87 s and pointer at 74.23, 74.42 s. Seed 12 flashes at
10.93, 14.13, 19.8 s and pointer at 74.23 s. One meal each.

Repeat logs matched for each seed. New checks cover looking before turning, a new
patch on the other side and holding the shell at a stop. All 216 travel goals
reached. Peak drawn speed at 60/30/15 fps was 0.65/0.461/0.345 m/s. No exceptions
in the passes or five flea scenes. Catch and escape both ended in eating. Beside
sent it home. A live click led to eating. Move caused retreat, flick caused flight.
Staged crest carried it 24.6 cm with 3.06° total yaw. Water hash matched ec02566.
60 samples, 2819 marked cells, minimum mark/plain luma 2.2/1.8, oldest mark 28.2 s.

Same 450-frame timing test, ec02566 → current in ms. Frame median 7.9 → 5.2,
p95 10.4 → 7.0, mean mind 0.052 → 0.020, read-back 0.114 → 0.051. This run
included time dug in, so the difference includes less painting. Dry allocation
sampling estimated 18.6 → 14.0 bytes/frame, still above zero. Mind 623 → 636
lines, tests 873 → 907.

Six clips at 60 fps with the same cuts as correction 4. Hunt uses catch since
beside now causes flight. The recorded life track matched the 30 s angle test.
Compared matching frames of both life clips and sampled caught and hunt. The
shell holds its slant while picking. Continuous full-speed playback unverified.

## Stop 2, correction 6

A deliberate approach lines up the nearer side with the goal, up to a quarter
turn on a softer spring. A retreat can still start immediately. Food choices
use the sensed waterline on each side, memory of the last search, sand age,
appetite and caution. The time it takes to commit depends on the strength of
the pull. No timed turn, route, camera, body, water or flea changes.

An early version always opened to the left at 74–78°. On the final build,
mirroring just the water with seed and appetite fixed mirrored the patch.
Four unattended openings from the same spot, with no input or staging, gave
these first patch offsets and first requested turns. Positive is clockwise.

| Seed | Across cm | Seaward cm | Turn ° | Time s |
|---|---:|---:|---:|---:|
| 3 | +6.6 | 28.0 | −76.8 | 0.82 |
| 7 | −15.4 | 20.6 | +53.2 | 0.83 |
| 12 | +19.3 | 18.6 | −43.9 | 0.95 |
| 19 | −14.6 | 18.7 | +52.0 | 0.88 |

5a71266 → current using correction 5's angle and time measures. Same unattended
30 s opening and 120 s scripted passes. Shell and path columns are p10/median/p90
in degrees from parallel to the bottom. Flat is within 10°, bottom is the last 20 cm.

| Scene | Shell ° | Flat shell % | Path ° | Flat path % | Bottom % |
|---|---|---|---|---|---|
| Life | 2/19/21 → 0/15/42 | 30.7 → 44.4 | 7/27/55 → 5/32/54 | 15.3 → 16.9 | 20.7 → 53.1 |
| 7 | 15/19/19 → 6/16/31 | 1.7 → 12.7 | 5/23/61 → 4/41/65 | 18.3 → 12.4 | 56.9 → 61.1 |
| 12 | 7/17/19 → 2/24/45 | 10.9 → 22.9 | 7/42/57 → 5/31/54 | 15.2 → 17.4 | 37.1 → 61.6 |

The upper shell angles widened. Time near the bottom also increased, and this
opening includes longer stretches close to level. Both runs finished a meal.

| Seed | Reversals/min | Median pause s | Revisits / pauses | Cells | Directions |
|---|---|---|---|---|---|
| 7 | 2.5 → 2.5 | 4.88 → 2 | 0/8 → 2/11 | 37 → 37 | 16 → 21 |
| 12 | 3.5 → 3.5 | 2.5 → 3.75 | 4/11 → 3/13 | 39 → 39 | 20 → 19 |

| Seed | Side / diagonal / axial % | Longest axial cm | Legs / water m | Stops | Turns | Largest request / peak °/s |
|---|---|---:|---|---:|---:|---|
| 7 | 12.14 / 86.81 / 1.06 | 1.96 | 4.00 / 0.085 | 14 | 7 | 53.23 / 39.03 |
| 12 | 19.21 / 80.22 / 0.58 | 2.49 | 4.31 / 0 | 16 | 13 | 63.67 / 46.79 |

| Seed | Hang incl. chill / feed / dug / home % | Near % | Prior focus / median | Startles/min |
|---|---|---:|---|---:|
| 7 | 49.2 / 20.2 / 5.6 / 13.1 | 0.3 | 7/9 / 317 ms | 2.5 |
| 12 | 55.9 / 22.5 / 0 / 12.5 | 0.6 | 12/13 / 317 ms | 4 |

Seed 7 flashes at 5.53, 28.27, 97 and 115.33 s, pointer at 74.2 s.
Seed 12 flashes at 9.27, 29.87, 44.8, 62.13 and 113.13 s, waves at
21.27 and 31.07 s, pointer at 74.2 s.

Both logs repeated exactly. The original stop counter flagged two commands on
seed 12 while the drive was still sand. Both followed a new patch, verified
by tracking the goal during the pause. No turn after braking with an unchanged
target. Sand pivots followed 0.28 to 0.45 s of attention across the two runs.

Changed the patch test to require the nearer side to align with the patch,
replacing the old expectation that the front turned toward it. Straight ahead
and behind both passed a 90° pivot with the real spring and reached the goal
within 2.5 cm. All 216 travel goals reached. Neither long run lost grip.
Caught uses a staged start at the same crest 0.15 s later than correction 5.
Water carried it 24.3 cm with 4.73° total yaw.

All five flea scenes ran. Catch and beside led to eating. Escape missed.
A live click led to eating. Move prompted retreat, flick prompted flight.
The life track matched the unattended seed 12 test. Sampled frames show a
steeper first crossing and a level stretch while feeding. I could not judge
continuous full-speed playback. Mind 636 → 664 lines, tests 907 → 954.

Feed also matched the unattended seed 7 opening. Peak drawn speeds at
60/30/15 fps were 0.65/0.449/0.364 m/s. Water hash matched ec02566.
Across 60 samples, 1788 marked cells, minimum mark/plain luma 2.3/1.8,
oldest mark 27.7 s. Same 450-frame test in ms, ec02566 → current, frame
median 7.9 → 5.3, p95 10.4 → 6.7, mean mind 0.052 → 0.022, read-back
0.114 → 0.053. Activity differs. Dry allocation sampling estimated
18.6 → 14.1 bytes/frame, still above zero.
