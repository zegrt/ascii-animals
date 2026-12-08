# Live wallpaper energy on macOS: what forums say

Research date: 2026-12-08. Extends `docs/plans/2026-11-27-perf-research-macos.md`; sources already cited there (Mozilla
bugs, Codex/OpenAI GPU report, Cindori, Wallper battery test, Phosphene, Apple thread 255180158, osxdaily Tahoe article,
wallpaper-engine/wallnetic occlusion issues) are not repeated except where a new fact is added.

Labels: **[M]** = a measurement someone posted (numbers, named tool); **[A]** = anecdote/opinion; **[V]** = vendor or app
author claim about their own product. Activity Monitor CPU% is per core (100% = one core), as forum users keep pointing out
([r/MacOS](https://old.reddit.com/r/MacOS/comments/1x5xkk2/updated_to_macos_27_now_windowserver_using_high/)).

Access notes: Reddit was read through a logged-in browser (old.reddit.com); Apple Community threads redirect automated
fetches to support.apple.com, so Apple Community findings below come from search-engine summaries of those threads and are
marked "(search summary, not read in full)". Hacker News (Algolia API) has almost nothing on macOS live wallpaper energy.
Note that by late 2026 forum threads already discuss **macOS 27** (released ~Sept 2026).

## 1. Reports of high WindowServer / Finder CPU from the desktop layer, and the fixes people found

### Takeaway
Forum reports blame WindowServer load on things that keep redrawing or that blur what is behind them: desktop widgets
(Sonoma+), a live clock/timer, Liquid Glass/transparency (Tahoe), many Spaces with rotating wallpapers, and specific
animating app windows. The single best-measured fix in the corpus is **Reduce Motion** (WindowServer ~46% → <1% on an
Intel MBP on Tahoe 26.2), not Reduce Transparency (~46% → ~42%). Removing desktop widgets is the most-cited Sonoma fix
(~14–20% → 2–4%). I found no forum report that ties Finder CPU specifically to "desktop visible" on modern macOS.

### Cited Findings

**Desktop widgets / Notification Center (Sonoma 14 → Tahoe 26)**
- [M, single user] macOS 14.0 (Oct 2023), M1-class Mac: notification centre and desktop widgets (e.g. clock) caused
  "consistent high cpu usage", shown as 14–20% in Activity Monitor; removing all widgets "immediately" dropped it to 2–4%
  (search summary, not read in full) — [Apple Community thread 255187508](https://discussions.apple.com/thread/255187508)
- [A] A Tahoe-era Apple Community thread is titled "Notification Center with Desktop Widgets consumes high CPU"; only the
  title/opening was visible to me (search summary) — [Apple Community 256197376](https://discussions-cn-prz.apple.com/thread/256197376)
- [A] Tips guide: WindowServer "needs to work to load these items to your desktop regularly", so a crowded desktop uses more
  CPU; advice is to clear the desktop — [SoftwareHow](https://softwarehow.com/?p=38144)
- [A] Users on Tahoe recommend System Settings › Desktop & Dock › "Dim widgets on desktop" = Never for legibility (no CPU
  claim) — [r/MacOS, "How many of you enable Reduce transparency on Tahoe?"](https://old.reddit.com/r/MacOS/comments/1nicfa6/how_many_of_you_enable_reduce_transparency_on/)

**A ticking clock is enough to load WindowServer (macOS 27)**
- [M] macOS 27.0.1, M2 MacBook Pro + one external 4K: WindowServer 120–140% CPU constantly; quitting Apple's Clock app with
  a running timer dropped it to 20–30%; reopening with a timer/stopwatch "shoots back up". Reduce Motion, Reduce
  Transparency and Default display resolution did **not** help this user —
  [r/MacOS 1x5xkk2](https://old.reddit.com/r/MacOS/comments/1x5xkk2/updated_to_macos_27_now_windowserver_using_high/)
- [M] Same thread, second user, macOS 27.0.1, M1 MacBook Pro: Clock app stopwatch running → WindowServer ~25%; quit Clock →
  ~10%; "similar numbers with/without external 4K monitor"; "a bit lower" on an M5 Pro — same thread
- [M] Same thread: moving a Safari window from a 1440p external to the built-in display "drops the WindowServer CPU usage by
  like 3x" (M5 Pro, macOS 27) — same thread
- [M] macOS 27 (not beta): WindowServer 30–50% with Safari windows open, <1% when minimised; traced to one specific tab;
  minimising that tab fixed it — [r/MacOS 1wqikfb](https://old.reddit.com/r/MacOS/comments/1wqikfb/windowserver_high_cpu_50_on_macos27/)
- [A] Commenters' advice: unplug the external display and watch WindowServer; use the display's Default (non-scaled)
  resolution; lower refresh to 60 Hz; check for DisplayLink — [r/MacOS 1x5xkk2](https://old.reddit.com/r/MacOS/comments/1x5xkk2/updated_to_macos_27_now_windowserver_using_high/)

**Liquid Glass / Reduce Transparency / Reduce Motion (Tahoe 26)**
- [M, the strongest measurement found] macOS 26.2 clean install, 2019 Intel MacBook Pro 16" (i9-9980HK, Radeon 5600M), idle
  desktop with the Stats menu-bar app updating:
  - WindowServer CPU: default ~46%; Reduce Transparency ~42%; **Reduce Motion <1%** (screenshot: 2.9% of a core); both <1%.
  - Integrated GPU idle power: default 10 W; Reduce Transparency 9 W; Reduce Motion 1 W; both 0.5 W.
  - Radeon GPU idle power: 16 W → 15 W (RT) → 5 W (RM) → 4.5 W (both).
  - CPU package idle: 13 W default → 5.5 W with Reduce Motion (dGPU mode); RT alone 13 → 11 W.
  - Author's conclusion: "Reduce transparency has a very slight benefit"; Reduce Motion is "dramatically more important".
  — [r/MacOS 1vfp0nn (Aug 2026)](https://old.reddit.com/r/MacOS/comments/1vfp0nn/the_reduce_motion_setting_is_dramatically_more/)
- [A] MacRumors user: Reduce Transparency cut extra WindowServer work from the translucent UI; another poster said idle
  CPU/GPU/memory use continued even with transparency off (Tahoe) —
  [MacRumors, Tahoe WindowServer memory pressure, p.2](https://forums.macrumors.com/threads/macos-tahoe-windowserver-memory-pressure-over-long-uptimes-anyone-else-seeing-this.2476977/page-2)
- [A] In Tahoe 26.1 Reduce Transparency only affected the menu bar and Control Center (called "almost certainly a bug") —
  [OSXDaily, Nov 2025](https://osxdaily.com/2025/11/04/reduce-transparency-does-not-work-in-macos-tahoe-26-1/)
- [A, unsourced] Tips sites claim Reduce Transparency cuts WindowServer CPU 40–70% (no method given) —
  [macos-tahoe.com guide](https://macos-tahoe.com/blog/windowserver-high-cpu-macos-tahoe-26-5-liquid-glass-multi-display-fix-2026/)
- [A] M1 Pro user: Reduce Transparency gave smoothness "I was missing" (no numbers) —
  [r/MacOS 1nicfa6](https://old.reddit.com/r/MacOS/comments/1nicfa6/how_many_of_you_enable_reduce_transparency_on/)
- [M, Sonoma] M2 Pro 16" MBP, Sonoma: WindowServer bursts of 20–25% CPU and 30–40% GPU; poster concluded it depended on the
  app, with "overlays and transparency effects" raising it; clean reinstall changed nothing —
  [MacRumors 2406102](https://forums.macrumors.com/threads/window-server-process-using-more-cpu-gpu-since-sonoma.2406102/)

**Spaces, rotating wallpapers, Stage Manager (macOS 15)**
- [M] M1 MacBook Air: 5 Spaces each with 32 wallpapers rotating every 5 s → WindowServer ~35%; one fixed wallpaper → 10%;
  one Space + Safari → 7% — [r/MacOS 1hueb4m](https://old.reddit.com/r/MacOS/comments/1hueb4m/windowserver_high_cpu_and_memory_usage_imac_m1_152/)
- [M] Same thread, M1 Max, macOS 15.6.1: WindowServer idles ~5% after reboot; Slack raised it to ~25%; disabling Slack's
  animations "dramatically reduced" it — same thread
- [M] Same thread: enabling Stage Manager took WindowServer from 200–350% to 30–50% of one core (one user, no hardware given);
  another fixed it by deleting unneeded Spaces — same thread
- [A] Commenter: WindowServer "kicks in only when the screen needs to be updated", so a constantly changing window or a
  dynamic wallpaper keeps it busy — same thread

**Apple's own wallpapers**
- [A] Sonoma Aerial/dynamic wallpapers only animate for a few seconds at login/wake and otherwise behave as a still image plus
  screen saver; users report no noticeable battery change —
  [r/macbookair 1jprry8](https://old.reddit.com/r/macbookair/comments/1jprry8/do_dynamic_wallpapers_really_drain_the_battery/);
  [r/MacOS 16tqau1 (Sep 2023)](https://old.reddit.com/r/MacOS/comments/16tqau1/does_macos_sonomas_aerial_wallpaper_really_drain/)
- [M, new vs prior notes] On macOS 26.6.2 (build 25G83) there is **no WallpaperVideoExtension**; `ls
  /System/Library/ExtensionKit/Extensions | grep -i wallpaper` lists 13 bundles incl. WallpaperAerialsExtension,
  WallpaperDynamicExtension, WallpaperSonomaExtension. So the Sonoma-era "WallpaperVideoExtension high CPU" threads do not
  map 1:1 onto Tahoe process names — [r/SideProject 1xpg2j9 (Nov 2026, by a wallpaper-app maker)](https://old.reddit.com/r/SideProject/comments/1xpg2j9/macos_tahoe_2662_has_no_wallpapervideoextension/)
- [A] Sonoma users report "Show on all Spaces" toggling stopped WallpaperVideoExtension CPU — but reports disagree on which
  direction (on vs off) helped (search summary) —
  [Apple Community 256063820](https://discussions-cn-prz.apple.com/thread/256063820)
- [A] "WallpaperVideoExtension reading TB of data, I don't even use it" (Sonoma, title only) —
  [r/MacOS 1bnb1y8](https://www.reddit.com/r/MacOS/comments/1bnb1y8/wallpapervideoextension_reading_tb_of_data_i_dont/)

**Finder and hiding the desktop**
- [A] `defaults write com.apple.finder CreateDesktop false; killall Finder` hides desktop contents; with it false, Stage
  Manager's desktop setting has no effect; no CPU claim — [Eclectic Light, Nov 2022](https://eclecticlight.co/2022/11/24/dealing-with-a-dysfunctional-desktop/)
- [A] Older reports tie Finder CPU spikes to many desktop items (~300) or third-party sync helpers; none 2023+ with numbers
  (search summary) — [MacRumors finder-high-cpu-usage](https://forums.macrumors.com/threads/finder-high-cpu-usage.2303767)

### Inferences
- The macOS 27 Clock-app case is a close analogue of our situation: a tiny, constantly ticking element makes WindowServer
  pay 15–100+ points of a core. A small changing region can carry a large fixed per-frame WS cost; area alone does not
  explain it.
- The Intel/Tahoe Reduce Motion result suggests Tahoe runs **continuous system animations** (likely Liquid Glass "living"
  material effects) that keep WS compositing at idle. If that holds on Apple Silicon, the owner's ~34% WindowServer with a
  visible desktop and *no* wallpaper app may be system animation, not desktop drawing. A cheap owner test: toggle Reduce
  Motion with no wallpaper running and the desktop visible. (Not verified on Apple Silicon; the post is a single Intel unit.)
- Widgets, a live clock, Stage Manager strips and a visible Finder desktop all sit above a wallpaper; when wallpaper pixels
  change, translucent ones have to be recomposited. No forum post measured this interaction directly.

### Gaps
- No forum report with numbers for **Finder ~20% CPU when the desktop is visible** on Sonoma–Tahoe; no report measuring
  `CreateDesktop false` on CPU. The owner's Finder figure is unexplained by public sources.
- No Apple Silicon replication of the Reduce Motion result; no Apple Silicon numbers for Reduce Transparency.
- Apple Community thread bodies could not be fetched (redirect to support.apple.com); numbers from them rely on search summaries.

## 2. Measurements people posted: animated vs static wallpapers on Apple Silicon

### Takeaway
There are almost no independent, user-posted measurements of third-party live wallpapers on Apple Silicon. Nearly every
number is a vendor claim about the app process alone (0.2–5% CPU); WindowServer and GPU cost are rarely reported. The
nearest independent data are the WindowServer deltas above (rotating wallpaper on Spaces: 35% vs 10%; ticking clock:
~25% vs ~10%).

### Cited Findings
- [M] M1 MacBook Air: rotating wallpapers on 5 Spaces → WindowServer ~35% vs ~10% with a single still wallpaper —
  [r/MacOS 1hueb4m](https://old.reddit.com/r/MacOS/comments/1hueb4m/windowserver_high_cpu_and_memory_usage_imac_m1_152/)
- [V] Muro 3.0 (Show HN, ~Sep 2026): native Swift, hardware video decode, "around 2% CPU while playing"; pauses for
  full-screen apps, display sleep, Low Power Mode; "Pause After" plays for a minute after a change then holds a frame for
  "zero CPU" — [HN 49435419](https://news.ycombinator.com/item?id=49435419)
- [V] Atheria (solo dev, launch Jul 2026): real-time GPU generative art that stops rendering, "measured 0.0% CPU", when a
  window covers the desktop — [Product Hunt forum](https://www.producthunt.com/p/atheria-living-wallpapers/what-has-kept-you-from-using-live-wallpapers-on-your-mac)
- [V] Wallux advertises "0.2% CPU 0.1 Battery" (no method) — [Product Hunt](https://www.producthunt.com/products/wallux)
- [V] "4K Live Wallpaper" (Mac App Store) says it "consumes an average of just 5% CPU per display" —
  [App Store listing](https://apps.apple.com/us/app/4k-live-wallpaper/id1469182113?mt=12)
- [V] Mac+ (Metal scenes, 30/60/120 fps caps, pauses on sleep/cover) — author posts a self-test protocol rather than numbers:
  compare Energy Impact vs a still picture, read `top -l 2 -s 5` second sample, and put an app full screen to see whether
  the wallpaper's row drops — [r/SideProject 1xpg2j9](https://old.reddit.com/r/SideProject/comments/1xpg2j9/macos_tahoe_2662_has_no_wallpapervideoextension/)
- [A, Android] HN: "I used to keep live wallpapers but they're pretty big battery drains" (2019, Android, not macOS) —
  [HN 20324786](https://news.ycombinator.com/item?id=20324786)
- [A] Older Apple Community (2012) report: battery life fell to about a third with a live wallpaper app; quitting fixed it
  (Intel era, search summary) — [Apple Community 4196811](https://discussions.apple.com/thread/4196811)

### Inferences
- Our app's numbers (~5.7% app CPU + ~5.2 WS points full screen) are in the same order as vendor claims for *video* apps'
  process CPU (1–5%), but competitors almost never publish the WindowServer delta, so a direct comparison is not possible
  from public data. Publishing a WS delta would be unusual and could be a trust differentiator.
- Vendors converge on "% of app process CPU" as the headline because it is small; users who measure find WindowServer as
  the visible cost. Our own reporting should show both.

### Gaps
- No user-posted powermetrics or battery-hours comparison of a live wallpaper vs a still one on Apple Silicon (2023–2026)
  was found on Reddit, HN, MacRumors or Apple Community. The only battery test remains Wallper's own (already in prior notes).
- r/wallpaperengine has nothing Mac-relevant (Wallpaper Engine is Windows-only; threads are about Windows GPU use).

## 3. Developer threads on making a desktop-level animated window cheap

### Takeaway
Little new beyond the prior notes. Developer discussion in 2025–2026 converges on the same levers: hardware video decode
or GPU rendering with no web views, pausing when not visible (full screen, cover, sleep, Low Power Mode), fps caps, render
resolution below native, and keeping animated content in few, flat layers. No Apple engineer answer specific to
desktop-level windows was found.

### Cited Findings
- [A, dev] A Claude Code desktop issue attributes WindowServer ~47% CPU during a streaming animation to WS re-walking a deep
  Core Animation layer tree every refresh; proposed fix is flattening the animated region into fewer layers or isolating it
  in its own layer (search summary; page unreachable) —
  [claudeissues.com 94003](https://claudeissues.com/issue/94003-claude-code-desktop-windowserver-at-47-cpu-while-a-response-streams-deep-coreani)
- [A, dev] Mozilla: marking opaque regions opaque saved ~3 W on a 60 fps compositor animation in a window with a vibrant
  (translucent) tab bar — [Mozilla bug 1491448](https://bugzilla.mozilla.org/show_bug.cgi?id=1491448)
- [A, dev] Wallpaper-video prep advice from an app author: drop audio, HEVC (`hvc1`), scale to display width (a 4K file on a
  2560-wide screen "gets decoded at full size for nothing"), 30 fps for slow scenes, then check Activity Monitor › Energy
  and "lower the fps or the resolution first" —
  [r/livewallpapers 1xu434v](https://www.reddit.com/r/livewallpapers/comments/1xu434v/using_these_live_wallpapers_on_a_mac_how_to_prep/)
- [A, dev] Lively (Windows) wiki: web-wallpaper cost "will depend on its design (how often website refreshing, fps,
  animations..)" — [Lively wiki: Performance](https://github.com/rocksdanister/lively/wiki/Performance)
- [A] Apple says the window level constants exist for frameworks and "Applications do not need to use them directly"; no
  energy guidance — [CGWindowLevelKey docs](https://developer.apple.com/documentation/coregraphics/cgwindowlevelkey)
- [V] Reactive Wallpaper (Metal shaders) and SlateKit (Metal generative) advertise pausing when covered/on battery and
  adapting to power state — [Reactive Wallpaper](https://www.producthunt.com/products/reactive-wallpaper);
  [SlateKit](https://www.producthunt.com/posts/slatekit)

### Inferences
- The Claude Code and macOS 27 Clock reports both point at **per-frame layer-tree traversal**, not pixel area, as a WS CPU
  driver. That fits the prior notes' "per-composite cost" finding and suggests that, for us, layers *above* the wallpaper
  (widgets, Finder icons window, Liquid Glass menu bar/Dock) may dominate the +5.2 WS points.
- Pausing when covered is now table stakes: every 2026 Mac live-wallpaper launch post advertises it.

### Gaps
- No Apple engineer reply on Developer Forums about the cost of desktop-level animated windows was found.
- No Stack Overflow answer with measurements for this case was found.
- Plash GitHub issues showed no CPU/energy issue in search results.

## 4. Consensus on what saves energy, and what users tolerate

### Takeaway
Consensus (mostly from app makers, some users): pause when not visible, cap fps (30 is "plenty" for slow scenes), render at
or below display resolution, avoid web/Electron, and give battery/Low Power Mode modes. Users' stated barrier is "battery
anxiety"; there is no evidence users object to lower fps or pause-when-covered — vendors present both as features.

### Cited Findings
- [V/A] An app maker says the two things that kept him from live wallpapers were "battery anxiety and distraction", and built
  around stop-rendering-when-covered — [Product Hunt (Atheria)](https://www.producthunt.com/p/atheria-living-wallpapers/what-has-kept-you-from-using-live-wallpapers-on-your-mac)
- [V] Muro adds "Pause After" (animate for one minute after a change, then freeze) as a headline feature, i.e. users are
  offered a mostly-still wallpaper by choice — [HN 49435419](https://news.ycombinator.com/item?id=49435419)
- [A] "fps=30 is plenty for slow scenes (rain, snow, clouds). Keep 60 for fast motion." —
  [r/livewallpapers 1xu434v](https://www.reddit.com/r/livewallpapers/comments/1xu434v/using_these_live_wallpapers_on_a_mac_how_to_prep/)
- [A] Users are content with Apple's "animate a few seconds then hold" Aerial behaviour ("Nothing to trip about") —
  [r/macbookair 1jprry8](https://old.reddit.com/r/macbookair/comments/1jprry8/do_dynamic_wallpapers_really_drain_the_battery/)
- [A] A user disables screen savers on battery because animations keep the display and iGPU on —
  [r/MacOS 16tqau1](https://old.reddit.com/r/MacOS/comments/16tqau1/does_macos_sonomas_aerial_wallpaper_really_drain/)
- [A] Setapp guidance: pause on battery, lower fps, disable sound (search summary) —
  [Setapp](https://setapp.com/app-reviews/lively-wallpaper-alternative-for-mac)
- [A] Many Tahoe users already run Reduce Transparency for legibility, not power ("first thing I always enable") —
  [r/MacOS 1nicfa6](https://old.reddit.com/r/MacOS/comments/1nicfa6/how_many_of_you_enable_reduce_transparency_on/)

### Inferences
- Users accept pausing (it is marketed as a feature) and 30 fps for slow scenes; I found no complaint about live wallpapers
  being "too slow" at 30 fps or about pause-when-covered. Respecting the system **Reduce Motion** setting (pause or drop to a
  low rate) would match how users already cut WS load and costs nothing in perceived fidelity for those users.
- Since users read Activity Monitor and see WindowServer, an in-app "what this costs" readout or a documented
  pause-when-covered test (as Mac+ invites) addresses the battery-anxiety barrier directly.

### Gaps
- No survey or thread where users state a numeric tolerance (e.g. "I'd accept 15 fps"). The Product Hunt question that asked
  exactly this got no replies.
- No forum data comparing video playback vs real-time rendering energy on Apple Silicon.
