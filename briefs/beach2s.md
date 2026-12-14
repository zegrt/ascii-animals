# Brief beach2s: an emergent scene (drives, not scripts)

Size: Content (the director, 2026-12-14: "aslo like the lie and soul of it shoul be emergent not predetermined",
then "the whole scene as a whole( in its essence not, dont think too depp about this)")
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, from the tip beach2r's hold left (55a905a plus any WIP; take what helps, drop the rest).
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
