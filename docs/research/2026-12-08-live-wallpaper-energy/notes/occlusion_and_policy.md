# Knowing when a desktop-level wallpaper can't be seen, and pause/throttle policy (macOS)

Date: 2026-12-08. Read-only web research plus a look at the Plash GitHub tarball; nothing was run on a Mac.
Extends `docs/plans/2026-11-27-perf-research-macos.md` section 6. That earlier material is not repeated here unless new
evidence changes it.
Labels: **[D]** documented by Apple; **[O]** observed by others (issues, PRs, forums, vendor pages, source code);
**[I]** my inference. Version note: the calendar runs macOS 26 (Tahoe, 2025) and then macOS 27 (2026), whose builds are
numbered 26x. The owner's machine is Darwin 25.6, which is macOS 26.6. Some reports below come from macOS 27.

## 1. Does NSWindow occlusion fire for desktop-level windows (covered, full-screen, Spaces, Stage Manager, Mission Control)?

### Takeaway
Apple documents occlusion only in general terms. No Apple source covers desktop-level windows. The field reports conflict.
Ordinary opaque app windows *can* mark a desktop-level window (or a probe one level above it) as not visible. That is the
owner's macOS 26 result and a macOS 27 probe experiment. Other projects saw "never covered", or state that flaps or goes
stale during Space and full-screen transitions. I found **no** public reports, for any macOS version, that isolate full-screen,
Spaces, Stage Manager or Mission Control for desktop-level windows. Treat occlusion as a fast hint that must be backed by a
window-list check.

### Cited Findings
- [D] Apple's energy guide tells apps to stop work when `occlusionState` lacks `.visible`, using
  `NSWindowDidChangeOcclusionStateNotification` / `NSApplicationDidChangeOcclusionStateNotification`. It says nothing about
  window levels. — [Apple: Work When Visible](https://developer.apple.com/library/archive/documentation/Performance/Conceptual/power_efficiency_guidelines_osx/WorkWhenVisible.html)
- [D/O] `isVisible` stays true when a window is covered. `occlusionState.contains(.visible)` is the right check. — [Apple Developer Forums 71171](https://developer.apple.com/forums/thread/71171)
- [O, macOS 27.2.1 build 26B131] A probe experiment for open-wallpaper-engine-mac used a 32×18 grid of tiny transparent,
  click-through windows at `CGWindowLevelForKey(.desktopWindow) + 1` per display. Probes behind Chrome, Spotify, the Claude
  app and a Java game read **covered**. Notes, Mail, Finder and Photos read covered except at rounded window corners.
  Probes behind Ghostty (alpha 0.55 + blur) and Vesktop (vibrancy) stayed **visible**. A borderless window with opaque
  content read as covered even with `isOpaque = false`. Alpha-0.55 borderless test windows read visible. "The state changed
  within about 0.1 s after a test window appeared." Not tested: macOS 14, 15, 26; native full screen; Spaces; Stage Manager;
  Mission Control. — [open-wallpaper-engine-mac #661](https://github.com/deepratna-awale/open-wallpaper-engine-mac/issues/661)
- [O] Same issue: "with desktop icons shown, the wallpaper window sits above this level and covers the probes." The probes
  must sit one level above whatever the app draws. — [#661](https://github.com/deepratna-awale/open-wallpaper-engine-mac/issues/661)
- [O, owner, macOS 26] A plain window covering the desktop paused ASCII Animals through occlusion. — (brief)
- [O, contradicting] "NSWindow.occlusionState never reports desktop-level windows as covered by ordinary app windows".
  This project switched to 1 Hz window-list polling. — [Solvent-Duck/macOS-wallpaperengine PR #1](https://github.com/Solvent-Duck/macOS-wallpaperengine/pull/1)
  wallnetic removed its observer because desktop-level occlusionState "flaps around windowed apps and caused hitching". —
  [wallnetic #306](https://github.com/fatihkan/wallnetic/issues/306) (macOS versions not stated in my earlier notes)
- [O, version not stated] **Stale state after Space and full-screen transitions** (normal-level window, a terminal app).
  After a Space transition, `occlusionState` stayed stale and the display link stayed suspended, so the app repainted at
  about 5 fps. Fix shipped in v1.23.0 (Nov 2026): observe the full-screen transition notifications, ignore occlusion reads
  during the animation, and add a 100 ms `activeSpaceDidChangeNotification` backstop that re-reads the state. —
  [goblin-portal #302](https://github.com/griffinwork40/goblin-portal/issues/302)
- [O] Spaces: window level orders windows only *within* a Space. A full-screen app gets its own Space, and Space filtering is
  applied after level sorting. — [Noticky: macOS window levels](https://www.noticky.app/en/blog/macos-window-levels-explained)
  (third-party blog)
- [O] Another project found that a window which had never composited reported the "composited" bit clear even though its
  content was readable, and gated on that bit instead of Space membership. — [JeffreyJYZ/crust PR #107](https://github.com/JeffreyJYZ/crust/pull/107)
  (seen as a search snippet only; not fetched)
- [O] Stage Manager (macOS 13+): no occlusion reports found. Related bugs: Stage Manager added a window state that Java AWT
  mishandles, and thumbnails use a "Gesture Blocking Overlay" window. —
  [OpenJDK client-libs-dev, Feb 2023](https://mail.openjdk.org/pipermail/client-libs-dev/2023-February/010714.html)
  On macOS 13.0, hiding an app with Stage Manager on left the desktop missing until clicked. —
  [Apple Community 254322575](https://discussions-cn-prz.apple.com/thread/254322575)
- [O] Browser parallel: Firefox's `document.visibilityState` stays "visible" for windows occluded by other windows on macOS
  (open bug). — [Mozilla 1779557](https://bugzilla.mozilla.org/show_bug.cgi?id=1779557)

### Inferences
- [I] The reports differ in their setups. "Never covered" could come from (a) a window at exactly `kCGDesktopWindowLevel`
  under Finder's full-screen desktop-icon window, (b) a non-opaque layer or window, or (c) an older macOS. The owner's
  window and the #661 probes are evidently treated as occludable. WindowServer computes occlusion from the opaque regions of
  the windows above. The Finder icon window is transparent, so it does not occlude. Translucent or blurred windows also do
  not count as occluders.
- [I] Full-screen app or another Space: the desktop-level window is not on screen in that Space. The window server should
  report not-visible, as for any window off the active Space. That is the most likely case to work, but nobody has a
  desktop-level report. Owner test needed.
- [I] Mission Control and Stage Manager: Mission Control shows the desktop (the wallpaper is visible behind the window
  thumbnails), so pausing is not even desired. Stage Manager leaves the desktop visible at the sides. Window-list coverage
  should handle it naturally, because the strip thumbnails belong to WindowManager/Dock, which are not `.regular` apps.
- [I] Flapping and staleness are real risks. Debounce the visible→hidden direction (about 0.5–1 s) and make hidden→visible
  immediate. Re-check after `activeSpaceDidChange` and the full-screen transition notifications.

### Gaps
- No per-version (macOS 12–26) reports for desktop-level windows in full screen, Spaces, Stage Manager or Mission Control. A
  15-minute owner test matrix would settle it: log `occlusionState` with timestamps per scenario on macOS 26.6.
- No Apple statement on how occlusion treats translucent, blurred or Liquid Glass windows.

## 2. Alternatives: window list, ScreenCaptureKit, Space notifications, private CGS; permissions, cost, what other apps do

### Takeaway
The proven fallback is `CGWindowListCopyWindowInfo(.optionOnScreenOnly | .excludeDesktopElements)`. Count only regular,
unhidden apps' windows at layers 0 up to below the pop-up-menu level. Rasterise their bounds on a coarse grid per screen
`visibleFrame`. Call it "covered" at 95–97%. Re-check on app activation, Space change and a slow timer. Bounds, layer, PID
and owner need no Screen Recording permission. Window titles do, and so does all of ScreenCaptureKit, so avoid SCK for this.

### Cited Findings
- [O] **Phosphene** `OcclusionMonitor` (macOS, Aerials pipeline):
  - window list with `.optionOnScreenOnly` + `.excludeDesktopElements`;
  - counts layers ≥0 and below the pop-up-menu level, so borderless full-screen games still count but system overlays do not;
  - counts only apps with `.regular` activation policy that are not hidden ("a hidden app covers nothing, even if the window
    server still lists its windows");
  - coarse grid rasterisation, no double-counting; occluded at ≥95% of `visibleFrame`;
  - separate "full-screen app owns this display" test (native full-screen Spaces and borderless games) that **pauses
    unconditionally**, regardless of the "Pause When Hidden" setting;
  - triggers: `didActivateApplication`, `didDeactivateApplication`, `activeSpaceDidChange`, startup, plus an
    `NSBackgroundActivityScheduler` poll every 10 s (5 s tolerance, utility QoS) for moves and resizes, which have no
    notification;
  - it lives in the main app because the sandboxed extension cannot call CGWindowList; no Stage Manager handling.
  — [Phosphene OcclusionMonitor.swift](https://github.com/kageroumado/phosphene/blob/main/Phosphene/OcclusionMonitor.swift)
- [O] **open-wallpaper-engine-mac** (macOS):
  - "Applications Cover the Display" uses a **97% rectangle rule**;
  - an optional "Check for see-through windows" takes window snapshots, which needs Screen Recording. The purple recording
    indicator appeared about every 5 s on each covered display, and users turned it off;
  - the snapshot read blur and vibrancy windows as opaque;
  - proposed fix: the probe windows from section 1, used only to *un-pause* (veto) a display the rectangle rule calls
    covered;
  - fallback idea: an allowlist of apps that never count as covering.
  - Closed via PR #662.
  — [#661](https://github.com/deepratna-awale/open-wallpaper-engine-mac/issues/661)
- [O] Solvent-Duck: 1 Hz window-list poll, 32×18 grid per screen visible frame, bounds only, no permission. —
  [PR #1](https://github.com/Solvent-Duck/macOS-wallpaperengine/pull/1). Wallps: occlusionState plus a 2 s poll. —
  [Wallps](https://github.com/Srimi1/Wallps)
- [O] **Permissions:** `kCGWindowName` is populated only with the Screen Recording privilege (since macOS 10.15). —
  [Apple Forums 126860](https://developer.apple.com/forums/thread/126860)
  A third-party crate says PID, layer and bounds still come back without permission, and the name is redacted to "" in newer
  releases (it says from 12.3). — [car-desktop windows.rs](https://docs.rs/crate/car-desktop/0.26.0/source/src/macos/windows.rs)
  Apple's reference does not document which keys are gated. On a macOS 27 beta, owner names came back without permission
  (unlike Tahoe). Use `CGPreflightScreenCaptureAccess` to test permission, not nil keys. —
  [Apple Forums 839069](https://developer.apple.com/forums/thread/839069)
- [D, known API, not re-fetched] ScreenCaptureKit's `SCShareableContent` requires Screen Recording permission. On macOS 15+ it
  triggers periodic re-confirmation prompts, as forum threads about Sequoia re-prompting note. —
  [Apple Forums 760112](https://developer.apple.com/forums/thread/760112)
  SCK is "NOT a full replacement for CGWindowListCreateImage" (thread title). —
  [Apple Forums 849969](https://developer.apple.com/forums/thread/849969)
- [O] **Windows apps:**
  - **Lively's** default "Grid" pause algorithm tiles the screen and intersects window rects, with a **95%** coverage
    threshold (`ProcessMonitorGridTileCoverageThreshold`). Alternatives: "All Process", "Foreground Process" (only the active
    app) and "Direct3D" (exclusive full screen; not recommended). — [Lively wiki: Performance](https://github.com/rocksdanister/lively/wiki/Performance)
  - **Wallpaper Engine** has separate "Other application focused / maximized / fullscreen" rules, each with Keep running /
    Mute / Pause / Stop (free memory). It "pauses itself while you are in-game" by default, and adds per-app rules. —
    [WE help: games](https://help.wallpaperengine.io/en/performance/game.html);
    [Steam discussion](https://steamcommunity.com/app/431960/discussions/2/3374780959386084217/)
- [O] **Plash** (sindresorhus) is closed source now: "The app is no longer open-source". I found no evidence of automatic
  occlusion pausing. Open issue #154 asks for a *manual* pause/unpause shortcut. —
  [Plash readme](https://github.com/sindresorhus/Plash); [Plash #154](https://www.goodfirstissue.org/sindresorhus/Plash/issues/154)
- [O] Backdrop (Cindori) says it pauses for full-screen apps and when the desktop isn't visible (method not disclosed). —
  [Cindori](https://cindori.com/how-to/live-wallpapers-mac-performance)
  Wallper pauses for a full-screen app in front, when windows hide the wallpaper, above 80% system CPU (debounced across
  monitors), and on battery (default since 1.3.5). Method not disclosed. —
  [Wallper battery test](https://www.wallper.app/blog/2026/07/live-wallpaper-battery-test-mac)

### Inferences
- [I] Private `CGSCopyManagedDisplaySpaces` / `CGSGetActiveSpace` would tell which Space is full screen, but nobody above
  needs it. Phosphene finds full screen from public geometry (a regular app's window covering the whole `frame`, not just
  `visibleFrame`). Avoid private SPI: no App Store risk, and none is needed.
- [I] Cost: no benchmark exists for `CGWindowListCopyWindowInfo` (as noted before). Event-driven checks plus a 2–10 s poll are
  cheap next to 30 fps rendering. While *paused*, the poll is the only work. Keep it slow (Phosphene's 10 s with tolerance)
  and let activation and Space notifications give fast reaction.
- [I] Recommended hybrid for ASCII Animals:
  - pause = (window-list says ≥95% covered OR a full-screen app owns the display) AND occlusion agrees, or window-list alone
    after a debounce;
  - resume = occlusion `.visible` OR window-list < threshold, immediately;
  - an occlusion-driven resume event makes reaction instant even when the poll is slow.

### Gaps
- No measured CPU cost of `CGWindowListCopyWindowInfo` per call on Apple silicon.
- No public algorithm detail for Backdrop, Wallper or Plash.

## 3. Partial coverage: lower fps or pause the parts nobody sees

### Takeaway
Every app I found uses a single threshold per display: pause at 95% (Phosphene, Lively) or 97% (OWE). None scales fps by
visible fraction or skips covered regions. With one full-screen CAMetalLayer, per-region pausing only helps if rendering is
split into tiles or layers (see earlier notes, section 2).

### Cited Findings
- [O] Thresholds: Phosphene ≥95% of `visibleFrame`; Lively Grid 95%; OWE 97% rectangle rule. Lively notes its
  "All Process" mode fails with "multiple windows side by side", which is why it uses the grid. —
  [Phosphene](https://github.com/kageroumado/phosphene/blob/main/Phosphene/OcclusionMonitor.swift);
  [Lively wiki](https://github.com/rocksdanister/lively/wiki/Performance);
  [OWE #661](https://github.com/deepratna-awale/open-wallpaper-engine-mac/issues/661)
- [O] Translucency trap: a translucent window that leaves the scene showing kept the GPU at about 6%. Pausing under it would
  freeze visible content. Rectangle rules cannot tell the difference, so OWE added probes or an allowlist as a veto. —
  [#661](https://github.com/deepratna-awale/open-wallpaper-engine-mac/issues/661)
- [O] Earlier notes: WindowServer culls fill for regions under opaque windows. The Codex spinner's GPU use collapsed when
  covered. — [OpenAI community](https://community.openai.com/t/very-high-gpu-usage-when-codex-is-active-window-report-md-and-reproduction-scripts-included/1385270)

### Inferences
- [I] A middle tier is cheap to add and justifiable. At, say, ≥75% covered, drop to a low rate (e.g. half) rather than
  pause. Little is visible, but a slow animation in a visible strip still looks alive. No app was found doing this, so it is
  a novel policy. Validate it with the owner's eyes.
- [I] Region skipping: skip simulation and drawing for covered cells, but still present full frames. That saves our GPU and
  CPU, not WindowServer. It is only worth it if profiling shows app-side cost matters.
- [I] Per-display decisions matter. Phosphene and OWE decide per display, and each display can pause on its own.

### Gaps
- No measurements of energy saved by partial-coverage throttling on macOS.

## 4. Power policies: battery, Low Power Mode, thermal, display sleep, screen saver, lid, idle user

### Takeaway
The common baseline is:
- always pause under a full-screen app;
- pause when ≥95% covered;
- pause on battery (an option; on by default in Wallper and Lively-style apps);
- pause at display sleep and screen lock;
- reduce under Low Power Mode or thermal pressure.

Idle-user throttling is rare in wallpaper apps. The input-idle API exists but nobody I found uses it for wallpapers.

### Cited Findings
- [O] Wallper: pause on battery is the default since 1.3.5, and playback on battery is opt-in; pause above 80% system CPU
  with a multi-monitor debounce to avoid "flapping"; frame-rate or resolution presets (e.g. 1080p30). —
  [Wallper](https://www.wallper.app/blog/2026/07/live-wallpaper-battery-test-mac)
- [O] Phosphene policy tiers are full / reduced / minimal / paused, driven by thermal state, battery and occlusion. A
  full-screen app pauses unconditionally. —
  [Phosphene](https://github.com/kageroumado/phosphene) (earlier notes); [OcclusionMonitor](https://github.com/kageroumado/phosphene/blob/main/Phosphene/OcclusionMonitor.swift)
- [O] Lively: fullscreen apps or games pause playback completely ("~0% cpu, gpu"). It can pause on battery (laptop or UPS),
  pause by foreground app, pause on remote desktop, and play "desktop only" (Other Application Focused → Pause). gHacks calls
  pause-on-battery the most effective laptop setting. —
  [Lively wiki](https://github.com/rocksdanister/lively/wiki/Performance); [Lively repo](https://github.com/rocksdanister/lively);
  [gHacks review](https://www.ghacks.net/2020/12/27/lively-wallpaper-may-be-the-ultimate-wallpaper-app-for-windows/)
- [O] Wallpaper Engine: separate focused / maximized / fullscreen rules; "on notebooks Wallpaper Engine can automatically
  pause when switching to battery power"; "Stop (free memory)" versus "Pause (keep loaded)"; per-app rules. —
  [wallpaperengine.io](https://wallpaperengine.io/); [WE help](https://help.wallpaperengine.io/en/performance/game.html)
  Default values for maximized and battery: not found.
- [O] Users' expectations, as seen in configuration posts: some *disable* pause-on-maximized because the wallpaper visibly
  freezes behind non-full-screen windows. So "covered" must mean actually invisible, not "a window is maximized". —
  [Steam discussion](https://steamcommunity.com/app/431960/discussions/2/3374780959386084217/)
- [D, known APIs, not re-fetched this session]
  - `ProcessInfo.isLowPowerModeEnabled` plus `NSProcessInfoPowerStateDidChange` (macOS 12+);
  - `ProcessInfo.thermalState` plus `thermalStateDidChangeNotification`;
  - `NSWorkspace.screensDidSleepNotification` and `screensDidWakeNotification`;
  - `NSWorkspace.sessionDidResignActiveNotification` (fast user switching);
  - IOKit `IOPSCopyPowerSourcesInfo` and `IOPSNotificationCreateRunLoopSource` for AC or battery.
  — [ProcessInfo](https://developer.apple.com/documentation/foundation/processinfo);
  [NSWorkspace](https://developer.apple.com/documentation/appkit/nsworkspace)
- [O] Tahoe's Low Power Mode reportedly caps full-screen vsync apps at 30 fps (earlier notes). The system treats 30 fps as a
  power tier. — [Apple Forums 795447](https://developer.apple.com/forums/thread/795447)
- [D/O] Idle detection: `CGEventSourceSecondsSinceLastEventType(.combinedSessionState, kCGAnyInputEventType)` returns the
  seconds since the last input event. Chromium's macOS idle detection uses exactly this call, with no permission check around
  it. — [Apple Quartz Event Services](https://developer.apple.com/documentation/coregraphics/quartz-event-services);
  [Chromium idle_mac.mm](https://chromium.googlesource.com/chromium/src/+/205191a32c9db91062c5342e901b2da2d67a49e5/ui/base/idle/idle_mac.mm)
  (Chromium's use suggests no Input Monitoring prompt; not confirmed by Apple.)

### Inferences
- [I] Ranking by energy saved:
  1. Display sleep, lock, sleep and lid-closed-without-external (the wallpaper is unseen for hours; most apps already handle
     these).
  2. Full-screen app or another Space (very common on laptops).
  3. ≥95% covered (common: maximised editors and browsers).
  4. Battery and Low Power Mode at reduced fps.
  5. Thermal serious or critical.
  6. User idle.
- [I] Idle: when the user is idle but the display is still on (reading, watching a video in another app), dropping to a
  low rate after N minutes is invisible to most people. Before display sleep, macOS dims the display (Energy settings), and
  the screen saver or lock usually follows. Ending the slow-down on any input is instant. Low risk, modest gain. Use a
  1–5 min threshold, not seconds.
- [I] Lid closed with an external display: the built-in screen disappears from `NSScreen.screens`. Use
  `didChangeScreenParametersNotification` to tear down that display's renderer. Lid closed with no external display means
  sleep, which is already handled.
- [I] Screen saver: macOS 14+ Aerial screen savers cover the desktop with a full-screen window. Occlusion or window-list
  checks *should* catch it, but the saver may not be a `.regular` app (it is hosted by an agent). Also listen for the
  `com.apple.screensaver.didstart` / `didstop` distributed notifications (widely used, undocumented).
- [I] Users expect three things: no visible freeze while the wallpaper is in view, zero cost under full screen, and an
  explicit battery switch. Defaults across apps are pause on full screen, and pause on battery or reduce on Low Power Mode.

### Gaps
- No authoritative Apple statement that `CGEventSourceSecondsSinceLastEventType` is ungated on macOS 15–27.
- No wallpaper app found that implements idle-user throttling. No data on its savings.
- Screen-saver distributed notification names are undocumented. I did not verify them this session.

## 5. Apple's own Aerial and dynamic wallpapers: do they pause when covered?

### Takeaway
Apple documents nothing. User reports show WallpaperVideoExtension and WallpaperAgent using heavy CPU and RAM on Sonoma
through Tahoe, including while the desktop is likely not visible. There is no evidence that they pause reliably when
covered.

### Cited Findings
- [O, Sonoma 14] WallpaperVideoExtension uses lots of RAM and CPU (about 1 GB), and VTDecoderXPCService "eats so much CPU and
  RAM". An anecdotal workaround: enabling "Show on all spaces" in Wallpaper settings fixed the high CPU. —
  [Apple Community 255180158](https://discussions.apple.com/thread/255180158?page=2)
- [O, Tahoe 26] Black flash when swiping between full-screen apps with dynamic wallpapers plus Reduce Motion. A user
  speculates that WallpaperAgent invalidates its layer. That suggests the agent tears down or rebuilds its layer around
  full-screen Spaces. — [Apple Community 256136171](https://discussions.apple.com/thread/256136171)
- [O, Tahoe 26.2] Aerials stuck on one clip. Users link cycling to the screen saver running. —
  [Apple Community 256239068](https://discussions.apple.com/thread/256239068)
- [O] Ventura: the "Wallpaper" process at 2.9 GB. — [MacRumors](https://forums.macrumors.com/threads/mysterious-task-ventura-wallpaper-consumes-2-9gb-what-is-it.2394076/)
  Tahoe: a static wallpaper using 13 GB of RAM. — [Apple Community 256253111](https://discussions.apple.com/thread/256253111)
- [O] On macOS 26 Desktop Motion can be set to Still (earlier notes). — [Apple Community 255180158](https://discussions.apple.com/thread/255180158)

### Inferences
- [I] The "Show on all spaces" anecdote hints that per-Space wallpaper instances each decoded video. That is Space-related
  waste, not an occlusion-pause design.
- [I] Apple's wallpaper is not a model to copy for pausing. Phosphene, which uses the same WallpaperAgent pipeline, still
  built its own CGWindowList occlusion monitor in the host app.

### Gaps
- No Apple documentation or measurement of whether Aerial wallpapers pause under full-screen apps, covering windows or
  other Spaces.
