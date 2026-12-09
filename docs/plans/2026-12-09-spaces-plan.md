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

## The idea

One scene, one picture. A scene is what the still shows: habitat, theme and accent, the settings that change the
look, the display's size and scale, and the app build. Its still is rendered once from a seed derived from the scene,
named after it, never rewritten, and set wherever it belongs. Nothing changes on disk unless the scene changes.

## Steps (one builder, in order; each step ships on its own if the next is held)

1. **Stable stills (public API only).** File name `<display>-<code>-<scene>.png` (the covered wallpaper's code stays,
   so restore keeps working per Space); replaces A/B. If the file exists, set it without rendering; a refresh with an
   unchanged scene renders nothing and writes nothing. Seed from the scene hash. Keep "no file is ever deleted" for
   now. Checks: the fake `DesktopImages` with Spaces: same scene twice = no new file and no set when already shown;
   a scene change = one new file; restore unchanged; 3.0, Sharks and A/B files still read and restore.
2. **Every Space at once (private API, public fallback).** On a scene change, set the scene's still on every desktop
   Space of each display (per Space: read what it shows, its code, its file); restore puts each Space's own picture
   back on quit and uninstall. Fallback when the symbols are missing or a read-back fails: today's per-Space-in-view
   path. The director decides whether to use the private call (asked 2026-12-09).
3. **Pause and resume around Spaces and full-screen apps.** Re-check visibility at a Space change and 0.1 s and
   0.3 s after it; a short grace (~1 s) before pausing so a quick pass doesn't stop the animals. Public API only.
4. **Our old cache copies (background).** Delete the macOS cache copies of our still files that no Space shows any more
   (by `sha256(path)`), never anything else; nothing if the naming doesn't match. First a live test with the director
   for an "access data from other apps" prompt; ships only if none.
5. **Full-screen swipe trails:** only if the film shows them; then a non-opaque window (alpha 0.995) with its cost
   measured first.

## Proof

- Before and after films with the director: Space swipes, a new Space, swipes into and out of a full-screen app,
  Mission Control, a habitat change then a swipe, on both displays.
- The cache folder's growth over a day (target: zero without scene changes), the Stills folder, `Index.plist`.
- No live wallpaper changes on the director's Mac except in those sessions with the director.
