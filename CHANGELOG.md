# Changelog

## 3.1.2
- **Easier on your disk.** With **Match the lock screen** on, the app shows a still picture of the scene as your desktop picture. It used to make a new still on every display wake, theme change or settings change, and macOS keeps a full-size copy of every desktop picture it has shown. Now a new still is made only when the scene itself changes: a different habitat or a different look.
- **Every desktop catches up.** Switch to another desktop or a full-screen app, and if it still shows an older still, it gets the current one, with no new picture made.
- **Your wallpaper comes back reliably.** Quitting, uninstalling or turning off **Match the lock screen** now puts your own wallpaper back even right after you swipe between desktops. A desktop that shows the same photo with a different crop keeps its own crop.

## 3.1.1
- **An open menu no longer holds the wallpaper paused.** After an unlock, the wallpaper could stay paused for as long as the 🐟 menu was open; its 30-second check now runs while a menu is open too.
- **Tracking down a rare pause after unlocking.** Sometimes the wallpaper stays paused for a while after you unlock, reading "Paused · Screen Locked". The app's log now notes each lock, unlock and display sleep and wake, so the next time it happens, **Report a Problem** shows why.

## 3.1
- **The Meadow, a new habitat.** Butterflies drift over a field of flowers: monarchs, blue morphos, swallowtails and cabbage whites. Move the pointer and the air stirs, so the flowers sway and the butterflies veer. Hold it still and one may land on it. Click bare desktop and a flower blooms.
- **Choose your butterflies.** Pick a line-up (Mixed, Just a Few, Blue Morphos) or turn species on and off, and set how many. Bigger displays get more, up to 12 in all.
- **Already here? Meet the Meadow.** A small card under the menu bar icon tells you about it: **Try the Meadow** switches to it, **Keep the Ocean** (or the Web) leaves everything as it was. Until you try it, Meadow wears a **New** tag in the 🐟 menu.
- **The Meadow is our own.** The Ocean and the Web are ports of @stackedlol's [ascii-sharks](https://github.com/stackedlol/ascii-sharks) and [ascii-spiders](https://github.com/stackedlol/ascii-spiders). The Meadow is original work by XERO WORKS, MIT licensed like the rest.
- **Fixes.** A display that's covered when the app starts now pauses right away instead of drawing behind your windows, and a display plugged in while everything is covered no longer comes up black.

## 3.0.1
- **The welcome starts with the habitat.** It now opens by asking: the Ocean or the Web? The rest of the tour plays in the one you pick, so the Web gets its own tour (ringing silk, dropping a fly) too.
- **Came from ASCII Sharks? Meet the Web.** The hand-over skipped the welcome, so nothing told you about the Web. Now a single card does, once, with the Web live behind it: **Try the Web** switches to it, **Keep the Ocean** leaves everything as it was.

## 3.0
- **ASCII Sharks is now ASCII Animals.** A new app with a new name, because the ocean isn't the only place to watch any more. Pick a **habitat** in the 🐟 menu or in Settings.
- **The Web, a new habitat.** Spiders spin orb webs across your desktop, flies wander by and blunder into them, and a jumping spider hunts between the webs. It's a faithful port of [ascii-spiders](https://github.com/stackedlol/ascii-spiders) by @stackedlol. Move the pointer through a web and the silk rings; click bare desktop to drop a fly; hold the pointer still near the jumper and it may pounce. Choose your spiders (garden spiders, wasp spiders, golden orb weavers), and turn the flies or the jumper off if you like.
- **Coming from ASCII Sharks?** Just install ASCII Animals. The first time it opens, it quits ASCII Sharks, brings your settings over, skips the welcome and offers to move ASCII Sharks to the Trash. The two never run at the same time.
- **The Web costs no more than the Ocean.** On a two-display Mac, the Web used about 9.6% CPU at 30 fps against the Ocean's 12.7%, with the same WindowServer cost.
- Everything else carries over: Dark, Light and Calm, one habitat across your displays, the matching lock screen, self-updates and the menu. Logs now live in `~/Library/Logs/ASCII Animals`.

## 2.3
- **Updates install themselves.** When a new version is out, ASCII Sharks downloads it, checks it (GitHub's checksum, that it's this app at that version, its signature), swaps itself out and restarts. It takes a couple of seconds, with no disk image, no dragging and no Open Anyway. It waits while Settings is open. If any step fails, the version you have stays exactly as it was.
- **Or update by hand.** Turn off **Install updates automatically** in Settings and the menu offers **Update to …** instead: one click. **Check Now…** in Settings (or **Check for Updates…** in the menu) looks right away.
- Coming from 2.2.1 or earlier, this one last update is still by hand: download the DMG once more. Every update after that is a click.

## 2.2.1
- **The original app icon is back.** 2.2 shipped with a re-rendered icon in which the shark came out vertical. This restores the diagonal shark.

## 2.2
- **A proper welcome.** The first launch is a short, immersive tour you can play with: move the pointer, click for a splash, and pick a look. You can reopen it anytime from the menu.
- **Update notices.** ASCII Sharks checks GitHub once a day for a newer version (just the version number; nothing about you is sent) and tells you in the menu and with a notification. You can turn this off in Settings.
- **About, help and uninstall.** There's an About window. Report a Problem opens a GitHub issue that's already filled in, with no names or file paths, and nothing is sent until you submit it. Copy Diagnostics puts the same details on the clipboard. Uninstall puts your wallpaper back and removes everything.
- **⌃⌥⌘P pauses from anywhere.** You can also hide the menu-bar icon. Opening the app again brings Settings back.
- **A nicer install window.** It has its own artwork and a volume icon.
- If the app quit unexpectedly, the menu says so the next time and offers to report it.

## 2.1
- **One ocean across your displays.** Sharks patrol a screen each and now and then swim to the next one. Gaps between screens count as walls.
- **A redesigned Settings window.** It has a live preview, a shark line-up editor and clearer controls.
- **A status line in the menu.** It shows what the ocean is doing and why it's paused or slowed.

## 2.0
- **A native app.** It's rewritten in Swift and Metal, with no WebKit.
- **Easier on power.** It pauses when the desktop is covered, locked or asleep, and drops to 15 fps on battery.
- **Matches the lock screen.** A matching still becomes the system wallpaper while the app runs, and your own comes back when it quits.
- **Settings, presets, light and calm looks.** Builds are universal (Apple Silicon and Intel).
