import CoreGraphics
import Foundation
import OceanKit

/// The golden frames' matrix (reports/l0.md part 3). `full` is all of it; `quick` takes a few cases from every group.
public enum GoldenMatrix {
    public static let groups: [String] = ["stills", "lineups", "scripted", "pace", "long", "desk", "relayout", "sheets"]

    /// The owner's desk: a 2560 x 1440 monitor above the 1800 x 1169 built-in display, offset 375 pt.
    static let monitor = CGRect(x: 0, y: 0, width: 2560, height: 1440)
    static let laptop = CGRect(x: 375, y: 1440, width: 1800, height: 1169)
    static let habitats: [HabitatKind] = [.ocean, .web, .meadow]

    static func size(_ w: CGFloat, _ h: CGFloat) -> [CGRect] { [CGRect(x: 0, y: 0, width: w, height: h)] }

    static func make(_ name: String, _ habitat: HabitatKind, light: Bool = false, calm: Bool = false, seed: UInt64,
                     _ screens: [CGRect], _ edit: (inout GoldenCase) -> Void = { _ in }) -> GoldenCase {
        var s = Settings.defaults
        s.grid = true  // as the goldens were recorded; the grid is off by default from 3.1.1 (the no-grid cases turn it off)
        s.habitat = habitat
        s.appearance = light ? .light : .dark
        s.calm = calm
        var c = GoldenCase(name: name, settings: s, screens: screens, seed: seed)
        edit(&c)
        return c
    }

    static func look(_ light: Bool, _ calm: Bool) -> String { (light ? "light" : "dark") + (calm ? "-calm" : "") }

    static func stills() -> [GoldenCase] {
        let sizes: [(String, CGFloat, CGFloat, CGFloat)] = [("340x150@2", 340, 150, 2), ("1280x713", 1280, 713, 1),
                                                           ("1800x1169@2", 1800, 1169, 2), ("2560x1440", 2560, 1440, 1),
                                                           ("101x52@1.25", 101, 52, 1.25)]
        var out: [GoldenCase] = []
        for h in habitats { for light in [false, true] { for calm in [false, true] { for seed: UInt64 in [1, 42, 4242] {
            for (label, w, ht, scale) in sizes { for warm in [0, 8] {
                // A canvas habitat's still is settled (warm-up 0) or live after 8 s; the Ocean warms up 0 or 8 s.
                let settle: Bool = h != .ocean && warm == 0
                let mode: String = settle ? "settled" : "warm\(warm)"
                out.append(make("stills/\(h)-\(look(light, calm))-s\(seed)-\(label)-\(mode)", h, light: light, calm: calm,
                                seed: seed, size(w, ht)) { c in
                    c.settle = settle
                    c.warmup = warm * 60
                    c.every = 0
                    c.scale = scale
                })
            } }
        } } } }
        return out
    }

    /// Each line-up at 1800 x 1169, dark, seed 42: its still, then 4 s at 15 fps.
    static func lineups() -> [GoldenCase] {
        var edits: [(String, HabitatKind, (inout Settings) -> Void)] = []
        for l in MeadowLineUp.all { edits.append(("meadow-\(l.title.lowercased().replacingOccurrences(of: " ", with: "-"))", .meadow, { l.apply(to: &$0) })) }
        for k in ButterflyKind.allCases { edits.append(("meadow-\(k.name)-1", .meadow, { $0.meadowButterflies = [k]; $0.meadowCount = 1 })) }
        edits.append(("meadow-all-12", .meadow, { $0.meadowButterflies = ButterflyKind.allCases; $0.meadowCount = 12 }))
        for k in SpiderKind.allCases { edits.append(("web-\(k.rawValue)", .web, { $0.webSpiders = [k] })) }
        edits.append(("web-no-jumper", .web, { $0.webJumper = false }))
        edits.append(("web-no-flies", .web, { $0.webFlies = false }))
        for k in SharkKind.allCases { edits.append(("ocean-\(k.rawValue)", .ocean, { $0.sharks = [k] })) }
        for d in [0.5, 1.5] { edits.append(("ocean-density-\(d)", .ocean, { $0.fishDensity = d })) }
        var out: [GoldenCase] = []
        for (name, h, edit) in edits {
            for still in [true, false] {
                out.append(make("lineups/\(name)-\(still ? "still" : "run")", h, seed: 42, size(1800, 1169)) { c in
                    edit(&c.settings)
                    if still { c.settle = h != .ocean; c.every = 0 } else { c.frames = 60 }
                })
            }
        }
        return out
    }

    /// Each habitat's script, 20 s at 15 fps (Calm: dark 1280 x 713 seed 5, light 1800 x 1169 seed 4242); one 6 s
    /// run at 60 fps; the Meadow's input at 30 and 120 Hz too.
    static func scripted() -> [GoldenCase] {
        var out: [GoldenCase] = []
        for h in habitats {
            let kind = GoldenScript.Kind(rawValue: h.rawValue)!
            var looks: [(Bool, Bool, UInt64, String, CGFloat, CGFloat)] = []
            for light in [false, true] { for seed: UInt64 in [5, 4242] {
                looks.append((light, false, seed, "1280x713", 1280, 713))
                looks.append((light, false, seed, "1800x1169", 1800, 1169))
            } }
            looks.append((false, true, 5, "1280x713", 1280, 713))
            looks.append((true, true, 4242, "1800x1169", 1800, 1169))
            for (light, calm, seed, label, w, ht) in looks {
                out.append(make("scripted/\(h)-\(look(light, calm))-s\(seed)-\(label)", h, light: light, calm: calm, seed: seed, size(w, ht)) { c in
                    c.script = kind
                    c.frames = 300
                })
            }
            out.append(make("scripted/\(h)-dark-s5-1280x713-60fps", h, seed: 5, size(1280, 713)) { c in
                c.script = kind
                c.frames = 360
                c.every = 1
            })
        }
        for hz in [30, 120] {
            out.append(make("scripted/meadow-dark-s5-1280x713-input\(hz)hz", .meadow, seed: 5, size(1280, 713)) { c in
                c.script = .meadow
                c.frames = 300
                c.inputHz = hz
            })
        }
        return out
    }

    /// Speed 0.5 and 1.5 and the grid off for each habitat, and the Ocean's wake in two accents: 10 s at 15 fps.
    static func pace() -> [GoldenCase] {
        var out: [GoldenCase] = []
        for h in habitats {
            let edits: [(String, (inout Settings) -> Void)] = [("speed-0.5", { $0.speed = 0.5 }), ("speed-1.5", { $0.speed = 1.5 }),
                                                               ("no-grid", { $0.grid = false })]
            for (name, edit) in edits {
                out.append(make("pace/\(h)-\(name)", h, seed: 5, size(1280, 713)) { c in edit(&c.settings); c.frames = 150 })
            }
        }
        for (name, accent) in [("accent-red", SIMD3<Float>(1, 0.23, 0.19)), ("accent-green", SIMD3<Float>(0.2, 0.78, 0.35))] {
            out.append(make("pace/ocean-\(name)", .ocean, seed: 5, size(1280, 713)) { c in
                c.settings.wakeColor = .accent
                c.accent = accent
                c.frames = 150
            })
        }
        return out
    }

    /// Each habitat, 60 s at 5 fps after 8 s, no input.
    static func long() -> [GoldenCase] {
        habitats.map { h in make("long/\(h)", h, seed: 7, size(1280, 713)) { c in c.frames = 300; c.every = 12 } }
    }

    /// The owner's desk, shared and separate; a side-by-side pair with a gap; the laptop unplugged and back; a
    /// line-up change on its way, then a held frame (the cap of 12). 4 s at 15 fps, at half scale.
    static func desk() -> [GoldenCase] {
        var out: [GoldenCase] = []
        let pair: [CGRect] = [CGRect(x: 0, y: 0, width: 1800, height: 1169), CGRect(x: 1900, y: 0, width: 1800, height: 1169)]
        for h in habitats {
            for shared in [true, false] {
                let mode: String = shared ? "shared" : "separate"
                for light in [false, true] {
                    out.append(make("desk/\(h)-\(mode)-\(look(light, false))", h, light: light, seed: 11, [monitor, laptop]) { c in
                        c.settings.sharedOcean = shared
                        c.frames = 60
                        c.scale = 0.5
                    })
                }
                out.append(make("desk/\(h)-\(mode)-hotplug", h, seed: 11, [monitor, laptop]) { c in
                    c.settings.sharedOcean = shared
                    c.frames = 60
                    c.scale = 0.5
                    c.changes = [15: .screens([monitor]), 35: .screens([monitor, laptop])]
                })
            }
            out.append(make("desk/\(h)-pair-gap", h, seed: 11, pair) { c in c.frames = 60; c.scale = 0.5 })
        }
        for (name, count) in [("more", 12), ("fewer", 3)] {
            out.append(make("desk/meadow-separate-lineup-\(name)-held", .meadow, seed: 11, [monitor, laptop]) { c in
                c.settings.sharedOcean = false
                var s = c.settings
                s.meadowCount = count
                c.frames = 24
                c.scale = 0.5
                c.changes = [16: .settings(s), 23: .hold]
            })
        }
        return out
    }

    /// 1800 x 1169, then 1280 x 713 mid-run, then back: 4 s at 15 fps.
    static func relayout() -> [GoldenCase] {
        habitats.map { h in
            make("relayout/\(h)", h, seed: 13, size(1800, 1169)) { c in
                c.frames = 60
                c.changes = [15: .screens(size(1280, 713)), 35: .screens(size(1800, 1169))]
            }
        }
    }

    /// The Meadow sketch's sheets: the flowers, and the flies at three heights, dark and light, 1600 x 913.
    static func sheets() -> [GoldenCase] {
        var out: [GoldenCase] = []
        for light in [false, true] {
            let sheets: [(String, MeadowWorld.Sheet, Double)] = [("flowers", .flowers, 0.5), ("flies-z0", .flies, 0),
                                                                 ("flies-z0.5", .flies, 0.5), ("flies-z0.92", .flies, 0.92)]
            for (name, sheet, z) in sheets {
                out.append(make("sheets/\(name)-\(look(light, false))", .meadow, light: light, seed: 4242, size(1600, 913)) { c in
                    c.sheet = (sheet, z)
                    c.every = 0
                })
            }
        }
        return out
    }

    public static func full(_ group: String) -> [GoldenCase] {
        switch group {
        case "stills": return stills()
        case "lineups": return lineups()
        case "scripted": return scripted()
        case "pace": return pace()
        case "long": return long()
        case "desk": return desk()
        case "relayout": return relayout()
        case "sheets": return sheets()
        default: return []
        }
    }

    /// The quick set: a few cases from every group, about a minute with the GPU; the CPU digests' check runs it.
    public static func quick(_ group: String) -> [GoldenCase] {
        let keep: [String] = ["stills/ocean-dark-s42-1280x713-warm8", "stills/web-light-s1-340x150@2-settled",
                              "stills/meadow-dark-calm-s4242-1800x1169@2-warm8", "stills/meadow-dark-s1-101x52@1.25-settled",
                              "lineups/meadow-all-12-run", "lineups/web-no-flies-run", "lineups/ocean-nurse-run",
                              "scripted/ocean-dark-s5-1280x713", "scripted/web-light-s4242-1280x713",
                              "scripted/meadow-dark-s5-1280x713", "scripted/meadow-dark-s5-1280x713-input120hz",
                              "pace/meadow-speed-1.5", "pace/ocean-accent-red", "long/web",
                              "desk/meadow-separate-hotplug", "desk/ocean-shared-dark", "desk/web-pair-gap",
                              "desk/meadow-separate-lineup-more-held", "relayout/meadow", "relayout/ocean",
                              "sheets/flies-z0.5-dark"]
        return full(group).filter { keep.contains($0.name) }
    }
}
