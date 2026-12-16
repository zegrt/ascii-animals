# beach3b · Tide

Design approved 16 Dec 2026. Cyril, "ok lets start with the tide", then "ok go" to
a slow 20-minute cycle moving the shoreline 30 cm, fixed camera, water covering tracks
and exposing wet sand, animals responding to depth, accelerated and normal playback.
Manager on WORKBOARD. Board commit introduces this file. Builder Codex gpt-6.3-astra.
Publication branch beach3b from beach3a @ eb86775. Reference reports/beach3a.md on that tip,
repeat visit URL and beach3a-visit.mp4. Inspect with 6.3 Video Understanding.

Add opt-in tide to the web sketch. Interpret 30 cm as total low to high travel of the
still water line, centered on today's level. Slope .08 implies +/- .012 m water elevation.
Smooth low-high-low in 1200 simulation seconds. Move the mean offshore water level in
both solves, consistent initial state and fluxes, keep waves, bed and framing fixed.
Audit fixed shore assumptions, wet sand, tracks, crab sensing, manta clearance and entry.
Use actual water for reactions. Keep existing animal behavior, dim skin, shadow off.
No app or default changes. Files only Tools/beach-sketch/ and reports/beach3b.md.
Preserve old clips. No separate review risk.

Measure travel over a cycle with waves off and verify normal waves at extremes, no
startup surge, drift or discontinuity. Check crab, tracks, wetting and drying, manta
both directions and wet clearance at both extremes, 1800x1169 and 1800x1012, unchanged
tide-off replay, live frame rate. Report URLs, measurements and limitations. Show one
accelerated full cycle (identify acceleration method) and normal-speed footage, true
brightness, 60 fps, under 50 MB each. Check continuity and use Video Understanding on both.
Commit only changed files locally. No push. Stop for director review.
End with report in: beach3b, status, commit, files and clip paths.

## Correction 1 · lower high water and show incoming swell

Cyril on 25a6f08, "not this night and the waves appear our of no where now", then "ok go"
to lower high water, keep low unchanged and investigate why waves appear abruptly.
Use beach3b @ 25a6f08. Inspect beach3b-normal.mp4 with 6.3 Video Understanding first.
Trace actual crest, steepening, foam onset and glyph response against identical waves at
old high, mean and low. Fix the abrupt appearance. Make the advancing swell readable before
breakup using actual wave motion. Preserve the dark water and local foam and glow. Avoid a
bright stripe or a whole-scene brightness lift. Hold low at -12 mm. Try +4 mm high
(20 cm total nominal travel) and tune against wave reach. Keep 1200 s, fixed view, prior
tide-off mode and animals. No unrelated track changes.

Repeat checks above, including measured low/high reach, wave lead-in at normal brightness,
eight crossings and performance. Append report. Preserve prior clips. Deliver matched
old/new high tide with breakers at normal speed and a revised accelerated cycle, 60 fps,
under 50 MB each, inspect both using Video Understanding. Same file limits and local handoff.

## Correction 2 · quieter incoming swell

Cyril on acd0981, "incoming less bright and less prominet but still there".
Only soften the tide-only advancing face reflection in swash-test.html. Keep a
faint, readable approach at normal brightness before foam. Watch the glyph threshold
so it doesn't vanish or pop. Preserve onset, tide range, physics, foam, glow, animals,
camera and tide-off mode. Reference acd0981 high-c1 right side, 1–3 s.
Deliver one matched old/new normal-speed high-water comparison, same conditions,
old left, revised right. Use 6.3 Video Understanding on reference and delivery.
Measure pre-break brightness, visible coverage and lead time, verify unchanged water,
foam and tide-off output, continuity and live fps. No new cycle clip needed. Append
report and preserve prior files. Same local handoff.

## Correction 3 · thinner swell with depth

Cyril on 48a2e72, "also a bit thinner and less falt". Interpret as less flat.
Reference high-c2 right side at 1–3 s. Refine only the incoming reflection in
swash-test.html. Slightly narrow the visible band across the wave face. Give it
a subtle rounded profile with a soft falloff and variation along the crest driven
by the actual surface. Keep the faint brightness, early readable movement and
quiet dark water. Avoid a hard outline, shimmer, extra foam or changes to physics.
Repeat correction 2 comparison and checks against 48a2e72, measure visible band
width and profile before foam. Inspect both videos with 6.3 Video Understanding.
Deliver high-c3 old left, new right, append report. Same local handoff.

## Correction 4 · broken light on the approaching crest

Cyril on b8ed90b, "still a bit to think and in general not there ye", then "ok go"
to a fresh pass from nighttime footage. Much thinner irregular leading edge, faint darkening
behind, sections catching light and fading independently, barely visible offshore, building
into the break. Preserve a readable approach. Current high-c3 right side is still too broad.

Manager watched [Juan Camilo Trujillo Botero's nighttime aerial](https://www.pexels.com/video/aerial-view-of-waves-crashing-on-beach-at-night-37757498/)
with 6.3 Video Understanding. Watch it before editing, local review copy /tmp/beach-ref.OcVS9Q/ref.mp4
or download from https://www.pexels.com/download/video/37757498/ . Shore at top. At 5–9 s the next
wave shows through the dark water in separate advancing patches. Use the variation and timing.
This is larger surf, already breaking in places. Keep our quiet scale. No reference assets in commits.

Replace the broad reflection treatment in swash-test.html. Use local crest geometry and coherent
motion to vary the edge. Avoid flickering dots, a uniform outline, fake shadow stripes or dimming
animals, glow and foam. Keep tide, physics, camera and animals. Compare to b8ed90b as for correction 3,
include a second wave or seed to verify variation. Check width, lead, continuity, water and foam parity,
tide off and live performance. Inspect original and delivery with 6.3 Video Understanding. Append report.
Same file limits and local handoff. No push.
