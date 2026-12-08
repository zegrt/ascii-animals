import CoreGraphics
import Foundation
import OceanKit

/// README and site media: one habitat with a scripted pointer aimed at what is on screen (a school of fish, a web, a
/// bare patch of meadow). Writes the frames and `pointer.txt`, the pointer per frame (`frame x y shown pressed`, in
/// the frame's pixels; the size is in points, drawn at `scale`), so the cursor can be drawn on afterwards.
///
/// The `-tour` gestures are one habitat's part of the README's single take: the pointer comes in `from` the menu item
/// that was just clicked, does that habitat's thing, and ends `to` the menu icon, holding there while the menu opens.
enum Gesture: String, CaseIterable {
    case oceanMove = "ocean-move"
    case webClick = "web-click"
    case meadowStill = "meadow-still"
    case meadowClick = "meadow-click"
    case webMove = "web-move"
    case oceanClick = "ocean-click"
    case oceanTour = "ocean-tour"
    case webTour = "web-tour"
    case meadowTour = "meadow-tour"

    var habitat: HabitatKind {
        switch self {
        case .oceanMove, .oceanClick, .oceanTour: return .ocean
        case .webClick, .webMove, .webTour: return .web
        case .meadowStill, .meadowClick, .meadowTour: return .meadow
        }
    }

    /// The longest it runs; a tour stops sooner, when its pointer has held at the menu icon for `menuHold`.
    var seconds: Double { self == .meadowStill || self == .meadowTour ? 20 : self == .webTour ? 9 : 8 }

    /// How long a tour's pointer rests on the menu icon at the end: the menu opens and the next habitat is picked.
    static let menuHold = 1.4

    /// The pointer at time `t` (s): where it is, nil when it is off the desktop, and whether it clicks at `t`.
    final class Script {
        let gesture: Gesture
        let sim: HabitatSim
        let w: Double, h: Double
        /// For a tour: where the pointer comes in (the menu item just clicked) and where it ends (the menu icon).
        let from: (Double, Double), to: (Double, Double)
        /// For a tour: when it ends, once known (the Meadow's depends on when a butterfly lands).
        private(set) var end: Double?
        private var clicked: Set<Int> = []
        private var landedAt: Double?

        init(_ gesture: Gesture, sim: HabitatSim, size: CGSize, from: (Double, Double)? = nil,
             to: (Double, Double)? = nil) {
            self.gesture = gesture
            self.sim = sim
            w = Double(size.width)
            h = Double(size.height)
            self.from = from ?? (0.9 * w, 0.2 * h)
            self.to = to ?? (0.88 * w, 0.01 * h)
        }

        /// The last leg of a tour: from `p` to the menu icon, starting at `t0`, then resting there.
        private func leave(_ p: (Double, Double), at t0: Double, _ t: Double) -> (Double, Double) {
            end = t0 + 1.1 + Gesture.menuHold
            return mix(p, to, (t - t0) / 1.1)
        }

        private func ease(_ t: Double) -> Double { let u = min(max(t, 0), 1); return u * u * (3 - 2 * u) }
        private func mix(_ a: (Double, Double), _ b: (Double, Double), _ t: Double) -> (Double, Double) {
            let u = ease(t)
            return (a.0 + (b.0 - a.0) * u, a.1 + (b.1 - a.1) * u)
        }

        /// The middle of the densest school, followed as it swims.
        private func school() -> (Double, Double) {
            guard let o = sim as? OceanSim else { return (w / 2, h / 2) }
            // The tour keeps to the middle, clear of the menu bar and the desktop's icons.
            let middle = { (f: Fish) in f.x > 0.2 * self.w && f.x < 0.75 * self.w && f.y > 0.25 * self.h && f.y < 0.8 * self.h }
            let fish = o.world.fish.filter { $0.alive && (self.gesture != .oceanTour || middle($0)) }
            guard !fish.isEmpty else { return (w / 2, h / 2) }
            let near: (Fish) -> [Fish] = { f in fish.filter { hypot($0.x - f.x, $0.y - f.y) < 160 } }
            let anchor = fish.max { near($0).count < near($1).count }!
            let group = near(anchor)
            return (group.map(\.x).reduce(0, +) / Double(group.count), group.map(\.y).reduce(0, +) / Double(group.count))
        }

        /// The largest web whose hub sits in the middle of the frame (any web if none does).
        private lazy var hub: (x: Double, y: Double, r: Double) = {
            guard let s = sim as? WebSim, !s.world.webs.isEmpty else { return (w / 2, h / 2, 100) }
            if gesture == .webTour {
                // The tour's web: the one nearest the middle-left, clear of the desktop's icons on the right.
                let best = s.world.webs.min { hypot($0.cx - 0.42 * w, $0.cy - 0.5 * h) < hypot($1.cx - 0.42 * w, $1.cy - 0.5 * h) }!
                return (best.cx, best.cy, best.radius)
            }
            let inner = s.world.webs.filter { $0.cx > 0.3 * w && $0.cx < 0.7 * w && $0.cy > 0.3 * h && $0.cy < 0.7 * h }
            let pool = inner.isEmpty ? s.world.webs : inner
            let best = pool.max { $0.radius < $1.radius }!
            return (best.cx, best.cy, best.radius)
        }()

        /// Two spots of bare ground in the middle, as far from any flower as they can be, and from each other.
        private lazy var bare: [(Double, Double)] = {
            guard let m = sim as? MeadowSim else { return [(0.38 * w, 0.58 * h), (0.62 * w, 0.42 * h)] }
            let flowers = m.world.flowers.all
            func room(_ x: Double, _ y: Double) -> Double {
                flowers.map { hypot($0.x + $0.ox - x, $0.y + $0.oy - y) - $0.radius }.min() ?? .infinity
            }
            var spots: [(Double, Double, Double)] = []
            for i in 0...20 { for j in 0...12 {
                let x = w * (0.25 + 0.5 * Double(i) / 20), y = h * (0.3 + 0.4 * Double(j) / 12)
                spots.append((x, y, room(x, y)))
            } }
            spots.sort { $0.2 > $1.2 }
            let a = spots[0]
            let b = spots.first { hypot($0.0 - a.0, $0.1 - a.1) > 0.3 * w } ?? spots[1]
            return [(a.0, a.1), (b.0, b.1)].sorted { $0.0 < $1.0 }
        }()

        func at(_ t: Double) -> (pos: (Double, Double)?, click: Bool) {
            switch gesture {
            case .oceanTour:
                // Down into the school with a click (a splash, the fish scatter), a loop through what is left of
                // it, a second splash in open water, then up to the menu.
                let c = school()
                let open = (c.0 < w / 2 ? 0.7 : 0.3) * w
                let b = (open, 0.62 * h)
                if t < 1.0 { return (mix(from, c, t / 1.0), false) }
                if t < 1.2 { return (c, once(0)) }
                if t < 3.6 {
                    let a = 4 * Double.pi * (t - 1.2) / 2.4
                    return ((c.0 + 60 * sin(a), c.1 - 40 * (1 - cos(a)) / 2), false)
                }
                if t < 4.6 { return (mix(c, b, (t - 3.6) / 1.0), false) }
                if t < 4.8 { return (b, once(1)) }
                return (leave(b, at: 5.0, t), false)
            case .webTour:
                // Across the hub's web, slowly enough for each thread it crosses to ring, back in to the middle
                // with a click (a fly lands in the silk), still while the spider comes for it, then up to the menu.
                let v = hub
                // Kept on the desktop and left of its icons.
                let keep = { (p: (Double, Double)) in (min(max(p.0, 0.06 * self.w), 0.78 * self.w), min(max(p.1, 0.12 * self.h), 0.9 * self.h)) }
                let a = keep((v.x + 1.3 * v.r, v.y - 0.6 * v.r)), b = keep((v.x - 1.2 * v.r, v.y + 0.5 * v.r))
                let hit = keep((v.x + 0.3 * v.r, v.y - 0.1 * v.r))
                if t < 0.9 { return (mix(from, a, t / 0.9), false) }
                if t < 3.1 { return (mix(a, b, (t - 0.9) / 2.2), false) }
                if t < 4.1 { return (mix(b, hit, (t - 3.1) / 1.0), false) }
                if t < 4.3 { return (hit, once(0)) }
                if t < 5.7 { return (hit, false) }
                return (leave(hit, at: 5.7, t), false)
            case .meadowTour:
                // Down to bare ground and still: a butterfly comes down and lands. It stays a moment, then the
                // pointer leaves for the menu and it lifts off.
                let spot = bare[0]
                if landedAt == nil, let m = sim as? MeadowSim, m.world.flies.contains(where: { $0.state == .cursor }) {
                    landedAt = t
                }
                if let l = landedAt, t >= l + 2.2 { return (leave(spot, at: l + 2.2, t), false) }
                return (mix(from, spot, t / 1.3), false)
            case .oceanMove:
                // In from the lower left, two tight loops through the school, out to the upper right.
                let c = school()
                let start = (0.08 * w, 0.9 * h), end = (0.94 * w, 0.12 * h)
                if t < 0.6 || t > 7.6 { return (nil, false) }
                if t < 2.2 { return (mix(start, (c.0 - 70, c.1), (t - 0.6) / 1.6), false) }
                if t < 5.8 {
                    let a = Double.pi + 4 * Double.pi * (t - 2.2) / 3.6
                    return ((c.0 + 70 * cos(a), c.1 - 45 * sin(a)), false)
                }
                return (mix((c.0 - 70, c.1), end, (t - 5.8) / 1.8), false)
            case .webClick:
                // Through the silk (it rings), a click that drops a fly into the web, then aside and still.
                let v = hub
                let enter = (v.x - 1.6 * v.r, v.y + 0.9 * v.r), hit = (v.x + 0.35 * v.r, v.y - 0.1 * v.r)
                let rest = (v.x + 1.2 * v.r, v.y + 0.75 * v.r)
                if t < 0.5 { return (nil, false) }
                if t < 2.2 { return (mix(enter, hit, (t - 0.5) / 1.7), false) }
                if t < 2.4 { return (hit, once(0)) }
                return (mix(hit, rest, (t - 2.6) / 1.2), false)
            case .webMove:
                // A slow S across the frame through the silk: each thread it crosses rings.
                if t < 0.4 || t > 7.6 { return (nil, false) }
                let u = (t - 0.4) / 7.2
                return ((w * (0.06 + 0.88 * u), h * (0.5 + 0.3 * sin(2 * Double.pi * u))), false)
            case .oceanClick:
                // Three clicks on open water, three splashes.
                let spots = [(0.3 * w, 0.62 * h), (0.55 * w, 0.38 * h), (0.74 * w, 0.66 * h)]
                if t < 0.4 || t > 7.6 { return (nil, false) }
                if t < 1.4 { return (mix((0.08 * w, 0.9 * h), spots[0], (t - 0.4) / 1.0), false) }
                if t < 1.6 { return (spots[0], once(0)) }
                if t < 3.0 { return (mix(spots[0], spots[1], (t - 1.8) / 1.0), false) }
                if t < 3.2 { return (spots[1], once(1)) }
                if t < 4.6 { return (mix(spots[1], spots[2], (t - 3.4) / 1.0), false) }
                if t < 4.8 { return (spots[2], once(2)) }
                return (mix(spots[2], (0.94 * w, 0.1 * h), (t - 6.0) / 1.6), false)
            case .meadowStill:
                // In, then still in open air: after 3 s a butterfly comes down and lands on it.
                let spot = bare[0]
                if t < 0.4 { return (nil, false) }
                return (mix((0.12 * w, 0.88 * h), spot, (t - 0.4) / 1.2), false)
            case .meadowClick:
                // Two clicks on bare ground, two blooms.
                let a = bare[0], b = bare[1]
                if t < 0.4 || t > 7.6 { return (nil, false) }
                if t < 1.6 { return (mix((0.1 * w, 0.88 * h), a, (t - 0.4) / 1.2), false) }
                if t < 1.8 { return (a, once(0)) }
                if t < 3.8 { return (mix(a, b, (t - 2.2) / 1.4), false) }
                if t < 4.0 { return (b, once(1)) }
                return (mix(b, (0.92 * w, 0.14 * h), (t - 5.6) / 1.8), false)
            }
        }

        /// True the first time click `i` comes up.
        private func once(_ i: Int) -> Bool { clicked.insert(i).inserted }
    }

    static func run(_ g: Gesture, out: URL, size: CGSize, scale: CGFloat, fps: Int, seed: UInt64, light: Bool,
                    from: (Double, Double)? = nil, to: (Double, Double)? = nil) throws {
        var s = Settings.defaults
        s.habitat = g.habitat
        if g == .meadowStill || g == .meadowTour { s.meadowCount = 4 }
        if [.oceanTour, .webTour, .meadowTour].contains(g) { s.grid = false }  // the director's call: the take has no grid
        if g == .oceanTour { s.fishDensity = 2 }  // the most fish the app allows: the school has to read at README size  // a calmer field, so the eye finds the one that lands
        if light { s.appearance = .light }
        try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
        let rec = try FrameRecorder(settings: s.sanitized(), size: size, scale: scale, seed: seed, warmup: 8)
        let script = Script(g, sim: rec.habitat, size: size, from: from, to: to)
        let steps = 60 / fps
        var tick = 0, lines: [String] = []
        var shown = false
        for i in 0..<Int(g.seconds * Double(fps)) {
            if let end = script.end, Double(tick) / 60 >= end { break }
            var pressed = false
            var last: (Double, Double)? = nil
            let img = try rec.next(steps: steps) {
                let t = Double(tick) / 60
                tick += 1
                let p = script.at(t)
                if let pos = p.pos {
                    if last.map({ $0 != pos }) ?? true || !shown { rec.habitat.pointerMoved(pos.0, pos.1) }
                    if p.click { rec.habitat.pointerDown(pos.0, pos.1); pressed = true }
                    shown = true
                    last = pos
                } else if shown {
                    rec.habitat.pointerLeft()
                    shown = false
                }
            }
            try StillRenderer.writePNG(img, to: out.appendingPathComponent(String(format: "f%04d.png", i)))
            // The Meadow: how many butterflies are bound for the pointer and how many sit on it.
            let m = (rec.habitat as? MeadowSim)?.world.flies
            let tail = m.map { f in " \(f.filter { $0.goal == .cursor }.count) \(f.filter { $0.state == .cursor }.count)" } ?? ""
            if let l = last {
                lines.append(String(format: "%d %.1f %.1f 1 %d", i, l.0 * Double(scale), l.1 * Double(scale), pressed ? 1 : 0) + tail)
            } else {
                lines.append("\(i) 0 0 0 0" + tail)
            }
        }
        try (lines.joined(separator: "\n") + "\n").write(to: out.appendingPathComponent("pointer.txt"), atomically: true,
                                                         encoding: .utf8)
        print("wrote \(lines.count) frames of \(g.rawValue) to \(out.path)")
    }
}
