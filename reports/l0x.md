# Report l0x: another language? A measured answer

Status: done. Brief `briefs/l0x.md` at 35d1ab9. Code measured: `perf-e1` @ 706d418, in throwaway detached worktrees
(removed). Machine: Apple M5 Pro, macOS 26.6.2, Swift 6.4. Labels: **[M]** I measured it here; **[R]** a recorded
measurement from earlier (source named); **[E]** my estimate, with the reasoning.

## Answer in one paragraph

Stay in Swift. Of the app's 11-14 % CPU on the director's desk, our own code (simulation, cells, packing, Metal
encoding) is 1.3-2.1 % of a core [M]. The rest of the app's CPU and WindowServer's +18-22 points go to presenting
full-screen frames [R], and that is the same in every language. I measured what a faster language could save on our
code: rebuilding with all Swift safety checks off saves 0.04-0.36 points [M]; porting the heaviest loop to C runs
exactly as fast as the same loop written tightly in Swift [M]. Any language would save at most about 0.4 points,
which tighter Swift gets in 1-2 weeks with byte-identical frames. A rewrite would cost 2-5 months and would put at
risk the frame-for-frame match we prove changes with.

## 1. Where the time goes (offscreen, measured)

`OceanTool bench --desk` (2560×1440 at 1x plus 1800×1169 at 2x, one shared scene, 30 fps, medians of 3 runs) [M]:

| | Ocean | Web | Meadow |
|---|---:|---:|---:|
| Simulation, 60 steps/s (ms/s) | 14.2 | 9.3 | 1.1 |
| Drawing both screens (ms per frame) | 0.067 | 0.249 | 0.412 |
| Our thread total (ms/s, % of a core) | 16.2 (1.6 %) | 16.8 (1.7 %) | 13.5 (1.35 %) |
| Whole process, with Metal's threads (ms/s) | 20.5 | 19.4 | 16.2 |
| Peak footprint (MB); of it, our heap (MALLOC) | 208; ~7 | 167; ~9 | 176; ~13 |

`sample` (15 s per habitat, main thread) splits it as follows [M]:

| Share of our thread | Ocean | Web | Meadow |
|---|---:|---:|---:|
| Simulation | 82 % | 50 % | 8 % |
| Building cells (painters) | none | 42 % | 84 % |
| Packing | 5.5 % | none | none |
| Texture upload plus Metal encoding (driver) | 12.5 % | 8 % | 8 % |
| *Of all of it:* Swift exclusivity checks | 13.7 % | 2.4 % | 4.5 % |
| *Of all of it:* retain/release and copy-on-write | 4.6 % | 1.3 % | 1.7 % |
| *Of all of it:* system maths (`atan2`, `sin`, `cos`) | 10 % | 15.5 % | 5.4 % |

The heaviest single loop is the Ocean's fish neighbour loop (`World.stepFish`, about half of Ocean's thread).

Memory: of the 167-208 MB footprint, ~150 MB is GPU and driver memory (Meadow: 119 MB "graphics" plus 16 MB
IOAccelerator plus 18 MB owned) and 7-13 MB is our heap (`footprint` during the bench) [M]. Live, the drawable pools add to that: 205-243 MB [R,
t8]. Textures are the same size in any language. Binary: the app, release, arm64, is 5.2 MB, of which 2.6 MB is
debug symbols (`strip` leaves 2.6 MB) [M]. Launch: a minimal program that loads AppKit, Metal and SwiftUI and makes a
Metal device starts in 31.3 ms in Swift and 32.4 ms in Objective-C (median of 30) [M]. Frameworks set it, not the
language.

## 2. How much is the language (measured)

Whole build, all habitats, 30 fps, our thread in ms/s (medians of 3); every still and the Web digest
(`612a0c22c778b40b`) byte-identical across builds [M]:

| Build | Ocean | Web | Meadow |
|---|---:|---:|---:|
| As shipped | 16.18 | 16.82 | 13.52 |
| `-enforce-exclusivity=unchecked` | 13.47 (−17 %) | 16.64 (−1 %) | 12.66 (−6 %) |
| plus `-Ounchecked` (no bounds or overflow checks) | 12.57 (−22 %) | 16.43 (−2 %) | 11.74 (−13 %) |
| Saved, in points of one core | **0.36** | **0.04** | **0.18** |

The fish loop ported to C (a scratch C target, `-O3`, `-ffp-contract=off`, the same arithmetic in the same order),
Ocean, medians of 5, interleaved [M]:

| Fish loop | Simulation ms/s | Process ms/s | Frames |
|---|---:|---:|---|
| As shipped (Swift) | 14.53 | 20.96 | baseline |
| Same Swift, written tightly (unsafe buffers, no per-access checks) | 12.96 | 19.33 | identical |
| C | 12.84 | 19.19 | identical |

C's loop costs the same as the tight Swift loop: in `sample`, 2,276 + 763 samples against 3,014 [M]. The 11 % saving
comes from how the loop is written, not from the language. Two lessons from the port: clang fuses multiply-adds by
default, and that would change the frames (it needed `-ffp-contract=off`); and the C struct had to mirror Swift's
`Fish` layout, which I could only check at run time.

So a faster language could save at most what the unchecked build saves, about 0.4 points of a core. Deleting all
our work would save at most 2.1 points [M].

## 3. What no language changes (sources checked)

- **The live numbers** are `top` means from one 60 s run per row, one order, at the director's desk on 2026-11-21
  (`reports/t8.md` on perf-e1, the "Session" table; the raw `results.log` is not in the repo). App: 10.7-13.7 % at
  30 fps, 6.2-8.7 % at 15. WindowServer added: +18-22 points at 30, +9-11 at 15. Its idle baseline drifted from
  8.9 % to 6.85 %, so the added figures are ±1 point [R]. a2's table is the same data.
- **The live app spends 5-7 times what the bench measures.** From those pairs, each extra frame per second costs the
  app about 0.9-1.6 ms of CPU, against 0.03-0.2 ms of our drawing per screen [E: two points per habitat, one run
  each]. That is the presentation path (drawable, Core Animation, driver, WindowServer messages). It is the same API
  in every language. Swift's share of it can only be seen in a live `sample` of the test copy, which needs the
  director.
- **Compositing**: checked at the source. Mozilla's bug says "whenever a CALayer is touched, the window server will
  recomposite the entire layer… There is no API to mark parts of a layer as damaged" (verbatim; the 50 % vs 37 %
  WindowServer tile figures are for scrolling simple websites) ([bug 1491456](https://bugzilla.mozilla.org/show_bug.cgi?id=1491456)).
  Firefox 70's power cuts are verbatim, measured on a 2013 Intel MacBook Pro with the 3.6 W idle subtracted
  ([Mozilla Gfx](https://mozillagfx.wordpress.com/2019/10/22/dramatically-reduced-power-usage-in-firefox-70-on-macos-with-core-animation/)).
  Apple's direct-to-display page only renders with JavaScript, so I could not check its wording. Its point, that only
  a full-screen window gets the low-cost path, does not depend on the wording.

## 4. The options

Savings are in points of one core on the desk at 30 fps, against the app's 11-14 % plus WindowServer's +18-22.
Effort counts one builder at a time with golden frames, review and a fix round.

| Option | CPU saved | Memory / binary / launch | Code | Effort | Risks |
|---|---|---|---|---|---|
| **Swift, tighter hot paths** (unsafe buffers in 4-5 loops, exclusivity off for OceanKit or locals, fewer `atan2`) | 0.2-0.4 [M bound] | 0 / −2.6 MB by stripping / 0 | ± a few hundred lines | 1-2 weeks | low; frames identical [M] |
| **C core under the Swift shell** | the same 0.2-0.4 (C = tight Swift [M]) | −5 MB heap at best [E] / ~0 / 0 | ~14k lines ported + 1-2k of glue | 5-8 weeks | two languages; mirrored struct layouts; FP contraction; memory safety lost |
| **C++ or Objective-C++** (Apple's metal-cpp, macOS 26 build available ([Apple](https://developer.apple.com/metal/cpp))) | the same | same as C | as C; the 4,076 SwiftUI lines stay Swift or are redone in AppKit | 5-8 core, 10-14 whole | as C, plus manual retain/release in metal-cpp |
| **Rust** ([objc2](https://docs.rs/objc2/) 0.6; `objc2-app-kit` / `objc2-metal` 0.3, pre-1.0; the old `metal` crate is deprecated in their favour ([docs.rs](https://docs.rs/metal/=0.33.0/))) | the same at best: Rust checks bounds too [E] | ~same | no SwiftUI from Rust: Settings, card and welcome in AppKit by hand, or a Swift shell | 5-8 core, 12-16 whole | two toolchains in CI; universal build is two Rust targets plus `lipo`; pre-1.0 bindings; frame matching |
| **Zig** ([zig-objc](https://github.com/mitchellh/zig-objc), [mach-objc](https://awesome.ecosyste.ms/projects/github.com%2Fhexops%2Fmach-objc); no maintained AppKit binding found) | the same | ~same | as Rust, with less binding | 6-10 core, 14-20 whole | pre-1.0 language that breaks between releases; the most hand-written bridging |
| **Simulation and drawing as Metal compute** | up to ~1-1.5 off the CPU, moved to the GPU (which then wakes 60 times a second) [E] | +GPU buffers | new kernels; the 708-line shader file grows several times | 8-12 weeks | **cannot match today's frames**: Metal has no 64-bit floats (the sims use `Double`), each fish sees fish already moved this step, and random draws are in sequence. It is a new simulation, judged by eye |

Signing and notarization are the same for all rows: they apply to the bundle, whatever made the binary. In every row,
WindowServer's +18-22 points and the app's presentation cost stay.

## 5. What comparable Mac apps use

- **Ghostty**: a Zig core (libghostty, C ABI) under a Swift AppKit/SwiftUI macOS app, Metal renderer
  ([ghostty.org](https://ghostty.org/docs/about)). The core is Zig so the same code can serve Linux GTK; the Mac
  shell is Swift.
- **Zed** (Rust, its own GPUI framework, Metal on macOS) ([zed.dev](https://zed.dev/blog/videogame),
  [120 fps](https://zed.dev/blog/120fps)) and **Warp** (Rust, "build their own UI framework… essentially… a browser",
  Metal) ([Warp](https://warp.dev/blog/how-warp-works)). Both are cross-platform and wrote their own UI framework.
- **Live wallpapers**: Plash is Swift (built on the Swift packages Defaults and KeyboardShortcuts) ([GitHub](https://github.com/sindresorhus/Plash)); Phosphene is Swift inside
  Apple's WallpaperAgent; Backdrop and Wallper stay cheap by pausing and decoding video on the media engine, not by
  language (sources in `docs/plans/2026-11-27-perf-research-macos.md` §3).

The pattern: another language for a core when the product is cross-platform; Swift for a Mac-only shell. No
comparable app I found chose a language for speed over Swift on a Mac-only product.

## 6. Recommendation

1. **Keep Swift.** Fold the tight-loop work into the lean plan's rewrite: unsafe buffers in the Ocean fish loop, the
   Web constraint and painter loops and the Meadow painter, and exclusivity checks off where `sample` shows them.
   Measured bound: 0.2-0.4 points, frames identical. Strip the shipped binary (`Tools/build.sh` doesn't): −2.6 MB
   per architecture.
2. **Spend the performance effort where the cost is**: frames shown (pausing when covered, an even rate). Add one
   live `sample` of the test copy to the director's planned session, to account for the ~9 points of app CPU the
   bench can't see.
3. **A rewrite would be worth it only if**: (a) that live sample shows our own Swift, not Apple's frameworks, costs
   more than ~5 points; or (b) the product goes to Windows or Linux (then a Rust or Zig core under a Swift shell, as
   Ghostty does); or (c) the animal counts must grow ten-fold beyond what tight Swift sustains (then Metal compute,
   accepting new frames).

The lean plan's paragraph said a rewrite saves "at most about 1 point". The measured figures are about 0.4 points
from the language itself and 2.1 points if our code cost nothing at all.

## Noticed

- `Tools/build.sh` ships unstripped binaries (5.2 MB → 2.6 MB arm64 with `strip`).
- Swift's exclusivity checks are 13.7 % of Ocean's thread and half of the Meadow's simulation time (1.1 → 0.55
  ms/s with them off).
