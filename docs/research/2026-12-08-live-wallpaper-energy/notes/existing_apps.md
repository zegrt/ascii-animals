# How existing live-wallpaper apps keep energy and CPU cost down (macOS first, Windows/Linux for comparison)

Researched 2026-12-08. Extends `docs/plans/2026-11-27-perf-research-macos.md`; facts already there (the Backdrop 0.3% claim,
the Wallper M4 test headline, the Phosphene WallpaperAgent pipeline and occlusion monitor, the Aerials CPU complaints, the
Solvent-Duck/wallnetic/Wallps occlusion findings, the Firefox and Codex compositing numbers) are only referred to here, not
restated. Our baseline for comparison: ASCII Animals ~5.7% CPU (one core = 100%) on a 3024x1964 120 Hz panel, macOS 26;
WindowServer +5.2 points full screen vs +1.3 at a quarter of the area.

Source quality: almost every macOS number below is a **vendor claim or a vendor-run test**. I found **no independent
review (MacStories, 9to5Mac, AppleInsider, Notebookcheck) that measured a Mac live-wallpaper app's CPU, GPU, battery or
WindowServer cost**. Several pages (one Gadget Hacks review, Steam threads) were seen only as search excerpts; they are
flagged where used.

## 1. What macOS live-wallpaper apps render with, and what they do to save energy

### Takeaway
Every commercial macOS live-wallpaper app found is a **hardware-decoded video player** (or a web view, for Plash), and its
energy story is almost entirely **pausing**: full-screen app, desktop covered, on battery / Low Power Mode, display asleep,
high system load. Only Phosphene (open source) has graded tiers between "full" and "paused", and it implements them by
swapping to pre-transcoded lower-fps/lower-resolution video files, not by rendering less. Apple's own Aerials sidestep the
problem: on the desktop they are a still frame by default and only animate on the lock screen / screen saver.

### Cited Findings

**Plash (Sindre Sorhus) — web page as wallpaper (WKWebView in a window "right above the wallpaper")**
- FAQ: "Plash is not actually a wallpaper, but rather runs right above the wallpaper." Memory: "Plash uses very little
  memory. Usually around 40 MB. However, the websites you display can take up a lot of memory, and sometimes even have
  memory leaks." No CPU/energy figure is published. — [sindresorhus.com/plash](https://sindresorhus.com/plash)
- Energy features: "Automatically deactivate while on battery", a reload interval, a global on/off shortcut. FAQ notes
  macOS Low Power Mode can stop videos from autoplaying in the web view. — [sindresorhus.com/plash](https://sindresorhus.com/plash)
- The battery switch dates from 2020: issue #14 "Add preference to disable when on battery" — Sorhus: "While the web view
  used in Plash is pretty power efficient (It's not Chrome 😝), you don't want to waste any precious power when on battery."
  — [Plash #14](https://github.com/sindresorhus/Plash/issues/14)
- Open since 2020, never shipped: issue #15 "Static mode" — load the page once, screenshot it, show the screenshot instead of
  a live web view, refresh on the reload interval. Sorhus: "Some people have commented that this is wasteful. The reality is
  that it depends… Simple static websites take up very little CPU time"; the screenshot would happen "only on the interval
  ticks, which is at maximum every second, but more often every minute, so it would be more efficient." —
  [Plash #15](https://github.com/sindresorhus/Plash/issues/15)
- Plash source is no longer public (README), so its window level / occlusion handling cannot be inspected. —
  [github.com/sindresorhus/Plash](https://github.com/sindresorhus/Plash)

**Backdrop (Cindori) — video, Apple Silicon only, macOS 15+**
- Uses "your Mac's dedicated video decoding hardware"; "built 100% natively for macOS"; no frame-rate cap is mentioned;
  warns that "extremely large or unoptimized video files (not from Backdrop's curated collection) can still be more
  demanding." — [Cindori: live wallpapers performance](https://cindori.com/how-to/live-wallpapers-mac-performance)
- Pause rules: full-screen app → "pauses playback, freeing up resources"; desktop not visible → "automatically reduces its
  activity"; "continuously monitors system load and can dynamically adjust its resource usage" (no thresholds given). —
  same page
- Backdrop 2.8 added pause on battery or in Low Power Mode, and split **Pause** from **Stop** "so you can resume" (search
  excerpt of the Cindori blog). — [Cindori blog](https://cindori.com/blog)
- On macOS 26, Backdrop exposes Apple's split between a **Still** desktop and an **Animated** lock screen; on macOS 15 lock
  screen video is a separate option. — [Cindori: live wallpapers performance](https://cindori.com/how-to/live-wallpapers-mac-performance)

**Wallper — video (AVFoundation, H.264/HEVC), macOS 14.6+, Tahoe for lock screen**
- "The CPU never software-decodes 4K"; decoding runs on the media engine through AVFoundation. Pause triggers: full-screen
  window; on battery it "freezes on the current frame and shows it as a static image" (default since 1.3.5, can be turned
  off); system CPU load above ~80% ("Wallper steps aside"); "When the screen sleeps, decoding stops entirely." —
  [wallper.app/performance](https://www.wallper.app/performance),
  [Wallper battery test](https://www.wallper.app/blog/2026/07/live-wallpaper-battery-test-mac)
- Playback presets can cap resolution and frame rate, e.g. a 4K wallpaper capped to 1080p30 "decodes a quarter of the
  pixels". — [Wallper battery test](https://www.wallper.app/blog/2026/07/live-wallpaper-battery-test-mac)

**Phosphene (open source) — video inside Apple's WallpaperAgent, private WallpaperExtensionKit**
- `PlaybackPolicy.compute` returns the most restrictive of `full / reduced / minimal / paused`. Exact rules from source:
  **paused** on user pause, thermal `.critical`, battery < 10%, surface `suspended` (the agent says it is not being
  composited), a foreign screen saver, **Game Mode active**, **built-in backlight < 5%** ("The display is technically
  awake, so `screensDidSleep` doesn't fire"), desktop occluded, a full-screen app owning the display ("Catches what Game
  Mode can't — gamepolicyd never recognizes Wine games"); **minimal** on thermal `.serious` or on battery below 20%;
  **reduced** on thermal `.fair` or on battery. "The lock screen never reduces FPS by itself; only power and thermal do."
  — [PlaybackPolicy.swift](https://github.com/kageroumado/phosphene/blob/main/PhospheneExtension/PlaybackPolicy.swift)
- Reduced/minimal are implemented by **choosing a different file**: the app "transcodes optional lower-resolution variants
  via `VideoOptimizationService`"; `reduced` picks "the highest tier below the source rate, `minimal` the lowest", and a
  "Battery Saver" tier is a downscaled full-rate file. "Variants are advisory. A '1080p@30' variant won't be selected if
  Power-Monitor thinks we're on AC and idle." —
  [REFERENCE.md](https://github.com/kageroumado/phosphene/blob/main/REFERENCE.md),
  [VariantSelection.swift](https://github.com/kageroumado/phosphene/blob/main/PhospheneExtension/VariantSelection.swift)
- Pausing **ramps** the timebase rate down (and up) rather than cutting, then enters a "deep pause" after a timer;
  window-coverage changes ramp, other changes cut. —
  [PLAYBACK-STATE.md](https://github.com/kageroumado/phosphene/blob/main/PLAYBACK-STATE.md),
  [VideoRenderer.swift](https://github.com/kageroumado/phosphene/blob/main/PhospheneExtension/VideoRenderer.swift)
- Phosphene **bakes Wallpaper Engine scenes into video loops** instead of rendering them live: a helper renders the scene
  offscreen with translated WE shaders, finds the loop length by "rendering the scene for 30 seconds and picking the length
  at which it comes back to its start" (non-repeating scenes get "a one-second crossfade into its own opening"), and encodes
  at display size/4K/1440p/1080p, 30 or 60 fps, HEVC or H.264. Lost in the bake: sound, text and clocks, 3D models, audio
  visualizers. — [WALLPAPER-ENGINE.md](https://github.com/kageroumado/phosphene/blob/main/WALLPAPER-ENGINE.md)

**Apple Aerials (Sonoma 14 → Tahoe 26)**
- Behaviour on Sonoma: aerials "play as slow-motion video on the lock screen and freeze into the desktop wallpaper when you
  unlock"; motion stops while the display is off; Reduce Motion stops it (user reports, Apple Community). —
  [Apple Community 255157835](https://discussions.apple.com/thread/255157835),
  [Apple Community 255203140](https://discussions.apple.com/thread/255203140)
- On Tahoe, picking an aerial in Wallpaper settings gives a still desktop image; aerials animate as screen savers and
  "smoothly slow to a freeze-frame when you unlock" (MacRumors). —
  [MacRumors: Tahoe screen savers](https://www.macrumors.com/2025/08/09/macos-tahoe-new-screen-savers/)
- Even so, Sonoma users reported `WallpaperVideoExtension` at up to ~1 GB RAM and heavy CPU, plus `VTDecoderXPCService`
  load, worst on Intel Macs. Anecdotal, no Apple statement. —
  [Apple Community 255180158](https://discussions.apple.com/thread/255180158),
  [Mac Observer](https://www.macobserver.com/tips/how-to/high-ram-usage-wallpapervideoextension/)
- I found no Apple documentation of whether Aerials pause on battery. —
  (gap; search turned up nothing official)

**Others (store listings / vendor pages; behaviour only, no numbers)**
- 4K Live Wallpaper (Mac App Store): "smart auto-pause" when other apps are active, when a window goes full screen, or when
  the power source is disconnected (search excerpt of listing). —
  [App Store 1469182113](https://apps.apple.com/us/app/4k-live-wallpaper/id1469182113?mt=12)
- Reactive Wallpaper: renders each scene **with Metal** (real-time, like us) and pauses on unplug, full-screen app, or
  "when the screen is covered" (search excerpt). — [reactivewallpaper site](https://reactivewallpaper-website.pages.dev/)
- Muro (open source): a "Pause After" option plays briefly after a change, then holds a frame "so it uses zero CPU"
  (search excerpt). — [Setapp roundup](https://setapp.com/app-reviews/lively-wallpaper-alternative-for-mac)
- iWallpaper: one App Store user says its performance options "might help conserve battery, but they do not conserve
  CPU/GPU usage" (single user, unmeasured); Setapp says iWallpaper and Aerial "affect battery life and even make your GPU
  work hard because they run in a loop." — [App Store 1552826194](https://apps.apple.com/app/id1552826194),
  [Setapp](https://setapp.com/app-reviews/lively-wallpaper-alternative-for-mac)
- Wallpaper Play, "Dynamic Wallpaper" (App Store) and "Live Wallpaper" apps: I found no documentation of their render path
  or energy behaviour beyond generic store copy.

### Inferences
- The macOS market converged on: **video + media engine + aggressive pause, last frame held as a still**. Nobody ships a
  real-time renderer with published energy numbers; Reactive Wallpaper (Metal) publishes a pause policy only.
- Phosphene's lesson for us: graded tiers ("reduced on battery or thermal fair; minimal on battery < 20% or thermal
  serious; paused on Game Mode, backlight ~0, battery < 10%") are cheap to express for a real-time renderer — we can lower
  fps directly, which a video app can only do by pre-transcoding variants.
- Two pause triggers nobody else in our notes uses yet: **Game Mode active** and **built-in backlight below ~5%**
  (display dimmed to black but not "asleep").
- Holding the last frame as a still (Wallper on battery, Muro "Pause After", Apple's freeze-frame on unlock) is the common
  "zero cost" state; ramping into it (Phosphene, Apple) avoids a visible snap.
- Apple itself treats a moving desktop as too costly to run all day: on Tahoe the default desktop is the still frame and
  motion is a lock-screen/screen-saver feature.

### Gaps
- Plash's occlusion behaviour, window level and frame-rate handling (closed source).
- Render path and energy rules of Wallpaper Play, iWallpaper, the App Store "Dynamic Wallpaper" and generic "Live
  Wallpaper" apps.
- Whether Aerials pause on battery or Low Power Mode (no Apple doc found).

## 2. Published measurements of CPU, GPU, battery or WindowServer cost

### Takeaway
The only Mac numbers are vendor-run: video apps report **app-process CPU of ~0.3–1.5% of one core at 4K**, but **no source
isolates the WindowServer or GPU compositing cost** of any live wallpaper, which is the part that dominates our budget.
Our 5.7% app CPU is roughly 4–20× the video apps' claims; our +5.2 WS points have no published counterpart.

### Cited Findings
- Backdrop: "less than 0.3% CPU" on M1–M5 (no Mac model, display, codec or method given). —
  [Cindori](https://cindori.com/how-to/live-wallpapers-mac-performance); a third-party review says "we didn't measure
  CPU usage ourselves" — [The Sweet Bits](https://thesweetbits.com/tools/backdrop/)
- Wallper vendor test (M4 Mac mini, macOS 26.2, one 5092x2132 display, 4K loop, `ps` every 2 s for 90 s): app CPU
  **1.46% avg, 0.40% median, 3.80% p95, 4.40% peak** (one core = 100%), RSS ~55 MB; WindowServer 35.7% playing vs 42.2%
  with the app quit, i.e. "too small to separate from noise"; no GPU, watts or battery figures ("no battery percentages
  were invented"). — [Wallper battery test](https://www.wallper.app/blog/2026/07/live-wallpaper-battery-test-mac)
- Wallper marketing page: "≤5% used at 4K HEVC", a diagram showing "CPU~4%" and "GPU~62%" (no conditions), "1–3% extra
  drain", "Figures are typical results from internal testing on Apple Silicon at 4K HEVC with default settings." The 62%
  GPU figure is unexplained and conflicts in spirit with "negligible" claims elsewhere. —
  [wallper.app/performance](https://www.wallper.app/performance)
- Wallper's claims about competitors: software-rendered apps "5 to 15 percent of a core, sustained"; web-runtime apps
  "several hundred megabytes before the first frame plays"; alternatives were "several times higher every time…closer to an
  order of magnitude" — no named apps, no figures. —
  [Wallper battery test](https://www.wallper.app/blog/2026/07/live-wallpaper-battery-test-mac)
- Vivid Walls (Wallpaper Engine importer, Metal): a reviewer logged Activity Monitor **Energy Impact ≈ 6.8 on battery**
  (seen only as a search excerpt; page returned 403). Energy Impact is a relative score. —
  [Gadget Hacks](https://apple.gadgethacks.com/how-to/how-to-use-wallpaper-engine-wallpapers-on-mac-vivid-walls/)
- Lively (Windows) warns that Task Manager percentages mislead: a GPU idling below 500 MHz "may show very high usage while
  still drawing little power"; use clock-aware tools (GPU-Z). —
  [Lively wiki: Performance](https://github.com/rocksdanister/lively/wiki/Performance)
- Windows compositor cost is real and reported: Lively users see high **DWM** GPU load; the developer: "When wallpapers are
  run on different gpu there will be lot of copying between memory buffers… this will result in high usage of dwm." —
  [Lively #556](https://github.com/lively-community/lively/issues/556)
- Windows anecdotes: a web wallpaper ("Rain") at **30–40% of a GTX 1660 Super** — [Lively #2363](https://github.com/lively-community/lively/issues/2363);
  Lively ~20% CPU with a maximized window not pausing — [Lively #2182](https://github.com/lively-community/lively/issues/2182);
  >30% CPU in battery saver despite pause setting — [Lively #1642](https://github.com/lively-community/lively/issues/1642).
- powermetrics milliwatt values "aren't calibrated and making assumptions about their accuracy is hazardous" (Eclectic
  Light); a forum comparison found software readings understating wall power by 30–80% (loose, non-simultaneous). —
  [Eclectic Light](https://eclecticlight.co/2023/11/07/estimating-energy-use-for-apple-silicon-chips/),
  [AnandTech forum](https://forums.anandtech.com/threads/apple-silicon-soc-thread.2587205/post-41544968)

### Inferences
- Video apps' tiny CPU numbers are app-process only; the decode runs on the media engine and the composite in
  WindowServer/GPU, neither of which they report. A fair comparison with our 5.7% must add WS (+5.2 for us; unknown for
  them).
- Wallper's own WS data (35.7 vs 42.2, noisy) at least does not show a large WS penalty for a 4K full-screen video at its
  frame rate — but the run was 90 s with a busy baseline, so it neither proves nor disproves anything.
- Our measurement method (A/B on WS, area scaling) is already more rigorous than anything published for this category;
  publishing it would be novel.

### Gaps
- No independent review measured any Mac live wallpaper (searched MacStories/9to5Mac/AppleInsider-style coverage; none).
- No published WindowServer or GPU-power figure for any live wallpaper, on any macOS version.
- No battery-hours figure for any Mac live wallpaper.

## 3. Windows (Wallpaper Engine, Lively) and Linux (mpvpaper, xwinwrap, KDE, GNOME): energy rules and occlusion detection

### Takeaway
Windows apps expose a **per-condition matrix** (other app focused / maximized / full screen / playing audio / on battery /
remote desktop → keep running, pause, or stop-and-free-memory) plus a **global FPS cap** and per-app rules. Occlusion is
detected by geometry, not by compositor feedback: Lively's default is a **grid of tiles with a 95% coverage threshold**.
On Wayland, the compositor tells the wallpaper when it is hidden (frame callbacks), which is the cleanest model, but
compositors define "hidden" narrowly (full screen only).

### Cited Findings

**Lively Wallpaper**
- Pauses all wallpaper types when full-screen apps or games run; pause by running application; "Other Application Focused
  → Pause" (desktop only); pause on battery. — [Lively wiki: Performance](https://github.com/rocksdanister/lively/wiki/Performance)
- **Pause Algorithm** setting: **Grid (default)** — screen split into tiles, window intersection computed, pause at
  `ProcessMonitorGridTileCoverageThreshold` = **95%**, described as reliable across window arrangements and displays, with
  a debug "Grid Detection Overlay"; **All Process** (any app covering the screen; fails "in some situations like multiple
  window side by side"); **Foreground Process** (only the active app); **Direct3D** (exclusive full screen only, "not
  recommended"). — [Lively wiki: Performance](https://github.com/rocksdanister/lively/wiki/Performance)
- Earlier heuristics misfired: "A maximally expanded Window is treated as a full screen, even if it does not cover the
  desktop" — [Lively #303](https://github.com/lively-community/lively/issues/303); "Wallpaper keeps playing when
  non-focused window is full screen" — [Lively #2171](https://github.com/lively-community/lively/issues/2171).
- No global FPS limit; web wallpapers may ship their own "render scaling" settings. Video: "Every gpu, including Intel HD
  graphics have dedicated hardware to decode video"; verify in Task Manager's "Video Decode" engine. —
  [Lively wiki: Performance](https://github.com/rocksdanister/lively/wiki/Performance)
- Feature request for a **"Reduced" mode** (lower fps when an app is focused instead of pausing) was declined: "This is not
  supported with WebView2… Website wallpapers have first priority.. I generally don't implement global features if it
  does not work for it." (rocksdanister, Nov 2025). — [Lively #3003](https://github.com/lively-community/lively/issues/3003)
- Battery pause/resume has a GPU-switching pitfall on hybrid laptops: resuming on plug-in ran laggy on the iGPU until the
  wallpaper was set again; dev suggests "a simple restart wallpaper when plugged into power option". —
  [Lively #2998](https://github.com/lively-community/lively/issues/2998)

**Wallpaper Engine**
- Performance tab has separate conditions "Other application focused", "Other application maximized", "Other application
  fullscreen", "Other application playing audio" and "Laptop on battery", each with Keep running / Pause / Stop (free
  memory) / Mute; plus per-application rules (e.g. "Condition: Is playing audio | Wallpaper Playback: Keep Running"). The
  help centre suggests setting full screen to "Stop (free memory)". —
  [WE help: application rules](https://help.wallpaperengine.io/en/functionality/applicationrules.html),
  [WE help: game performance](https://help.wallpaperengine.io/en/performance/game.html),
  [WE help: audio intermittent](https://help.wallpaperengine.io/en/audio/intermittent.html)
- Detection is size-based: a window "the size of your monitor" is treated as maximized, and Windows 11 misdetection and
  false triggers (e.g. a dimmer overlay app counted as maximized) are reported (Steam threads, search excerpt). —
  [Steam discussion](https://steamcommunity.com/app/431960/discussions/2/3374780959386084217/)
- "By default, Wallpaper Engine pauses itself while you are in-game." —
  [WE help: game performance](https://help.wallpaperengine.io/en/performance/game.html)
- FPS cap: web wallpaper docs — "Performance is very important when it comes to wallpapers"; "Wallpaper Engine does not
  limit the frame rate of web wallpapers for you"; `requestAnimationFrame` "runs at the refresh rate of the display and
  ignores the user's FPS setting", so the sample defaults to **30 fps** until the engine reports the user's value; when
  paused, the engine withholds rAF/timers and pauses CSS animations and media, but workers, WebSockets, CSS transitions and
  `element.animate()` keep running unless the wallpaper stops them. — [WE docs: FPS limiter](https://docs.wallpaperengine.io/en/web/performance/fps.html)
- Third-party guides cite a "Render FPS when on battery" option (recommended 15) — not confirmed in official docs. —
  [checkfps.io](https://checkfps.io/en/optimize-fps/wallpaper-engine)

**Linux**
- mpvpaper (wlroots layer shell): `--auto-pause` "Automagically pause mpv when the wallpaper is hidden… Reduces CPU usage
  seamlessly"; `--auto-stop` stops mpv and runs a holder program to also free RAM; `--auto-mode FULL|MAX|ACTIVE` extends
  the trigger to full-screen, maximized or active windows. Hidden-detection uses the Wayland **surface frame callback**:
  "Whatever 'hidden' means is up to compositor. As for Sway, 'hidden' is if there is a fullscreen window"; "mpvpaper will
  still draw/render even if there is a normal window"; "This feature is at best a hack that works on some compositors";
  1–2 s latency. — [mpvpaper man page](https://raw.githubusercontent.com/GhostNaN/mpvpaper/master/mpvpaper.man)
- KDE Plasma built-in animated-image wallpaper **stops when a window is maximized** by design ("maximized window monitor"
  in AnimatedImageComponent.qml), which also froze the lock screen (bug). — [KDE bug 460910](https://bugs.kde.org/show_bug.cgi?id=460910),
  [KDE bug 515241](https://bugs.kde.org/show_bug.cgi?id=515241) (Plasma 6.5.5)
- KDE animated GIF wallpapers "don't use hardware acceleration", decoding on the CPU; cost grows with resolution, frame
  count and monitors. — [KDE bug 483602](https://bugs.kde.org/show_bug.cgi?id=483602)
- Smart Video Wallpaper Reborn (Plasma 6): pause on maximized/full-screen window, active window, any window present, or
  never; battery threshold pauses video **and disables blur**; pause when screen off or locked. —
  [GitHub](https://github.com/luisbocanegra/plasma-smart-video-wallpaper-reborn),
  [KDE Store](https://store.kde.org/p/2139746)
- Pause-on-minimized fails on KWin/Wayland. — [KDE bug 511178](https://bugs.kde.org/show_bug.cgi?id=511178)

### Inferences
- The industry-standard occlusion test is **geometric coverage ≥ ~95% of the screen** (Lively grid, Phosphene grid,
  Solvent-Duck grid). Simple "is anything maximized/focused" heuristics produce well-documented false positives and
  negatives (Lively #303, #2171; WE dimmer-overlay reports).
- Windows apps let the user choose per-condition behaviour; the default for full screen is pause, and "Stop (free
  memory)" is offered for games. For a Mac wallpaper, full-screen apps already hide the desktop entirely, so "stop" is
  free to adopt.
- Lively's refusal of a "reduced fps when focused" tier is a WebView2 limitation, not a judgement that it is useless; a
  native Metal renderer can offer it trivially (Phosphene's `reduced` tier is the Mac analogue).
- The "Mute / audio" condition is irrelevant to us; the "remote desktop" and "Game Mode" conditions are worth copying.
- KDE's "disable blur on battery" echoes our open question about translucency above the wallpaper costing WS work.

### Gaps
- Wallpaper Engine's official docs on the "Laptop on battery" option and on how maximized/full-screen is detected
  (only forum excerpts found).
- No measured savings from any Windows/Linux pause or fps setting.
- GNOME: no first-party animated wallpaper with energy logic found.
- xwinwrap: no energy-relevant documentation or pause logic found.

## 4. Is a pre-rendered video loop (hardware H.264/HEVC) cheaper than real-time rendering on Apple Silicon?

### Takeaway
For the **app process**, almost certainly yes: hardware-decoded video costs well under 1–2% of a core (vendor tests) and
hardware VP9 on an M2 Pro was "almost non-discernible" from idle, versus our 5.7%. But **no published A/B exists**, and
a full-screen video still damages the whole wallpaper layer every frame, so it would **not** remove the WindowServer
composite cost that is our larger lever. Phosphene's choice to bake Wallpaper Engine scenes into HEVC loops shows a
developer judged video cheaper than live shaders, but at the cost of interactivity, randomness, text and audio.

### Cited Findings
- M2 Pro MacBook Pro, 4K HDR full-screen YouTube in Firefox: software AV1 "consumes 10 times more energy than playing a
  VP9 one" (hardware); hardware VP9 power was "so low… that the moment the video plays is almost non-discernible from the
  moment the computer is idle." No absolute watts in text (graphs only). Oct 2023. —
  [xtof.info](https://www.xtof.info/AV1-decoding-energy-usage.html)
- M1 Mac mini, 4K VP9 YouTube: Safari (hardware decode) GPU averaged ~2 mW over 4–5 min; Chrome ~2× Safari's total power;
  "decoding video using a chip built for the sole purpose of decoding video can dramatically affect power consumption." —
  [singhkays pt 1](https://singhkays.com/blog/apple-silicon-m1-video-power-consumption-pt-1/),
  [singhkays pt 2](https://singhkays.com/blog/apple-silicon-m1-video-power-consumption-pt-2/)
- Wallper app process at 4K on M4: 1.46% avg / 0.40% median of a core; its FAQ estimates decode cost on battery at
  "roughly 1 to 1.5 percent of one core". — [Wallper battery test](https://www.wallper.app/blog/2026/07/live-wallpaper-battery-test-mac)
- Wallper claims software-rendered wallpapers run "5 to 15 percent of a core, sustained" (unnamed apps, no data) — the
  bracket our 5.7% falls into. — same source
- Wallpaper Engine (developer statements seen as Steam search excerpts, threads not individually opened): "scene
  wallpapers are rendered in real time and they are basically video games"; for video, "you cannot downscale a video on the
  fly, your graphics card still has to decode the original resolution." The store page says "3D, 2D and video based
  wallpapers will perform best, while websites and applications will require more resources." —
  [Steam discussions](https://steamcommunity.com/app/431960/discussions/2/348292787752194564),
  [Steam store sub](https://store.steampowered.com/sub/89783)
- Phosphene converts WE scenes to looping HEVC/H.264 at 30 or 60 fps; non-repeating scenes get a 1 s crossfade; text,
  clocks, 3D and audio-reactive content are dropped. — [WALLPAPER-ENGINE.md](https://github.com/kageroumado/phosphene/blob/main/WALLPAPER-ENGINE.md)
- Counter-evidence that video is not automatically cheap: Apple's own `WallpaperVideoExtension` drew heavy CPU/RAM for
  many Sonoma users. — [Apple Community 255180158](https://discussions.apple.com/thread/255180158)

### Inferences
- App-side saving: likely from ~5.7% to ~0.5–1.5% of a core. WS-side saving: likely ~zero for a full-screen loop at the
  same fps, because a video frame, like our frame, replaces the whole layer's contents (see earlier notes: whole-layer
  invalidation). The earlier note that WS cost scales with damaged area (+5.2 full vs +1.3 quarter) applies to video too.
- A video loop also adds GPU/DRAM traffic for decode output and scaling to 3024x1964, which none of the sources quantify.
- Fit for ASCII art: thin glyph edges at native 2× resolution need high bitrate HEVC to avoid ringing/blocking; loops lose
  procedural variety (random animal paths) and seamless looping must be engineered (Phosphene's 30 s search + crossfade).
  A hybrid is possible: pre-render only an ambient layer as video and keep sprites live — but that adds a second
  full-screen layer to composite.
- The bigger, cheaper lessons from video apps are their **pause rules**, not their codec.

### Gaps
- No A/B measurement anywhere of the same animation as a Metal renderer vs an HEVC loop on Apple Silicon (app CPU, WS CPU,
  GPU power, package power).
- No absolute media-engine power figure for H.264/HEVC playback on M-series (the sources found give graphs or relative
  statements only).
- No data on WS cost of `AVPlayerLayer`/`AVSampleBufferDisplayLayer` versus `CAMetalLayer` at equal fps and area.

## 5. What the developers say about cost, in their own words

### Takeaway
Developers consistently frame cost as **"depends on content" + "pause when unseen"**, and frame-rate caps as the user's
choice. Nobody claims a moving wallpaper is free; the most candid statements come from Sorhus (Plash), rocksdanister
(Lively) and the Wallpaper Engine docs.

### Cited Findings
- Sindre Sorhus (Plash): "While the web view used in Plash is pretty power efficient (It's not Chrome 😝), you don't want to
  waste any precious power when on battery." — [Plash #14](https://github.com/sindresorhus/Plash/issues/14)
- Sorhus: "Some people have commented that this is wasteful. The reality is that it depends. You can load resource hungry
  websites or you can load simple static websites." — [Plash #15](https://github.com/sindresorhus/Plash/issues/15)
- rocksdanister (Lively): "Website wallpapers have first priority.. I generally don't implement global features if it does
  not work for it." — [Lively #3003](https://github.com/lively-community/lively/issues/3003); on DWM load: "When
  wallpapers are run on different gpu there will be lot of copying between memory buffers… this will result in high usage
  of dwm." — [Lively #556](https://github.com/lively-community/lively/issues/556)
- Wallpaper Engine docs: "Performance is very important when it comes to wallpapers"; "we recommend you apply the FPS
  limit from there rather than setting an individual FPS limit on your wallpaper." —
  [WE docs: FPS limiter](https://docs.wallpaperengine.io/en/web/performance/fps.html)
- mpvpaper (GhostNaN): hidden detection "is at best a hack that works on some compositors"; "it's heavily recommended to
  also use the --auto-mode option". — [mpvpaper man page](https://raw.githubusercontent.com/GhostNaN/mpvpaper/master/mpvpaper.man)
- Phosphene: "A fullscreen app owning the display pauses unconditionally: the wallpaper is invisible and the app wants the
  hardware"; "Below this brightness the screen is effectively invisible even though `screensDidSleepNotification` hasn't
  fired, so playback pauses." — [PlaybackPolicy.swift](https://github.com/kageroumado/phosphene/blob/main/PhospheneExtension/PlaybackPolicy.swift)
- Cindori (Backdrop): "Backdrop's impact on your battery life is negligible" — while another Cindori article concedes every
  animated wallpaper uses some resources. — [Cindori](https://cindori.com/how-to/live-wallpapers-mac-performance)
- Wallper: a paused wallpaper "costs nothing"; screen brightness is "a far larger battery lever than any well-built
  wallpaper." — [Wallper battery test](https://www.wallper.app/blog/2026/07/live-wallpaper-battery-test-mac)

### Inferences
- A short, honest energy FAQ in the developers' register would fit our app: what we pause on, what fps we run, and the
  measured app + WindowServer cost — something no competitor publishes.
- Feature checklist distilled from all of the above (most-common first): pause on full-screen app; pause when desktop
  ≥95% covered; pause/still on battery and Low Power Mode; stop at display sleep, lock and screen saver; pause under high
  system load; pause in Game Mode; pause at ~zero backlight; graded reduced/minimal fps on battery and thermal pressure;
  ramp into pause and hold the last frame; global user fps cap.

### Gaps
- No changelog or developer statement found from iWallpaper, Wallpaper Play or the App Store "Dynamic Wallpaper" makers.
- No developer of a real-time (Metal/shader) macOS wallpaper has published cost figures.
