# Brief beach2i: the waves break in view (camera at 45 %)

Size: Content (the director: "bring the breaking waves in, lik 45%", 2026-12-13)
Board commit: the commit that adds this brief (main)
Branch: `beach-sketch`, from its tip 577c8e8. Commit and push only there.

## Why
beach2h showed that more sea means more dark, empty water: the waves enter the sim already broken and only light up
7 to 9 cm from the still water line. The director chose to bring the breaking waves into view, with the still water
line at about 45 % of the screen's height from the top. Earlier and still standing: "not smaller waves or steeper
beahc just move the camera". Wave heights, intervals, the slope and the swash stay as approved.

## What the numbers say (check them first)
- At 45 % (`?shore` 0.714) the screen's top is 0.585 m seaward of the still water line, depth 4.7 cm, and still
  1.0 m inside the inflow edge. So the sim already covers this view; no bigger domain is needed.
- A wave breaks where its height reaches about 0.8 of the depth. With today's heights (A 3 to 5.5 cm, varying along
  the crest), the lower stretches break in the top 10 to 15 % of the screen and the taller ones just above the top
  edge, coming in already broken. At 40 % (`?shore` 0.779, top at 6.2 cm depth) most of the break line is in view.

## Stills first (correction 2026-12-13, the director: "show em aastill of how itd look first")
Do a first rough pass of items 1 to 3 below, enough to see the break, then stop. Show only:
`stills/break-first.png`, three moments of one wave at 45 % (swell rising, breaking in pieces, the broken wave
rolling in), at true brightness, with the same three lifted x 2.5 beside them, and today's water at the same moment
for comparison. Commit, push, `report in: beach2i, stills, beach-sketch @ <hash>`, and wait. No clips, no shore
tuning, no measurements until the director has seen the stills.

## After the stills (2026-12-13, the director: "looks good")
Held, then approved (the director: "ok to recooms tho", 2026-12-13): build both below, then **a new still first**:
update `stills/break-first.png` (same three moments, same layout), commit, push,
`report in: beach2i, stills, beach-sketch @ <hash>`, and wait. Clips, the sheet, the row count, the shore
measurement and the frame time come after the director has seen it.

The stills are approved. Go on with the rest of the brief, and add the two `suggestion`s from the stills report:
- **The break is a flash.** A wider, brighter lit band at the moment of breaking, so the cells can follow it and the
  break reads as the brightest moment of the wave.
- **Pieces at different distances.** The break threshold varies slowly along the crest, so stretches break at clearly
  different distances and moments, not one line within 0.3 s.
After the new still is seen: the clips, the sheet, the break-row count, the shore measured properly (both seeds, 2 min) and the frame time,
as below. Update `stills/break-first.png` only if it helps; `stills/break-sheet.png` is the new one.

## Do
1. **Waves come in unbroken.** At the inflow edge, a smooth swell instead of a steep front, with the same heights,
   skew, crest variation and intervals. No foam or glow at the inflow edge. Tune the swell's shape so the front
   does not steepen into a bore before it reaches its break depth.
2. **They break where the depth says.** Breaking starts where the local wave height reaches about 0.8 of the depth
   (or a face-steepness test calibrated to that). Because the height varies along the crest, the crest lights up in
   pieces, at different moments and distances, never as one straight line.
3. **The break is the light.** Where it breaks: foam and a bright glow along the breaking crest, the brightest
   moment of the wave, as on a real bioluminescent beach. Once broken, the bore's front stays lit and foamy all the
   way in, thinning as it loses height. Before breaking, the swell is dark water with its soft rising ridge and the
   odd sparkle.
4. **The shore stays as approved.** What reaches the still water line must match today: run-up reach (about 1.1 m),
   front speed, drain time and the 6.5 to 9.5 s rhythm. Measure today's and the new at seeds 7 and 12 over 2 minutes
   and give both. Tune the swell, not the shore, if they differ.

## Show
- 30 s clips of the water alone, laptop size (1800 x 1169 pt), 60 fps, seed 7, `-crf 16`, at true brightness:
  `clips/break-45.mp4` (the new water at 45 %), `clips/break-45-before.mp4` (today's water at the same framing),
  `clips/break-40.mp4` (the new water at 40 %).
- One sheet: `stills/break-sheet.png`, a few moments of a wave breaking at 45 %, at true brightness and lifted x 2.5.
- Where the break line falls: the share of breaking onsets per screen row at 45 % over 2 minutes, both seeds.
- The frame time before and after (median and 95th percentile) on the target.

## Checks
- Run-up, front speed, drain and rhythm within about 10 % of today's at both seeds.
- No foam or glow at the inflow edge; nothing lit above the break line except sparkles.
- Frame time: the sim's size is unchanged, so expect no real cost; report the numbers.

## Rules
Only `Tools/beach-sketch/` files, clips, stills and `reports/beach2i.md`. No crab work. No app code. Don't launch the
app or touch the wallpaper, ~/Applications or the app's defaults. No local paths, names or emails. Clips under 50 MB.

## Output and done when
Commit and push on `beach-sketch`; end with `report in: beach2i, <status>, beach-sketch @ <hash>`.
