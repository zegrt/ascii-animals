# Report beach2i (stills first)

Status: stills (stopped for the director, per the correction at 53638d4)
Board commit: 1649bb4 (brief), 53638d4 (correction: stills first)
Work commit: the commit that adds this report on `beach-sketch` (parent 577c8e8)
Files changed: `Tools/beach-sketch/swash-test.html`, `Tools/beach-sketch/stills/break-first.png` (new), this report.
Observed before editing: 577c8e8 at `?shore=0.714` (45 %). Waves are fed in as a bore that rises in 0.15 s, with foam
  and glow put in at the inflow edge. At this framing the bores light up only faintly, from about the top third down.

## The sheet

`stills/break-first.png` shows one wave at 45 %, seed 7, arriving about 24.3 s into the clip. There are three moments:
swell rising (24.30 s), breaking in pieces (25.05 s) and the broken wave rolling in (25.95 s). Each moment is shown four
ways: the new water at true brightness, the new water lifted × 2.5, and today's water (577c8e8, the same waves at the
same times) shown the same two ways. Every panel is a real frame, rendered every sim frame as the clips are.

## What the rough pass does (Do 1 to 3)

- **Unbroken in (Do 1).** Each wave comes in as a smooth swell instead of the bore.
  - Its rise starts flat and takes 0.9 s at `?wave=1`.
  - Its peak height is the old bore's, wave by wave. The skew, crest variation and intervals are the same code and
    the same random draws.
  - No foam or glow is put in at the inflow edge.
- **Breaks where the depth says (Do 2).**
  - A stretch breaks where its height (crest over the water just ahead) reaches 0.7 to 0.9 of the still depth, and
    its face is steep. "Steep" means a good share of its height drops across 3.75 cm, by at least about 1 cm.
  - Foam just behind the face keeps a broken bore breaking all the way in.
  - Left to itself, the swell's face steepens into a bore at about H/d 0.8, in the top 3 to 18 % of the screen (read
    from the sim's surface).
- **The break is the light (Do 3).** Out at sea only broken water lights up. Before it breaks, the swell gets a tenth
  of the stirred glow and flashes. Breaking adds foam and glow, more for taller stretches, in clumps along the crest,
  and boosted while the wave is just broken (H/d up to about 1.0 to 1.7). On the beach face, everything is as before.
- **Shore, one setting only (not a measurement round).** Before the correction arrived, I gave each swell 0.7 × the
  old bore's water. At 1.0 × the run-ups reached about 13 to 20 % farther, because a swell that breaks late loses less
  on the way in.
  - The quick check at 0.7 × (seeds 7 and 12, 2 min) put reach, front speed, drain and rhythm within 2 to 7 % of
    today's.
  - That check is not the agreed measurement. It gets redone properly after the director has seen the stills.

## What the stills show, honestly

- The waves now break inside the top 5 to 15 % of the screen and come in lit. Today's light up only faintly, lower down.
- **In pieces: only partly.** Each crest peels along its length with the wave's angle (the right side first in the
  sheet), and its first moments are clumpy with gaps. Within about 0.3 s, though, most of the crest is lit. With
  today's heights, nearly the whole crest passes H/d 0.8 near the top. The lighting in pieces mostly comes from the
  peel and the clumps, not from stretches breaking at clearly different distances.
- **The brightest moment: not yet.** The break is about as bright as the bore later on its way in, not clearly
  brighter. The cells' easing (lace and tile take about 0.2 s to come on) damps a thin, fast break line. Contact sheets
  rendered only every 15 to 30 frames overstate the light. The sheet is rendered every frame.
- Before it breaks, the swell is a dark band with a faint rising ridge and the odd sparkle.

## Second still: the two suggestions (approved 2026-12-13, brief at c808561)

`stills/break-first.png` is redone with the same three moments and the same layout. Today's panels are unchanged.
- **Pieces at different distances.** The height a stretch must reach before it breaks is scaled along the shore by a
  slow noise, from 1 × to 2.2 × the base H/d (`K.brkVary`).
  - The pieces are about 0.5 m long and change about once a wave.
  - So one stretch breaks out in the deeper water while its neighbour rolls on dark and breaks closer in. In the sheet
    the right stretch breaks first, at about 10 % down, and the left ones break later, near the still water line.
- **The break is a flash.** Just after a stretch breaks, its whole front and the body of the wave up to 25 cm behind
  it light up (`K.flash` 20), fading with distance.
  - The band is now deep enough for the cells' 0.2 s ramp to follow. The first pass lit only a 5 cm line, which the
    cells averaged away.
  - The flash fades as the bore runs into the shallows (H/d past about 1.2 to 2.2 of the stretch's threshold), so
    the break is the brightest moment and the bore after it is dimmer, flickering light.
  - Only a stretch that has broken flashes, and only water coming in. The backwash running out into the next swell
    makes a steep front too; it lit a still patch until I excluded it.
- No clips, sheet, row count, shore measurement or frame time yet, per the brief. Today's shore numbers in the first
  section were measured before these changes.

Checks run: none of the agreed checks (stills only, per the correction). The page loads and runs at 45 %. The frames
were rendered in Chrome headless (ANGLE Metal) through `?debug=1`.
Target check: not run (stills only).
Rulings:
- **The moments are seed 7's wave at about 24.3 s,** the clearest peel of the four waves I looked at. If wrong: other
  waves are one re-render away.
- **The swell's water is 0.7 × the bore's, so the shore stays as approved.** Cost if wrong: a fuller-looking swell
  needs the shore re-tuned some other way.
Suggestions:
- (built in the second still) so pieces read as distinct, the crest variation could break at clearly different distances, for
  example the break threshold varying slowly along the crest. That would be a change in look, so it is left unbuilt.
- (built in the second still) so the break reads as the brightest moment, a wider lit band at the break, so the cells can follow it.
Noticed:
- `crab-body.html` hosts `swash-test.html` (its iframe), so its water changes too.
- The `?rise` and `?vol` URL parameters are kept as tuning knobs. `__swash.onsetStart`/`onsetRead` (debug only) add up
  where waves break, for the row measurement later. `bench()` now also returns p95.
- Measurement and capture scripts are scratch tools, as in beach2h, and not committed.
Pushed and clean: yes (see the push line).
