# The all-Spaces writer (design, not built)

The director, 2026-12-09: "ok to the 2." (use the private per-Space call, with the public call as the fallback).
Before that: "putting the wallpaper behind any space and then doing the mission command was flashing the old
wallpaper undrneath"; "a lot of people use many apps fullscreen". Builds after s1 (PR #20) is filmed and merged.
Facts and sources: `docs/plans/2026-12-09-spaces-plan.md`.

## What it fixes

After s1, the still goes up only on the Space in view. Every other Space keeps its older picture until it is
visited, so the first swipe, Mission Control and the Spaces bar after a habitat or theme change show the old picture.
The writer puts the new still on every desktop Space of every attached display when the scene changes, and puts each
Space's own picture back on quit, when matching is turned off, and on uninstall.

## How it works

1. **Find the Spaces.** `CGSCopyManagedDisplaySpaces` lists each display's Spaces. Desktop Spaces only; full-screen
   app Spaces are skipped (they have no desktop picture of their own).
2. **Read each Space.** `DesktopPictureCopyDisplayForSpace` gives what the Space shows. The writer acts on a Space
   only when that is a plain picture file it can put back exactly (path plus scaling, clipping and fill). Aerials,
   dynamic pictures, solid colours and anything it can't read are left alone on that Space; it keeps today's
   behaviour there.
3. **Originals stay safe with no new records.** Each still's file name already names the picture it covers
   (`<display>-<code>-<A|B>.png`, the code mapped back in the keeper's memory). The writer saves a Space's picture
   under its code before it writes that Space, so "what a Space shows says what goes back there" now holds for every
   Space, not just the one in view. No Space ids are stored; they change across logins.
4. **One new file per scene change.** Spaces that cover the same picture share its A/B pair: the scene change renders
   one still per display into the other slot, then points every one of those Spaces at it. So macOS caches one new
   copy per display per scene, the same as s1. Spaces with different own pictures get their own pair (two files per
   distinct picture, still bounded).
5. **Drained writes.** A write lands about 0.3 s later. Writes run one at a time on the main thread, each read back
   (a short poll, up to about 2 s). A newer scene change drops writes not yet made. Quit, matching off and uninstall
   wait for the write in flight (bounded) before restoring.
6. **Restore every Space.** On quit, matching off and uninstall: each desktop Space that shows one of our files gets
   its picture back by code, read back. When every Space reads back as the person's own, uninstall may remove the
   Stills folder (today it always keeps it, as hidden Spaces might show it).
7. **New Spaces.** On a Space change, a desktop Space that shows a plain picture of the person's but no still gets
   the current still (same file, so no new cache copy). With matching off, the existing reconcile restores instead.
8. **Path quirk.** Through macOS 26 the call mangles home paths to `/~`; it is given the path the way
   WallpaperMachine does. Every write is read back, so a mangled path shows up as a failed write.
9. **Fallback.** The writer is used only when all three symbols load (`dlsym`) and the first write of a session reads
   back. Any failed read-back turns it off for the session (logged) and the app falls back to s1's public path, which
   is what ships today. No setting.

## What it must not do

- Never write a Space it can't restore exactly (point 2).
- Never write before the Space's picture is saved under its code (point 3).
- Never write a full-screen Space.
- Never leave a write in flight across a restore (point 5).
- No more cache copies than s1 (point 4).

## Unknowns, probed before the build

- **Read only (the manager, no director needed):** a small probe tool lists Spaces and reads each one's picture on
  the director's Mac; it writes nothing. It answers: does a Space's dictionary give a path for a plain picture, and
  what it gives for an Aerial, a dynamic picture and a colour; what one display with "Show on all Spaces" looks like;
  what "Displays have separate Spaces" off looks like.
- **One write (with the director, in the film session):** put a test picture on one Space not in view, swipe to it,
  then put its own picture back and read it back. This answers the `/~` quirk on macOS 26 and the 0.3 s landing.
- **"Show on all Spaces":** whether a per-Space write turns it off, as the public call does. If it does, the writer
  writes per Space and restore puts the same picture back on each, which looks the same to the person.

## Build, review, film

- w1 (one Claude builder, after s1 merges): the Spaces reader and writer behind the `DesktopImages` protocol (Spaces
  added to it), the keeper's per-Space refresh and restore, drained writes, the fallback. The fake `DesktopImages`
  already models Spaces; checks for: every Space restored; Aerial, dynamic, colour and full-screen Spaces untouched;
  original saved before any write; a newer scene drops queued writes; a failed read-back falls back for the session;
  one render per display per scene.
- One Codex review, one fix round, as usual.
- Film with the director: a habitat change, then swipes, Mission Control, the Spaces bar and full-screen swipes on
  both displays; quit and check every Space; cache growth for the session.
- Ships in the next fix update with s1.

## Not in this

- Deleting macOS's cache copies automatically (held, asked).
- Visibility re-checks and full-screen trails (after the s1 film).
