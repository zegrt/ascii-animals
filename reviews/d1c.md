# d1c · App distillation audit

Brief [d1](../briefs/d1.md). Reviewed commit `706d418a08e66a335a4ba3449caa2101adca2a9c` (`perf-e1`).

The first cuts are small. The largest reduction in the shipped target is moving the card probe into a developer target, subject to approval for the CLI and check changes. Keep the boundaries that let us exercise launch identity, handover, wallpaper recovery, and the update state machine without macOS side effects. The 25 fps and quarter-area flags are still needed for e1. The proposed app cuts leave the Ocean and Web ports, their random draws, and their parity checks alone.

I checked the [work board](../WORKBOARD.md) and [3.1 decisions and corrections](../docs/history/3.1-workboard.md). In particular, keep the three named Meadow line-ups and Custom, the size-based count and desk cap, welcome and card ordering, the focused screen and notch rule, the 20-second hover-paused countdown and three-hour awake/unlocked repeat, approved About credits and uninstall wording, event-window routing for the banner regression, and the format-based log reset. Preserve old settings, restore data, and the Sharks upgrade path.

## File-by-file

Line counts and ranges refer to the pinned commit. Savings are estimated net lines unless called out as lines moved from the app target. Identical means the proposed cut preserves behavior, including the developer entry points, except as explicitly marked for decision.

### `Sources/ASCIIAnimals/`

| File | Lines | Purpose and verdict |
|---|---:|---|
| `AboutWindow.swift` | 289 | About window, live strip, snapshot, and credits. **Trim.** 16, 57–60, 109–112, 138 and 243 narrate immediate code or repeat nearby descriptions (~7 lines, identical). Keep the appearance-settling comment, the link/credit presentation, and separate live/snapshot input. |
| `AppInfo.swift` | 19 | Names, versions and URLs. **Trim.** 8–9 unused private-to-target legal-name declaration and comment (2, identical, verified by search and build). The copyright literal is the displayed value. |
| `DesktopWindows.swift` | 150 | Per-display window, Metal layer, viewport and link. **Trim.** 52, 64–79 and 95–100 repeat the same frame/backing/drawable geometry. Share just the drawable-size and scale assignment across creation and fit (~3–5, identical with the same rounding and order). Retain the initial visibility and first-frame gate. |
| `Diagnostics.swift` | 93 | Collects diagnostics and presents the issue preview. **Keep as is.** 6–35 has real callers on the clipboard path and supplies facts for the issue path. 43–93 implements the review and explicit opt-in. Avoid combining the two outputs under the richer payload. |
| `HotKey.swift` | 35 | Carbon pause shortcut and registration lifecycle. **Keep as is.** 9–10 and 17–32 are a small registry for one ID, but replacing the callback dispatch requires preserving install and register failure paths. No worthwhile local cut. |
| `IdentityProbe.swift` | 156 | Snapshot CLI checks real host wiring and path confinement. **Keep as is.** Several assertions echo pure identity checks, but the actual bundle, adapters, and symlink cases cover a different boundary. Coordinate 59–69 with the updater probe simplification below. |
| `Launch.swift` | 56 | Resolves bundle identity, environment, and confined snapshot paths. **Trim.** 4–6, 21–22, 25–27 and 50 repeat the scope several times (~5, identical). Keep the non-regular-file rejection, realpath checks, and snapshot launch-ID stripping. |
| `LiveOceanView.swift` | 263 | Display-linked habitat for in-app surfaces and a snapshot readback. **Trim.** 156–158 is an unused resume wrapper (3, identical, verified). 93–95 and 122–125 duplicate sim layout; share the layout assignment while retaining first-layout vs rebuild warmup lengths and reset order (~2, identical). Keep 242–262, which onboarding's snapshot uses. |
| `Log.swift` | 72 | Rolling log and crash marker. **Trim.** 4–8 describes a per-version reset that the approved code replaced with a format-header reset. Replace with a short description (~3, identical). 44–51 is a line reader used by the card probe. Move with it if approved (8 app lines, developer tooling change). |
| `LoginItem.swift` | 16 | Sandboxes the ServiceManagement write boundary via launch identity. **Keep as is.** The typed refusal and localized description carry the probe/user contract. |
| `OceanDirector.swift` | 295 | Coordinates desktop layouts, simulation, power, rendering and pointer. **Trim.** 61 loses the process reference and 182–184, 194–195, 248–251 can state the visibility and held-frame invariants once (~8, identical). Keep the simulation/present split and layout ordering. |
| `OceanPreview.swift` | 121 | Debounced Settings still, with synchronous snapshot path. **Keep as is.** 43–71 distinguishes immediate reads from async generation and stale-result cancellation. The look key at 98–112 avoids re-rendering on unrelated settings. |
| `OceanStatus.swift` | 77 | Formats habitat state, color and reason for Settings and menu. **Trim.** 41–57 computes two pause details and returns the same presentation. Consolidate the construction with one reason selected per mode (~2–4, identical with exact reason precedence). |
| `OnboardingController.swift` | 1153 | First-run tour, legacy Web greeting, snapshot, and SwiftUI views. **Trim.** 453–454, 533, 544 and 717–724 contain lifecycle narration that can be reduced to the tour/Web distinction (~4). A fresh version could keep the tour view and session in separate files, with no net saving credited for the split. |
| `PointerMonitor.swift` | 143 | AppKit event adapter, fallback occlusion cache and test trace. **Trim.** 4–13 can state event-window authority, rectangle fallback and Space/display invalidation in fewer lines. 33–34 is an unused monitor-state accessor (combined ~7, identical, caller search). 108–143 is a supported diagnostic during the pending banner repro. Removing the trace later would change test output. |
| `Presets.swift` | 106 | Preset catalogs and species titles/summaries. **Trim.** 81–82 forwards the unchanged `MeadowLineUp.all` array (2, identical with callers switched). Keep spider first-occurrence order, Meadow share rules, and the explicit shark browser order. |
| `SelfUpdater.swift` | 192 | Download, checksum/signature validation, replacement, and relaunch helper. **Trim.** 75–79 is a one-user stage-and-commit wrapper used by the identity probe. Have that probe call `stage` directly for the refusal, keeping its printed label if preserving the CLI (net ~2 together with `IdentityProbe.swift`, identical for the test path). Keep the typed errors, stage/commit split, and signature checks. |
| `SettingsStore.swift` | 78 | Saves settings, detects arrival and creates transient snapshot settings. **Trim.** 47–64 duplicates reading the arrival facts. Share the fact lookup while preserving the snapshot override, the launch-only write and the existing stored-value rule (~3–5, identical). |
| `SettingsView.swift` | 760 | Settings window, preview header, habitat controls and app preferences. **Trim.** 303–304 computes the same shark size twice; use one binding in context, mainly a readability cut (0). 357–399 and 587–628 are worth keeping while the rows have different gestures and help. 436–575 keeps named line-ups, custom species switches and count. |
| `SharksHandover.swift` | 192 | Applies Sharks migration and watches for later launches. **Trim.** 84, 88–90 and 148–153 can be shortened (~5, identical), preserving the reason to use KVO and keep recovery data before removal. 16 is used by the probe and the real app path, and permission remains explicit. |
| `StatusMenu.swift` | 443 | Menu bar status and commands, plus snapshot outline. **Trim.** 187–233 repeats adding line-ups, numbered shortcuts, subtitles and selected custom entry. Share only the item insertion sequence using concrete titles/summaries and selectors, with the Web toggles and edit tails left in each branch (~10–15, identical). Keep the `i < 9` shortcut contract in the shared code. 383 adds a forwarding layer over the section-header initializer; use the initializer where helpful (1, identical). |
| `SystemSignals.swift` | 101 | OS notifications, polling reconciliation and power-input mapping. **Keep as is.** The poll is recovery for missed notifications, and the paired notification centers have distinct lifetimes. |
| `SystemWallpaper.swift` | 172 | Renders stills and adapts the keeper to macOS. **Trim.** 57 has an unused delay default (0, identical, verified; `main.swift:210` supplies the delay). 6–7 and 97–98 describe the superseded two-file rotation; rewrite to describe staged atomic replacement (~2, identical). Keep separate scheduling generations, restore and uninstall gates. |
| `UIFonts.swift` | 44 | Bundled/dev font loading and icon fallback. **Trim.** 24–25 is an unused availability accessor (2, identical, caller search). Keep both font search paths and the AppKit/SwiftUI conversion. |
| `Uninstaller.swift` | 70 | Confirmation, restore attempt, retention and removal. **Trim.** 32 can call `SystemWallpaper.defaultStillsFolder` for the same permitted identities instead of rebuilding the Animals path from `CrashMarker.folder` (0; same location under the existing identity gate). Keep retention and failure reporting. |
| `UpdateService.swift` | 199 | Update engine host for network, timers, notices and UI. **Keep as is.** 108–129 contains very small forwards implementing the host boundary used by headless checks. Keep explicit manual checks separate from automatic scheduling. |
| `WhatsNewCard.swift` | 1527 | Meadow card presentation, preview evidence, lifecycle, drawing and probes. **Trim.** 374–753 and 871–877 are the bulk of the test-driver source. Move into developer tooling with 1141–1153 and 1311–1318 instrumented only where needed (roughly 390 app lines, largely moved, CLI/check change). Preserve 218–245 and the production preview's draw measurement, launch ID and close reason. 1073 still says it listens for outside clicks. Fix that comment along with the numbered round notes if the probe stays (~7, identical). |
| `main.swift` | 303 | App delegate, launch/quit wiring and snapshot CLI. **Trim.** 232–290 could separate the Settings snapshot's preparatory work from argument dispatch while keeping the early return, validation and confinement in the same order (0–5 net, identical). 286 changes with probe relocation (1 app line, CLI change). Keep the wallpaper delay and energy timer semantics. |

### `Sources/OceanKit/Domain/`

| File | Lines | Purpose and verdict |
|---|---:|---|
| `AppIdentity.swift` | 263 | Identity, launch flags, test folder and telemetry format. **Trim.** 88–92, 114–118 repeat immutable capabilities; retain named policy properties but derive simple pass-through capabilities from identity (~4, identical). Decide handover once from the environment and keep it stored. Keep log token formatting, FPS validation, launch ID, and area geometry. |
| `Handover.swift` | 133 | Pure migration and greeting decisions. **Trim.** 63–68 and 87–93 are wrappers with check callers only. Point checks at the same `LaunchPlan` and full greeting entry point with explicit legacy inputs (~12 gross, identical app behavior, check rewrite requires decision). Keep the Web greeting for Sharks arrivals and legacy keys. |
| `MenuBarIcon.swift` | 61 | Focused display selection, notch normalization and arrow eligibility. **Keep as is.** Keep invalid/offscreen frame handling and translation for nonzero screen origins. |
| `Settings.swift` | 236 | Defaults, sanitization, tolerant decoding, Meadow line-ups and arrival. **Trim.** 81–102 uses repeated optional decode and branching. Write the same per-field fallback as a defaulted raw read and map recognized names, preserving absent/invalid fields vs valid arrays with unknown elements (~8–10, identical). Keep stored names and extreme FPS safety. |
| `Updates.swift` | 773 | Feed, update policy/state, report formatting and log format. **Trim.** 605–649 validates and reparses the accepted response. Pass the parsed `Reading` into `apply` while retaining the raw cached bytes, date, ETag and failure ordering (~5–8, identical). 185–212 and 281–296 repeat literal Markdown preamble/table/settings construction (~8, identical if both forms produce byte-for-byte text). Keep separate privacy and truncation behavior for the two outputs. |
| `WallpaperMemory.swift` | 483 | Persisted originals, still recognition, transaction and cross-version recovery. **Trim.** 229 and 353 name the brief and fix round (1, identical; keep the approved wording itself). 368–396 repeats tolerant memory decoding and decodes settings twice; share the decoder function and reuse that result (~2–4, identical), preserving folder fallback conditions and merge direction. Keep the recognized formats, per-display originals, readback verification, hidden Spaces, and retain-on-failure paths. |
| `WhatsNew.swift` | 521 | Greeting eligibility/waiter, card lifetime, placement, power and still framing. **Trim.** 171 and 262–263 can drop the superseded click behavior and t9 reference while retaining meanings of close reasons and the migration flag (~2, identical). 297–314 computes the live preview draw statistic and stays with that workflow. Keep frame scoring and geometry: changes to these constants change the card's pixels. |

### `Sources/OceanChecks/`

| File | Lines | Purpose and verdict |
|---|---:|---|
| `AppChecks.swift` | 776 | Feed, report, greeting, migration and card checks. **Trim with director decision.** 594–610, 627–628 and 770–773 pin source spellings. Replace with behavioral host/parser checks for card evidence and focused placement, retaining the common-run-loop exercise at 612–625 (~15–25 net, changes checks). Fixture strings at 555–575 are a producer/consumer contract rather than a reason to remove the log-format coverage. |
| `UpdateChecks.swift` | 830 | Mock-host stages, cache, settings, report contents and log privacy. **Trim.** Consolidate the repeated fixture/limit exercise at 663–745 into named cases with the same real error, fake stamp, old-log and unfinished-write assertions (~10–15, same checks). Keep file-backed log-format upgrade checks at the end. |
| `WallpaperChecks.swift` | 961 | Fake desktop plus disk tests for restore failures, legacy stores and Sharks removal. **Trim.** Replace round labels at 376, 427, 489, 790 and 894 with the recovery scenario where useful (~3, identical). The paired 946–947 cases exercise distinct quit-only vs quit-plus-uninstall paths. A common fixture might obscure which wallpaper each Space owns. Preserve the explicit setup and recovery expectations. |
| `GreetingChecks.swift` | 157 | Pure greeting wait, interruptions and preview policy. **Trim.** Remove round references at 4–5, 50, 59–60 and 98, keeping the timing and policy intent (~2, identical). The wait/mark transitions and machine-state combinations protect behavior that the offline renderer cannot see. |
| `IdentityChecks.swift` | 174 | Launch identity isolation, e1 flags and script/protocol agreement. **Trim with director decision.** 115–121 and 160–173 inspect shell text. Replace with a harmless shared manifest or a dry script contract that verifies the constructed identities, producer and parser together (up to ~15 if the selftest carries coverage; changes checks). Keep the explicit hostile flag/identity cases. |
| `SettingsChecks.swift` | 291 | Old/corrupt JSON, supported settings and Meadow area/count behavior. **Trim with director decision.** 5–12 belongs with RNG checks if moved (+0 overall, check move); 60–87 could consolidate overlapping defaults into one case while preserving all assertions (~3–5, check merge). Keep the exact persisted keys, the chosen defaults and the desk-cap cases. |

### `Tools/` and `.github/`

| File | Lines | Purpose and verdict |
|---|---:|---|
| `Tools/build.sh` | 72 | Checks, universal build, app/test assembly, signing and provenance. **Keep as is.** 11–21 and 49–68 deliberately distinguish product and test identity and verify the result. CI currently executes its checks separately as well. |
| `Tools/package.sh` | 34 | Packages the styled DMG and updater ZIP. **Keep as is.** 13–17 reconstructs a moved or unusable venv and 19–24 handles Retina art. Removing fallback paths changes the package workflow. |
| `Tools/install.sh` | 18 | Quick local install, quits existing process and launches the installed copy. **Keep as is for this audit.** 10–17 performs the documented live operation. Deletion would remove a developer entry point and requires approval. |
| `Tools/uninstall.sh` | 12 | Finds an installed Animals bundle and invokes its uninstall entry point. **Keep as is.** Removing it leaves the app menu, with a different caller and entry point. |
| `Tools/embed-font.sh` | 15 | Regenerates the font Swift source. **Keep as is.** Generated data needs a reproducible source, and the emitted notice travels with it. |
| `Tools/energy.sh` | 1195 | Isolated launch/preflight, capture and validation, recovery, preview, calibration and fixtures. **Trim.** 1136–1151 duplicates construction of the run label and output summary (~3–5 possible while preserving exact console and log bytes). 114–155 and 1075–1195 are the mode boundaries. Retiring `calibrate` and/or `preview` would also affect fixtures, modes and app hooks; only after the director confirms which still serve this release. Keep status/recover, lock ownership, path and start-time checks, per-display rate/power validation and the new e1 arguments. |
| `Tools/dmg-art.swift` | 142 | Regenerates the DMG backgrounds with CoreGraphics. **Trim.** 72–74 always uses the default outer opacity of zero (0 lines, unused parameter, identical). 93–107 never uses the width result and every caller leaves kern at zero. Remove the return value and discarded-result assignments while keeping the explicit zero kern attribute and width calculation (~1–2 plus shorter callers, identical). |
| `Tools/dmg-settings.py` | 31 | Finder layout and artifact settings consumed by dmgbuild. **Keep as is.** It is a compact explicit layout; preserve artwork fallback and icon positions. |
| `.github/workflows/ci.yml` | 24 | PR/main compilation and headless checks. **Trim with director decision.** 21–22 duplicates the check run at `Tools/build.sh:24–26` with the same job environment (2, CI check step and log presentation change). |
| `.github/workflows/release.yml` | 42 | Tag and notes validation, build, packaging and release. **Keep as is.** 19–23 repeats CI toolchain selection, but a shared workflow or tiny script would add indirection for about five duplicated lines. |
| `.github/ISSUE_TEMPLATE/config.yml` | 5 | Blank issue option and upstream Ocean contact. **Keep as is.** Removing or adding upstream routing changes the issue UI. |
| `.github/ISSUE_TEMPLATE/problem.yml` | 22 | Issue form and diagnostics instructions. **Keep as is.** Any trimming affects user-facing copy or fields. |

## Distilled shape

Fresh-code estimates retain the current behavior and supported commands. Ranges include readability and protocol comments. The optional probe move leaves most of its source in a developer target.

| Area | Files and approximate lines per file |
|---|---|
| Launch, settings and actions | `main` 285–303, `AppInfo` 17, `Launch` 48–52, `IdentityProbe` 150–156, `SettingsStore` 72–75, `HotKey` 33–35, `LoginItem` 16 |
| Desktop | `DesktopWindows` 145, `OceanDirector` 280–290, `SystemSignals` 100, `PointerMonitor` 135–140, `SystemWallpaper` 168–172 |
| App UI | `AboutWindow` 280, `LiveOceanView` 255, `OceanPreview` 120, `OceanStatus` 73, `Presets` 104, `SettingsView` 750–760, `StatusMenu` 425–432, `UIFonts` 44 |
| Greetings | `OnboardingController` or `OnboardingSession` and `OnboardingView` together 1,140–1,153, `WhatsNewCard` 1,510–1,527 or ~1,130 plus ~390 in the developer target |
| Updates, diagnostics, removal | `UpdateService` 199, `SelfUpdater` 187–192, `Diagnostics` 93, `Log` 69, `SharksHandover` 185–192, `Uninstaller` 70 |
| Domain | `AppIdentity` 255–263, `Handover` 120–133, `MenuBarIcon` 61, `Settings` 225–230, `Updates` 755–765, `WallpaperMemory` 475–483, `WhatsNew` 515–521 |
| Checks | `AppChecks` 750–776, `UpdateChecks` 815–830, `WallpaperChecks` 960, `GreetingChecks` 157, `IdentityChecks` 159–174, `SettingsChecks` 285–291 |
| Tools and GitHub | `build.sh` 72, `package.sh` 34, `install.sh` 18, `uninstall.sh` 12, `embed-font.sh` 15, `energy.sh` 1,185–1,195, `dmg-art.swift` 140, `dmg-settings.py` 31, `ci.yml` 22–24, `release.yml` 42, `config.yml` 5, `problem.yml` 22 |

## Builder groups

Apply these independently. All use a clean baseline and the same toolchain, then `swift build`, `swift run -c release OceanChecks`, and the renderer comparison below. The file-specific checks establish behavior at boundaries that the renderer does not exercise.

| Group | Files and cuts | Approximate savings | Additional evidence |
|---|---|---:|---|
| A. Unused declarations and arguments | `AppInfo` legal name, `LiveOceanView` unused start and shared layout, `SystemWallpaper` delay default/comments, `Uninstaller` shared stills path | 9 | Check reference sites, preserve warmup seed/step counts and verify the restore path in `WallpaperChecks`. The three declaration/default cuts already built and matched below. |
| B. Desktop and presentation | `DesktopWindows` geometry, `OceanDirector`, `PointerMonitor`, `AboutWindow`, `OnboardingController` comments and unused pointer-state accessor, `UIFonts` unused availability accessor, `OceanStatus` pause reasons, `Presets` alias, `StatusMenu` insertion, `SettingsView` row, `main.swift` snapshot dispatch | 37–52 | Compare each menu outline and Settings/About/welcome snapshot in a separately authorized isolated environment. Use the two-display offline run and the existing pointer, power and greeting checks. The pending notification-banner session is the macOS routing evidence. |
| C. Settings and identity | `Launch` comments, `AppIdentity` policy forwards, `SettingsStore` arrival facts, `Settings` tolerant reads | 20–24 | Decode saved and corrupt JSON, unknown entries and extreme FPS. Exercise test, real and bare identity plans with both area options, quiet/preview and invalid launch IDs via `OceanChecks`. |
| D. Update and recovery | `Updates` single feed parse and shared Markdown pieces, `WallpaperMemory` decoder/comments, `SharksHandover` comments, `Log` comment, `UpdateChecks` fixture setup | 29–40 | Preserve transition, callback, ETag and cache traces, and compare clipboard/report outputs byte for byte on the same inputs. Run fixture cases for hidden Spaces, failed readback, reinstalls and Sharks migration. |
| E. Developer tooling and card comments | `IdentityProbe` stage refusal, `SelfUpdater` unused-for-production wrapper, `WhatsNewCard` and `WhatsNew` comments, `energy.sh` run label, `dmg-art.swift` unused return/parameters | 15–18 | Run the dry energy selftest and compare stdout/strings. Regenerate 1x/2x backgrounds from the same `OceanTool still` input into scratch and compare hashes. Review the identity refusal via source and build here. Running the app's probe is outside this audit. |

Screenshot and live checks above are acceptance evidence for later builders where permitted by the director. For this audit I used only offline commands on the detached checkout.

### Renderer comparison

- For each `ocean`, `web`, and `meadow`, run `OceanTool still <out.png> 340x150 --scale 2 --seed 5 --habitat <habitat>` and `OceanTool frames <out-dir> 640x360 --seconds 2 --fps 15 --seed 17 --habitat <habitat>`. Run each once in the default dark appearance and again with `--light --calm`. Add `--interact` to the Web frame runs. The accepted interaction script and event sequence are further covered by `OceanChecks`.
- For a larger pass use `still` at `1800x1169 --scale 1 --seed 31` for all habitats and both themes. Exercise multiple displays with `OceanTool meadow-desk <out-dir> --seed 5 --seconds 1 --fps 15 --scale 0.25` and repeat with `--light`. The existing layout checks exercise shared and separate scenes and changes to display geometry.
- Hash every PNG by relative path and compare the manifests. These commands cover renderer output and simulated layout. They cannot validate AppKit windows, snapshot hosting, actual Spaces, login items, or the update UI.

### Measured at the pinned commit

- Baseline `swift build` passed. Baseline `swift run -c release OceanChecks` reported **355 passed, 0 failed**. `ENERGY_DRY=1 bash Tools/energy.sh selftest` reported **0 failed**.
- Used `rg` across source and tooling for legal-name usage, preview start callers, explicit wallpaper scheduling delay, probe-only wrappers and line reader, snapshot command wiring, and producer/consumer log checks.
- Applied three scratch cuts only: removed `AppInfo.legalName`, removed `LiveOceanView.start()`, and removed the default on `SystemWallpaper.scheduleApply`'s delay. Rebuilt with `swift build` and reran release `OceanChecks` (**355 passed, 0 failed**). The stills and short frames matrix plus the dark desk run above produced **201 byte-identical PNGs** before and after. SHA-256 of the sorted manifest was `cfa0a763e5886a2137d6233112000f0cfbe845db157c21716c7e1acf481b19e3` both times. The larger stills and light desk repeat are proposed for builders. Coverage comes from the whole-file inventory and focused source inspection, caller searches and checks. Line savings beyond the three scratch cuts are estimates.
- Both builds emitted linker search-path warnings. The app also emitted the existing weak-reference warning in the card's drawn probe. The audit did not execute either app identity, a live energy mode, or packaging/install/uninstall.

### Check comments

A separate two-file group can remove the process references from `WallpaperChecks` and `GreetingChecks` (~5 lines). Run all 355 checks and the renderer comparison above.

## Decisions for the director

- Move the large card probe (about 390 app-target lines) and its line-only log accessor out of the shipped target. This changes how `--snapshot-whatsnew-probe` is invoked. Preserve the preview mode's live measurements and the independent drawn probe while that release gate still uses them.
- After e1 measurement and the live card check, decide which energy CLI modes are still needed. Retiring calibration removes the built-in-only count workflow. Retiring preview removes the supervised card confirmation flow and its parser/hooks. Retiring pointer trace now removes evidence for the pending banner check.
- Approve or decline making the Handover checks call the production APIs directly and deleting the two check-only wrappers. The legacy branch inputs stay covered.
- Approve replacing `AppChecks` source-string assertions with observable card/placement/telemetry behavior and `IdentityChecks` shell-source assertions with an isolated producer/parser contract. This changes where the failures are detected.
- Approve or decline moving `rngDeterministic` and consolidating the overlapping default-setting cases. No default values or upgrade fixtures need to change.
- Approve or decline removing the separate CI Checks step. The universal build still runs the checks, with failures reported through its build step and log.
- Keep the current install and uninstall scripts unless their command-line entry points are intentionally retired. Their removal would change the documented developer workflow.
