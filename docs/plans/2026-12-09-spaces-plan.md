# Spaces and full-screen apps (next fix update)

The director, 2026-12-09: "next fix update should be about spaces and fullscreen apps and smooth working in between
them"; "putting the wallpaper behind any space and then doing the mission command was flashing the old wallpaper
undrneath"; "a lot of people use many apps fullscreen"; "even the habitat can change"; cleanup "in bg": "ok and ok".

## What is true (research 2026-12-09, sources on the board)

- During a Space swipe, a full-screen swipe and in the Spaces bar, macOS shows each Space's own system picture
  (snapshots), not our window. No public window level or flag keeps our window drawn through the slide.
- Public `setDesktopImageURL` sets only the Space in view (Apple: no API for all Spaces). A private HIServices call,
  `DesktopPictureSetDisplayForSpace` (+ `DesktopPictureCopyDisplayForSpace`, Spaces from `CGSCopyManagedDisplaySpaces`),
  sets any Space; WallpaperMachine ships it with a public fallback. Quirks: home paths mangled to `/~` through macOS 26
  (pass root-relative there), the write lands ~0.3 s later (read back), skip full-screen Spaces.
- macOS 26 caches a full-size copy of every picture file shown, keyed `sha256(path)-W-H-0-<mtime>`, never deleted;
  inactive Spaces can show a cached copy by path even after the file changes.
- Ours today: every refresh (settle, each display change incl. every display wake, theme, settings) renders a new
  random-seed still and rewrites `<display>-<code>-A|B.png`; each rewrite is a new 11-25 MB cache copy (8.6 GB on the
  director's Mac, cleaned once by hand). The still never matches the live scene and goes up only after a switch ends.

## Double check (Codex, 2026-12-09): revise before building

Routes, the manager: (1) the all-Spaces writer can't yet restore every Space it would change (pathless, Aerial and
dynamic pictures; writes landing late): **held**, its own design later, the director's call pending. (2) per-scene
file names lose the two-file disk bound and break the restore parser: **keep A/B**, dedupe instead. (3) key the real
still recipe, never commit a degraded or superseded render: **in s1**. (4) deleting macOS's cache copies can't know
what hidden Spaces use: **held**, recommended against; the director approved it, so asked again. (5) visibility
re-checks and grace interact with per-display links: **after the film**, only what a trace shows. Baseline corrected:
triggers are first frames, screen-parameter changes (a display wake can post one), theme notices and any settings
change; Space change and wake only reconcile with matching off.

## Steps

1. **s1, stop the needless stills (public API, A/B kept).** A recipe digest per still: habitat and its visual
   settings, resolved theme and accent, point size and scale, a render revision. Recorded per A/B file in the
   keeper's memory. A refresh whose recipe the Space in view already shows does nothing: no render, no write, no
   set. If the other slot holds it, set that without rendering. Else render as today with a seed from the recipe;
   commit only a successful render for the latest requested recipe, re-reading the covered picture first. One log
   line per render and set with its reason. Expected: cache growth only on real scene changes.
2. **Film with the director** (before and after s1): Space swipes and first visits, a new Space, full-screen
   swipes, Mission Control, a habitat change then swipes, both displays; and a day's cache growth.
3. **Then, by what the film shows:** visibility re-checks per display (only on a real change, no grace unless a
   trace shows stutter); full-screen trails (alpha 0.995, cost measured first); the all-Spaces writer as its own
   design (durable per-Space originals, drained writes, pathless selections) if the director wants it.
4. **Held:** deleting macOS's cache copies automatically.
