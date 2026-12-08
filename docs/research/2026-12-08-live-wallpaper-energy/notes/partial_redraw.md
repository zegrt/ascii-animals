# Partial redraw and presenting less: cutting WindowServer cost of a full-screen animated Metal surface on macOS

Scope: macOS on Apple Silicon. This extends `docs/plans/2026-11-27-perf-research-macos.md` (the "macOS notes") and
`docs/plans/2026-11-27-perf-research-code.md` (the "code notes"). Facts already sourced there are repeated briefly so this
file reads on its own. Owner's measurement (from the brief, not re-run): on macOS 26 with one 3024x1964 120 Hz display,
WindowServer adds +5.2 CPU points for a full-screen layer and +1.3 points for a quarter of the area. That is about 4x for
4x area, so WS cost follows the presented area.

## 1. Does CAMetalLayer support partial updates or damage regions? What does WindowServer recompose when one full-screen layer changes?

### Takeaway
No. No public API marks part of a CAMetalLayer, MTLDrawable or CALayer as damaged. When a layer's contents change,
WindowServer recomposites the whole area of that layer. `presentsWithTransaction` and CAMetalDisplayLink are about timing,
not damage. The only working "partial present" on macOS is to split the surface into several layers and change only some.

### Cited Findings
- Markus Stange (Mozilla): "On macOS, whenever a CALayer is touched, the window server will recomposite the entire layer to
  the screen." and "There is no API to mark parts of a layer as damaged." The bug was filed about 2018 and fixed in Firefox 70
  (2019). — [Mozilla bug 1491456](https://bugzilla.mozilla.org/show_bug.cgi?id=1491456)
- GTK macOS backend (Christian Hergert, Feb 2022): "OpenGL (and Metal afaik) layers don't have ways to damage specific
  regions of the GPU rendering", so on a buffer flip "the compositor will re-composite the whole window", even when only a
  scissored region was drawn. — [Modernizing GTK's macOS backend (again)](https://blogs.gnome.org/chergert/?p=9632)
- Alacritty enables damage tracking only on Wayland. A code comment says it is disabled on macOS and Windows because there is
  no evidence it works there, and the commit says those platforms lack an EGL-style damage concept. Seen in a downstream
  mirror; not checked against current upstream. — [Alacritty commit "Enable damage tracking only on Wayland"](https://git.causa-arcana.com/PolytreeDE/alacritty/commit/9f8c5c4f5659308ee1bb3a22e7d0ca2d04db8874)
- Firefox's "partial present" on macOS (Firefox 72, bug 1592150) works inside each native layer's swap chain. It copies
  "existing drawing from previous buffers so that only the update region needs to be drawn". This saves Firefox's own GPU
  render work. WS still recomposites each touched layer whole, so the saving to WS comes only from the tiling. —
  [Mozilla bug 1592150](https://bugzilla.mozilla.org/show_bug.cgi?id=1592150)
- `presentsWithTransaction` "coordinates the presentation of the layer's contents with the current CoreAnimation
  transaction". Zed turned it on, then off, because of slowdowns. It keeps it only at startup and during resize. — [Zed: "120 FPS"
  (Feb 2024)](https://zed.dev/blog/120fps)
- CAMetalDisplayLink (macOS 14+) is "a specialized way to interact with variable-rate displays when you need more control
  over the timing window". It delivers callbacks according to `preferredFrameRateRange` and `preferredFrameLatency`. The
  docs say nothing about damage or partial presents. — [Apple: CAMetalDisplayLink](https://developer.apple.com/documentation/quartzcore/cametaldisplaylink)
- IOSurface-backed layers: when a surface is updated in place, "the window server will only recomposite the part of the screen
  that is occupied by that CALayer if you call setContentsChanged on the layer". `setContentsChanged` is a private selector.
  Firefox does not use it; it swaps in a new IOSurface for each layer update instead. — [Mozilla bug 1491456](https://bugzilla.mozilla.org/show_bug.cgi?id=1491456)
- Apple's energy guide recommends redrawing only changed rects with `needsToDrawRect:` / `getRectsBeingDrawn:count:`.
  That applies to CPU-drawn NSView `drawRect:`, not to Metal layers. — [Apple Energy Efficiency Guide for Mac Apps: Avoid Extraneous Content Updates](https://developer.apple.com/library/archive/documentation/Performance/Conceptual/power_efficiency_guidelines_osx/UsingEfficientGraphics.html)

### Inferences
- The owner's measurement (+5.2 full screen vs +1.3 at a quarter) fits Stange's "entire layer" model. On macOS 26, WS cost per
  composite scales with the area of the layers that changed.
- For one full-screen CAMetalLayer, the only per-frame levers are: present nothing (skip the frame), present less often, or
  present a smaller layer. Drawing fewer pixels into the drawable (scissor or tile passes) cuts our GPU time but not WS time.
- Skipping `present` entirely on a frame with no changed cells is the one zero-risk partial update on the current
  single-layer design. In Meadow it rarely fires, because grass sways every frame.

### Gaps
- No Apple primary source states WS's recomposition rule; the evidence is Mozilla, GTK and Alacritty engineers plus the owner's
  measurement. No source shows that macOS 26 (Tahoe, Liquid Glass) changed the rule.
- How WS handles a CAMetalLayer present compared with an IOSurface `contents` swap internally: no published detail found.

## 2. Tiling: does splitting into many CALayers/CAMetalLayers and updating only changed tiles make Core Animation composite less? What do Firefox, Chromium and terminals do?

### Takeaway
Yes, if the changes cluster. Firefox, GTK and Chromium all tile the window into IOSurface-backed CALayers, and only changed tiles
get recomposited. Firefox measured large power cuts for small animations. Layer count has its own WS CPU cost, though, and
scattered changes (Meadow grass touching 9–39% of cells per frame) would dirty nearly every tile. Terminals mostly get their
savings by not presenting at all when idle, not by tiling.

### Cited Findings
**Firefox (browser engine)**
- Firefox 70 moved macOS from one full-window GL surface to tiled IOSurface CALayers. Quartz Debug "Flash screen updates"
  showed WS repainting only the changed tiles. Power on a 2013 MacBook Pro (Intel graphics, idle subtracted): spinning square
  12.8 W → 2.9 W; Google Docs caret 7.4 W → 1.6 W; complex loading animation 19.4 W → 1.8 W; scrolling 16.4 W → 9.4 W. —
  [Mozilla Gfx blog, Oct 2019](https://mozillagfx.wordpress.com/2019/10/22/dramatically-reduced-power-usage-in-firefox-70-on-macos-with-core-animation/)
  (sourced in the macOS notes, not re-fetched)
- Layer count costs WS CPU. Scrolling simple sites, 1024x256 tiles drove WindowServer to about 50% CPU and 1024x1024 tiles to
  about 37%; Chrome on the same page and windows was about 30%. Stange also noted that a busy WindowServer delays wheel events.
  This was 2018–2019 hardware and macOS. — [Mozilla bug 1491456](https://bugzilla.mozilla.org/show_bug.cgi?id=1491456)
- Stange's original idea was 256x256 tiles with `setContentsChanged` only on changed tiles, "mainly to save power on animations
  such as throbbers". He called a per-animation layer (one layer holding all frames, offset and clipped) "preferable but more
  work". — [Mozilla bug 1491456](https://bugzilla.mozilla.org/show_bug.cgi?id=1491456)
- Counter-evidence on Windows: letting the OS compositor combine WebRender's tiles raised GPU power on a Surface Go (Intel Iris
  550) from about 15.5 W to about 20 W on one page. Windows/DirectComposition, not macOS. — [Mozilla bug 1602803](https://bugzilla.mozilla.org/show_bug.cgi?id=1602803)
- Picture caching (the tile cache that feeds those layers) made a WebGL page about 10–20% slower, because tiles that change
  every frame were re-cached constantly. — [Mozilla bug 1518407](https://bugzilla.mozilla.org/show_bug.cgi?id=1518407)

**GTK 4 (toolkit)**
- The window's base layer hosts many tile layers, and each tile's `layer.contents` is an IOSurface. Transparent regions get
  their own tiles. The rest are opaque tiles "which are opaque and therefore do not require blending by the compositor" and
  "can be updated independently without damaging the rest of the window contents". Verified with Quartz Debug "Show opaque
  regions". "This is what all the major browsers are doing on macOS, and now we are too." No power numbers given. —
  [GTK blog, Feb 2022](https://blogs.gnome.org/chergert/?p=9632)
- GTK renders into one IOSurface and shows it through tiles that use `contentsRect`; it updates only the tiles that intersect
  the damage region. — gdk/macos sources (cited in the macOS notes)

**Chromium (browser engine)**
- On Mac, the GPU process builds a CALayer tree (`ca_renderer_layer_tree.mm`). It has a fullscreen low-power path that uses
  AVSampleBufferDisplayLayer for video. The delegated-rendering design doc's only power note is that just the web contents is
  a GPU surface and the rest of the window is drawn by Cocoa. —
  [Chromium: Mac delegated rendering](https://chromium.org/developers/design-documents/chromium-graphics/mac-delegated-rendering);
  [ca_renderer_layer_tree.mm](https://chromium.googlesource.com/chromium/src/+/refs/tags/108.0.5359.154/ui/accelerated_widget_mac/ca_renderer_layer_tree.mm)
- Chromium's partial swap on Mac: a small extra CALayer over the damage rect, backed by the existing IOSurface, which "can be
  created, removed, or resized with basically no cost". It falls back to a full swap when the damage union is too big. —
  [Chromium code review 1271123002](https://codereview.chromium.org/1271123002/) (sourced in the macOS notes)

**Terminals and editors with GPU cell grids**
- Ghostty replaced CAMetalLayer with a plain CALayer whose `contents` is set to an IOSurface ("IOSurfaceLayer"). This came in
  "The Big Renderer Rework", PR #7620, merged 22 June 2025 on the 1.2.0 milestone. The PR's stated benefit is memory: "the
  rework has slightly reduced the memory footprint- likely due to removing the overhead of CAMetalLayer" (247.9 → 224.2 MB with
  two tabs of three splits each). It says nothing about power or damage. The layer sets `contents` on the main thread "to avoid
  visual artifacts" and uses no private API. The renderer draws whole frames, one surface per terminal; I found no evidence of
  tiles. — [Ghostty PR #7620](https://github.com/ghostty-org/ghostty/pull/7620);
  [IOSurfaceLayer.zig](https://raw.githubusercontent.com/ghostty-org/ghostty/main/src/renderer/metal/IOSurfaceLayer.zig)
- iTerm2: the GPU (Metal) renderer "may use more energy". An advanced setting disables it when unplugged. In late 2025 the
  maintainer said the GPU renderer "should be quite a bit more efficient now" in nightlies; no numbers. —
  [iTerm2 docs: General preferences](https://iterm2.com/documentation-preferences-general.html);
  [iTerm2 3.2 docs](https://iterm2.com/3.2/documentation-preferences.html);
  [iterm2-discuss thread](https://groups.google.com/g/iterm2-discuss/c/J1y6STeoEEE)
- Zed (GPUI) draws only when the window is dirty. After input it keeps re-presenting the same scene for 1 s so the ProMotion
  panel stays at 120 Hz; "This allows the display to downclock after a period of inactivity to save power." So not presenting
  lets the panel drop its refresh rate. — [Zed: "120 FPS" (Feb 2024)](https://zed.dev/blog/120fps)
- Alacritty has damage tracking (buffer age, swap-with-damage) only on Wayland, not macOS (see section 1). —
  [Alacritty commit](https://git.causa-arcana.com/PolytreeDE/alacritty/commit/9f8c5c4f5659308ee1bb3a22e7d0ca2d04db8874);
  [Alacritty PR #5863](https://www.github.com/alacritty/alacritty/pull/5863)
- kitty and WezTerm: no source found in this pass on their macOS damage or present policy.

### Inferences
- Tiling cuts WS area, but only for tiles that stay clean. Rough maths for Meadow: if 9% of cells change per frame,
  independently and uniformly, a 16x16-cell tile (256 cells) is clean with probability 0.91^256 ≈ 3x10^-11. An 8x8 tile (64
  cells) is clean with probability 0.91^64 ≈ 0.2%. Uniformly swaying grass would dirty every tile, so tiles would save nothing
  and add per-layer WS overhead. This is a model, not a measurement. Real grass clusters in patches (density
  0.09–0.39 by patch), so sky and empty bands would stay clean. **The decisive number is the measured dirty-tile fraction
  (code notes, E.4).**
- So the design levers in Meadow are about clustering change in space and time, not drawing:
  1. Put static regions (sky, empty ground rows) in tiles or bands that never present. Area-proportional WS cost means that
     sky that never changes costs nothing, while today it costs its full share every frame.
  2. Update grass sway at a lower rate than butterflies, for example grass bands at 10 fps phase-offset and the rest at 30.
     Or quantise sway so a tuft changes glyph less often.
  3. Butterflies and motes as small layers (sprite layers, damage = old ∪ new rect), the pattern Stange called "preferable".
- Ghostty's switch shows that an IOSurface-contents CALayer is a working, public-API replacement for CAMetalLayer in a
  shipping Metal app. Its tiles would be ordinary CALayers with IOSurfaces from one Metal-rendered pool (set by
  `contentsRect`, like GTK), with no per-tile drawable pool. That avoids the CAMetalLayer pattern's 2–3 full drawables per tile.
- Tile size trade-off: Firefox found bigger tiles cheaper for WS while scrolling (where all tiles change). For mostly static
  content, smaller tiles track change better. With an area-driven cost, start with a few large bands (rows) and measure
  1/4/16/64 tiles, as the code notes say.

### Gaps
- No measurement of per-layer WS overhead on Apple Silicon or macOS 14–26. The only number (Firefox tiles) is from 2018–2019
  Intel Macs while scrolling.
- No source measures whether IOSurface `contents` swaps cost WS less than CAMetalLayer presents of the same area.
- I found no Apple statement on whether a `contentsRect` sub-tile into a shared IOSurface triggers a recomposite of only that
  tile when the surface changes (GTK relies on `setContentsChanged`, which is private).

## 3. Direct-to-display, independent flip and overlay planes: can a full-screen layer skip composition, and does it apply to a desktop-level window?

### Takeaway
Only for a full-screen app showing one opaque CAMetalLayer of RGB content on Apple Silicon. A desktop-level window under
icons, the menu bar, the Dock and app windows is always composited. There is no "independent flip" path for it.

### Cited Findings
- "When a Metal drawable is direct-to-display, the hardware composites it directly to the display at a very low performance
  cost." Conditions: "full-screen mode, displaying an opaque CAMetalLayer layer and RGB content, and run on a Mac with Apple
  silicon"; other edge cases may apply. — [Apple: Managing your game window for Metal in macOS](https://developer.apple.com/documentation/metal/managing-your-game-window-for-metal-in-macos)
  (quoted in the macOS notes; the page body did not load in this pass)
- The Metal HUD shows "direct" or "composited". When composited, "there may be some additional buffering and display latency
  due to system UI elements or your own additional layers overlapping the screen". — [Apple tech talk 110339](https://developer.apple.com/videos/play/tech-talks/110339)
- Chromium's fullscreen low-power video path uses one AVSampleBufferDisplayLayer in a fullscreen window, so it applies only to
  "video over black". — [ca_renderer_layer_tree.mm](https://chromium.googlesource.com/chromium/src/+/refs/tags/108.0.5359.154/ui/accelerated_widget_mac/ca_renderer_layer_tree.mm);
  [Chromium code review 1920723002](https://codereview.chromium.org/1920723002)
- Reverse-engineered Apple display (DCP) drivers expose only 2–3 hardware planes. —
  [OpenBSD dcp-internal.h](https://src.rcs.uwaterloo.ca/xref/openbsd-src/sys/dev/pci/drm/apple/dcp-internal.h) (from the macOS notes)

### Inferences
- The wallpaper fails every condition: it is not full screen, and Finder's icon layer, widgets, the menu bar and the Dock sit
  above it. Direct-to-display is not a lever.
- The opposite case matters: while a user's full-screen app owns the display, that app can go direct only if nothing
  composited overlaps. Our window is on another Space then, and should be paused anyway (occlusion, code notes B).

### Gaps
- No Apple source says whether a composited path gets cheaper when the composited layers above are fully transparent or
  absent (for example, desktop icons hidden).

## 4. Frame pacing: preferredFrameRateRange on ProMotion, matching rates, and whether lower fps cuts WS linearly

### Takeaway
Ask for a rate that divides the panel's refresh (30 or 24 on 120 Hz; 25 or 20 on 100 Hz). Earlier owner data showed WS
cost close to linear in fps. Not presenting also lets a ProMotion panel lower its own refresh, which saves panel power. Fewer
presents is the most dependable cut.

### Cited Findings
- `CADisplayLink.preferredFrameRateRange` (macOS 14+): the system "typically provides a consistent frame rate by choosing one
  that's a factor of the display's maximum refresh rate". — [Apple: preferredFrameRateRange](https://developer.apple.com/documentation/quartzcore/cadisplaylink/preferredframeraterange)
  (from the macOS notes)
- WWDC21 "Optimize for variable refresh rate displays": on fixed panels, older guidance was to drop to a factor of the refresh
  rate ("Typically ... 30 from 60"). A display link asked for 40 on a 60 Hz display "will automatically adjust itself to 30Hz".
  Capping with `presentDrawable:afterMinimumDuration:` means "your app will use less CPU and GPU time". On a fixed 60 Hz
  display with 30 Hz content, "every other frame is a repeat of the previous, and this consumes some power". ProMotion "adapts
  to onscreen content and so reduces its power consumption". Adaptive-Sync on Mac needs a full-screen app. No wattage numbers
  given. — [WWDC21 session 10147](https://developer.apple.com/videos/play/wwdc2021/10147/)
- CAMetalDisplayLink takes `preferredFrameRateRange` and `preferredFrameLatency`, can be paused with `isPaused`, and is
  available from macOS 14.0. Apple's tip: for "less visually intensive apps", use CADisplayLink. —
  [Apple: CAMetalDisplayLink](https://developer.apple.com/documentation/quartzcore/cametaldisplaylink)
- Zed: "As soon as we neglect to draw a frame, its refresh rate drops" (ProMotion); a lower refresh rate saves power. —
  [Zed: "120 FPS"](https://zed.dev/blog/120fps)
- Prior internal measurement: WS adds about 10 points at 15 fps and about 20 at 30 fps, close to linear. — macOS notes §0
  (owner data)

### Inferences
- On the owner's 120 Hz panel, 30 and 15 fps are exact divisors already. The pacing fix (25 instead of 33.3 on 100 Hz) matters
  only for 100 Hz externals (code notes C).
- A ProMotion panel refreshes the screen whenever WS composites. If the wallpaper presents at 30 fps, the panel cannot drop
  below 30 Hz on that display. Skipping presents on frames with no change (and slower grass) lowers both WS work and panel
  refresh. This is inferred from Zed and WWDC21, not measured for a wallpaper.
- CAMetalDisplayLink does not reduce composites by itself. It moves the drawable wait off the main thread. Apple even
  steers light apps to CADisplayLink.

### Gaps
- No source measures WS CPU against fps on Apple Silicon beyond the owner's own data. No source shows whether WS has a fixed
  per-composite cost separate from area (the owner's +1.3 at quarter area hints at a small one at most).

## 5. Pixel format, colour space, opacity, framebufferOnly, scale and EDR: which reduce compositing cost?

### Takeaway
Opaque layers with no translucency over changing content matter most. 8-bit BGRA, `framebufferOnly`, and EDR off are already
the cheap settings. Rendering at 1x and scaling up cuts our own bandwidth but probably not WS area cost, because WS
writes the same screen pixels, and it softens glyphs.

### Cited Findings
- Apple energy guide: "Reduce the use of opacity ... avoid using it over content that changes frequently. Otherwise, energy
  cost is magnified, as both the background view and the translucent view must be updated whenever content changes." —
  [Apple Energy Efficiency Guide: Avoid Extraneous Content Updates](https://developer.apple.com/library/archive/documentation/Performance/Conceptual/power_efficiency_guidelines_osx/UsingEfficientGraphics.html)
- GTK splits opaque from transparent tiles so opaque tiles "do not require blending by the compositor". —
  [GTK blog](https://blogs.gnome.org/chergert/?p=9632). Mozilla made opaque window regions use opaque layers for the same
  reason. — [Mozilla bug 1491448](https://bugzilla.mozilla.org/show_bug.cgi?id=1491448)
- Same guide: "Every time your app updates (or 'draws') content to screen, it requires the CPU, GPU, and screen to be active."
  "Eliminate drawing when your app or its content is not visible". — [Apple Energy Efficiency Guide](https://developer.apple.com/library/archive/documentation/Performance/Conceptual/power_efficiency_guidelines_osx/UsingEfficientGraphics.html)
- Direct-to-display needs an opaque layer and RGB content (section 3). `framebufferOnly` lets Core Animation optimise the
  texture for display. EDR implies float formats and tone mapping. — sourced in the macOS notes §5

### Inferences
- The translucent material above the wallpaper (the menu bar, the Dock, widgets, Liquid Glass on macOS 26) is the case Apple's
  "opacity over changing content" warning describes. Every changed wallpaper pixel under a blur forces the blur to be
  recomputed. Keeping the menu-bar strip and Dock band static (never dirty) would avoid that, if the layer is split there.
  Untested; the A/B test is in the macOS notes §7.
- Our layer is already opaque, BGRA8, sRGB, `framebufferOnly`, with no EDR (code notes A). No setting left in this group is
  documented to cut WS cost further.
- 1x rendering: WS samples a quarter of the source texels but still writes every destination pixel and blends layers above.
  Since the owner's data shows cost following screen area, the gain is probably small. It also breaks glyph crispness.

### Gaps
- No Apple or third-party measurement of WS cost for sRGB vs nil colour space, or for 1x vs 2x source.

## 6. Apple guidance on power and Metal

### Takeaway
Apple's guidance is generic: draw only what changed, don't draw when hidden, avoid translucency over changing content,
pace to a factor of the refresh rate or a cap, and measure with Quartz Debug and the Metal HUD. Apple documents no
compositor damage API.

### Cited Findings
- Energy Efficiency Guide for Mac Apps: draw only changed portions; do not draw when obscured, clipped or offscreen; no
  "excessive use of animations"; use Quartz Debug "Flash screen updates" (yellow rectangles over regions about to update) to
  find unexpected updates. — [Avoid Extraneous Content Updates](https://developer.apple.com/library/archive/documentation/Performance/Conceptual/power_efficiency_guidelines_osx/UsingEfficientGraphics.html)
- WWDC21 10147: pacing with `afterMinimumDuration` or `atTime`; uses less CPU and GPU. — [WWDC21 10147](https://developer.apple.com/videos/play/wwdc2021/10147/)
- Metal HUD shows the direct or composited path; enable it with `MTL_HUD_ENABLED` or `CAMetalLayer.developerHUDProperties`. —
  [Apple tech talk 110339](https://developer.apple.com/videos/play/tech-talks/110339)

### Inferences
- Quartz Debug "Flash screen updates" is the direct way to check that a tiled design really makes WS repaint only dirty tiles.
  Mozilla used it for Firefox 70.

### Gaps
- I did not fetch "Optimize Metal apps and games with GPU counters", "Improve battery life for your app" or "Delivering
  optimized Metal apps and games" transcripts in this pass. From what I know of them they focus on the app's own GPU work and
  not compositor damage, but that is unverified here.
