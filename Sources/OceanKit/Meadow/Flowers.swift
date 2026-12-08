import CoreGraphics
import Foundation

// The sketch's flowers (Tools/meadow-sketch/meadow.html: `makeFlower`, `plant`, `replant`, `stepFlowers`, `clickAt`,
// `touchFlower`, `limitClicked`, `fadeFlower`, `resize`).

/// In the sketch's `KINDS` order.
public enum FlowerKind: Int, CaseIterable, Sendable {
    case daisy, coneflower, milkweed, fennel, clover, mustard, dandelion

    public var spec: MeadowTuning.Kind { MeadowTuning.kinds[rawValue] }
    public var name: String { String(describing: self) }
}

/// A rosette leaf on the ground under the bloom (it doesn't sway). Lengths in pt.
public struct FlowerLeaf: Equatable, Sendable {
    public var angle, length, width: Double
    /// 0 plain, 1 thread, 2 toothed, 3 trefoil, 4 lobed.
    public var kind: Int
}

/// One of mustard's florets, from the bloom's centre (pt).
public struct Floret: Equatable, Sendable {
    public var x, y, size: Double
    public var open: Bool
    public var turn: Double
}

/// A bloom seen from above. Found by `id`: a replant reorders the array and faded flowers leave it.
public struct Flower: Equatable, Sendable {
    public let id: Int
    public let kind: FlowerKind
    public var x, y: Double
    /// At full growth, pt.
    public var radius: Double
    public let turn: Double
    public let seed: Int
    /// Growth 0…1, drawn through `easeOutBack`.
    public var age: Double
    public let petals: Int
    /// The head's natural frequency, Hz.
    public let f0: Double
    /// The head's offset from the centre (pt) and velocity (pt/s): a damped spring in the wind.
    public var ox = 0.0, oy = 0.0, vx = 0.0, vy = 0.0
    /// The butterfly bound for or on it (0: none).
    public var busy = 0
    public var leaves: [FlowerLeaf]
    public var florets: [Floret]
    public let clicked: Bool
    /// The visited dim: seconds left, of `dimMax`.
    public var dimT = 0.0, dimMax = 1.0
    /// Fed, 0…1.
    public var lift = 0.0
    public var feeding = false
    /// Closing: `fade` runs 1 → 0 over 2 s, then it goes.
    public var fading = false, fade = 1.0
    public var touchedAt = -9.0
    /// Its `Terrain.rects` index.
    public var screen = 0
    /// Where it was reached from: its patch's centre, or its own when clicked.
    public var rootX = 0.0, rootY = 0.0
    /// `flowerSize · S` it was made at.
    public var sizeK: Double
    /// How far its drawing reaches from the centre, pt.
    public var reach: Double

    public var grow: Double { age >= 1 ? 1 : MeadowMath.easeOutBack(age) }
    public var visitDim: Double { dimT > 0 ? MeadowMath.smooth(0, 0.35, dimT / dimMax) : 0 }
}

/// A pollen spark a click let off, for the world's dust.
public struct PollenSpark: Equatable, Sendable {
    public var x, y, vx, vy, life, max: Double
}

/// What a click did, and how many sparks it let off (the buffer may have kept fewer).
public enum FlowerClick: Equatable, Sendable {
    case ignored
    case touched(id: Int, sparks: Int)
    case bloomed(id: Int, sparks: Int)
}

/// The meadow's flowers: planted in patches per screen, each head a damped spring in the wind, growing in with an
/// overshoot, lit while fed, dimmed after a visit; clicks touch a bloom or bloom one where there's room, at most 12
/// open, the oldest fading over 2 s. Step the breeze first. Nothing allocates per step once planted.
public final class Flowers {
    /// Small first (the draw order); clicked blooms on top.
    public private(set) var all: [Flower] = []
    public let breeze: Breeze
    public private(set) var terrain: Terrain
    public private(set) var cell: CGSize
    /// Every made flower takes an id, kept or not, as the sketch's.
    public private(set) var lastId = 0
    public private(set) var patches = 0
    /// Sparks not yet taken, at most 256; one past it is dropped (its numbers still drawn).
    public private(set) var sparks: [PollenSpark] = []

    /// A touch on flower `id` at (x, y): a butterfly feeding on it takes off.
    public var onTouched: ((_ id: Int, _ x: Double, _ y: Double) -> Void)?
    /// Flower `id` is closing: butterflies bound for or on it leave it.
    public var onClosing: ((_ id: Int) -> Void)?
    /// A replant finished: butterflies whose flower is gone leave it.
    public var onReplanted: (() -> Void)?

    // Leaf and floret storage of flowers gone, for the next ones made, so a click allocates nothing.
    private var spareLeaves: [[FlowerLeaf]] = []
    private var spareFlorets: [[Floret]] = []
    private static let leafRoom = 12

    private var unit: Double { breeze.unit }
    private var cw: Double { MeadowTuning.cellWidth(Double(cell.width)) }

    public init(terrain: Terrain, cell: CGSize, breeze: Breeze) {
        self.terrain = terrain
        self.cell = cell
        self.breeze = breeze
        sparks.reserveCapacity(256)
    }

    public func index(of id: Int) -> Int? {
        for i in all.indices where all[i].id == id { return i }
        return nil
    }

    public func flower(id: Int) -> Flower? { index(of: id).map { all[$0] } }

    /// A kind by weight, one draw.
    public func pickKind(_ rng: MeadowRandom) -> FlowerKind {
        var tot = 0.0
        for k in FlowerKind.allCases { tot += k.spec.weight }
        var u: Double = rng.unit() * tot
        for k in FlowerKind.allCases {
            u -= k.spec.weight
            if u <= 0 { return k }
        }
        return .daisy
    }

    private func pick(_ p: MeadowTuning.Pick, _ rng: MeadowRandom) -> Double {
        switch p {
        case .fixed(let v): return v
        case .between(let a, let b): return rng.range(a, b)
        }
    }

    /// Draws size, turn, seed, petals, f0, rosette and florets in the sketch's order, and takes the next id.
    public func make(_ kind: FlowerKind, x: Double, y: Double, grown: Bool, rng: MeadowRandom) -> Flower {
        let K = kind.spec
        let size: Double = K.r * unit * MeadowTuning.flowerSize
        let R0: Double = size * rng.range(0.82, 1.18)
        lastId += 1
        let id = lastId
        let turn = rng.range(0, TAU)
        let seed = rng.int(1, 1_000_000)
        let petals = rng.int(K.petals.lowerBound, K.petals.upperBound)
        let f0 = rng.range(K.f0.0, K.f0.1)
        var leaves: [FlowerLeaf] = spareLeaves.popLast() ?? []
        leaves.removeAll(keepingCapacity: true)
        leaves.reserveCapacity(Flowers.leafRoom)
        let a0 = rng.range(0, TAU)
        func add(_ a: Double, _ length: MeadowTuning.Pick, _ width: MeadowTuning.Pick, _ kind: Int) {
            let len = pick(length, rng) * R0
            let wid = pick(width, rng) * R0
            leaves.append(FlowerLeaf(angle: a, length: len, width: wid, kind: kind))
        }
        switch K.rosette {
        case let .ring(count, step, jitter, length, width, leafKind):
            let n = rng.int(count.lowerBound, count.upperBound)
            for i in 0..<n {
                let gap: Double = step ?? TAU / Double(n)
                add(a0 + Double(i) * gap + rng.range(-jitter, jitter), length, width, leafKind)
            }
        case let .cross(main, chance, extra):
            for l in main { add(a0 + l.offset, l.length, l.width, l.kind) }
            if rng.unit() < chance {
                for l in extra { add(a0 + l.offset, l.length, l.width, l.kind) }
            }
        }
        var florets: [Floret] = []
        if kind == .mustard {
            // 6–9 four-petalled florets in a loose spiral raceme, the first still a bud.
            florets = spareFlorets.popLast() ?? []
            florets.removeAll(keepingCapacity: true)
            florets.reserveCapacity(9)
            let m = rng.int(6, 9)
            let md = Double(m)
            for i in 0..<m {
                let di = Double(i)
                let r: Double = R0 * (0.18 + 0.78 * ((di + 0.5) / md).squareRoot())
                let a: Double = di * 2.39996 + turn
                let s: Double = R0 * rng.range(0.26, 0.34) * (1 - 0.25 * (di / md))
                let rot = rng.range(0, TAU)
                florets.append(Floret(x: cos(a) * r, y: sin(a) * r, size: s, open: i > 0, turn: rot))
            }
        }
        var f = Flower(id: id, kind: kind, x: x, y: y, radius: R0, turn: turn, seed: seed, age: grown ? 1 : 0,
                       petals: petals, f0: f0, leaves: leaves, florets: florets, clicked: !grown,
                       sizeK: MeadowTuning.flowerSize * unit, reach: 0)
        f.reach = reach(of: f)
        f.rootX = x
        f.rootY = y
        return f
    }

    /// `max(1.15 R, longest leaf) + 2 cells`.
    private func reach(of f: Flower) -> Double {
        var longest: Double = f.radius * 1.15
        for l in f.leaves { longest = max(longest, l.length) }
        return longest + 2 * cw
    }

    /// Whether a bloom of screen `i`, reached from `from` (its patch's centre), may stand at (x, y): on the screen, or
    /// up to 10 pt past its real edges only, on no other screen, not in a gap, with the way out from `from` (else the
    /// screen's nearest point) touching no other screen. With one screen this is the sketch's test.
    public func mayStand(_ x: Double, _ y: Double, screen i: Int, from: SIMD2<Double>? = nil) -> Bool {
        guard x.isFinite && y.isFinite, i >= 0 && i < terrain.rects.count else { return false }
        let r = terrain.rects[i]
        let minX = Double(r.minX), maxX = Double(r.maxX), minY = Double(r.minY), maxY = Double(r.maxY)
        if x < minX - 10 || y < minY - 10 || x > maxX + 10 || y > maxY + 10 { return false }
        if x >= minX && x <= maxX && y >= minY && y <= maxY { return true }
        if terrain.contains(SIMD2(x, y)) { return false }
        let b = terrain.bounds
        if x >= Double(b.minX) && x <= Double(b.maxX) && y >= Double(b.minY) && y <= Double(b.maxY) { return false }
        let qx: Double = min(maxX, max(minX, x))
        let qy: Double = min(maxY, max(minY, y))
        if x < minX && !realEdge(i, SIMD2(1, 0), at: qy) { return false }
        if x > maxX && !realEdge(i, SIMD2(-1, 0), at: qy) { return false }
        if y < minY && !realEdge(i, SIMD2(0, 1), at: qx) { return false }
        if y > maxY && !realEdge(i, SIMD2(0, -1), at: qx) { return false }
        var start = SIMD2(qx, qy)
        if let c = from, c.x.isFinite && c.y.isFinite && c.x >= minX && c.x <= maxX && c.y >= minY && c.y <= maxY {
            start = c
        }
        let end = SIMD2(x, y)
        let t: Double = Terrain.touch
        for (j, o) in terrain.rects.enumerated() where j != i {
            if Flowers.segment(start, end, touchesMinX: Double(o.minX) - t, minY: Double(o.minY) - t,
                               maxX: Double(o.maxX) + t, maxY: Double(o.maxY) + t) { return false }
        }
        return true
    }

    /// Whether the segment a → b touches the closed box (Liang–Barsky).
    static func segment(_ a: SIMD2<Double>, _ b: SIMD2<Double>, touchesMinX minX: Double, minY: Double,
                        maxX: Double, maxY: Double) -> Bool {
        var t0 = 0.0, t1 = 1.0
        func clip(_ p: Double, _ q: Double) -> Bool {
            if p == 0 { return q >= 0 }
            let t: Double = q / p
            if p < 0 {
                if t > t1 { return false }
                t0 = max(t0, t)
            } else {
                if t < t0 { return false }
                t1 = min(t1, t)
            }
            return true
        }
        let dx: Double = b.x - a.x
        let dy: Double = b.y - a.y
        return clip(-dx, a.x - minX) && clip(dx, maxX - a.x) && clip(-dy, a.y - minY) && clip(dy, maxY - a.y) && t0 <= t1
    }

    /// Whether screen `i`'s side facing away from the inward `normal` is a real edge at `v` along it.
    private func realEdge(_ i: Int, _ normal: SIMD2<Double>, at v: Double) -> Bool {
        for e in terrain.edges where e.rect == i && e.normal == normal {
            let lo: Double = normal.x != 0 ? min(e.a.y, e.b.y) : min(e.a.x, e.b.x)
            let hi: Double = normal.x != 0 ? max(e.a.y, e.b.y) : max(e.a.x, e.b.x)
            if v >= lo && v <= hi { return true }
        }
        return false
    }

    public func mayStand(_ x: Double, _ y: Double) -> Bool {
        terrain.rects.indices.contains { mayStand(x, y, screen: $0) }
    }

    private func screen(at x: Double, _ y: Double) -> Int? {
        terrain.rects.firstIndex { Double($0.minX) <= x && x <= Double($0.maxX) && Double($0.minY) <= y && y <= Double($0.maxY) }
    }

    /// Patches around the flowers already there, screen by screen, then all sorted small first. Per screen
    /// `round(area / (190000 · S²) · 0.85)` patches (1…4000), each centre the best of 10 for distance from the others,
    /// 20 · S in from the edges; blooms within the patch's spread, up to 14 tries each, never overlapping.
    public func plant(rng: MeadowRandom) {
        patches = 0
        var centres: [SIMD2<Double>] = []
        let margin: Double = 20 * unit
        for (ri, r) in terrain.rects.enumerated() {
            let rx = Double(r.minX), ry = Double(r.minY), W = Double(r.width), H = Double(r.height)
            guard W.isFinite && H.isFinite && rx.isFinite && ry.isFinite && W > 0 && H > 0 && (rx + W).isFinite && (ry + H).isFinite
            else { continue }
            let perArea: Double = W * H / (190_000 * unit * unit) * 0.85
            let count = Int(min(4000, max(1, MeadowMath.round(perArea))))
            for _ in 0..<count {
                var best = SIMD2<Double>(rx + W / 2, ry + H / 2)
                var bestD = -1.0
                for _ in 0..<10 {
                    let x: Double = rx + rng.range(margin, W - margin)
                    let y: Double = ry + rng.range(margin, H - margin)
                    var d = 1e9
                    for c in centres {
                        let ex: Double = c.x - x
                        let ey: Double = c.y - y
                        d = min(d, (ex * ex + ey * ey).squareRoot())
                    }
                    if d > bestD { bestD = d; best = SIMD2(x, y) }
                }
                centres.append(best)
                patches += 1
                let kind = pickKind(rng)
                let K = kind.spec
                let n = rng.int(K.perPatch.lowerBound, K.perPatch.upperBound)
                let spread: Double = K.r * unit * MeadowTuning.flowerSize * (1.6 + 0.5 * Double(n))
                for _ in 0..<n {
                    for _ in 0..<14 {
                        let a = rng.range(0, TAU)
                        let rr: Double = spread * rng.unit().squareRoot()
                        let x: Double = best.x + cos(a) * rr
                        let y: Double = best.y + sin(a) * rr
                        if !mayStand(x, y, screen: ri, from: best) { continue }
                        var cand = make(kind, x: x, y: y, grown: true, rng: rng)
                        cand.screen = ri
                        cand.rootX = best.x
                        cand.rootY = best.y
                        if !overlapsAny(cand) { all.append(cand); break }
                        keep(cand)
                    }
                }
            }
        }
        let order = all.indices.sorted { all[$0].radius < all[$1].radius || (all[$0].radius == all[$1].radius && $0 < $1) }
        all = order.map { all[$0] }
        plantedOpen = all.reduce(0) { $0 + (!$1.clicked && !$1.fading ? 1 : 0) }
        all.reserveCapacity(most)
        spareLeaves.reserveCapacity(most)
        spareFlorets.reserveCapacity(most)
        // Storage for every flower clicks can add before the next planting.
        let extra = most - plantedOpen
        while spareLeaves.count < extra {
            var a: [FlowerLeaf] = []
            a.reserveCapacity(Flowers.leafRoom)
            spareLeaves.append(a)
        }
        while spareFlorets.count < extra {
            var a: [Floret] = []
            a.reserveCapacity(9)
            spareFlorets.append(a)
        }
    }

    public private(set) var plantedOpen = 0

    /// The most flowers there can be until the next planting: planted, 30 clicked open, 32 fading.
    public var most: Int { plantedOpen + 30 + 32 + 1 }

    /// How far any flower can reach from its centre now (pt), for the painter's recordings.
    public var reachBound: Double {
        var longest = 0.0
        for k in FlowerKind.allCases {
            let K = k.spec
            let R: Double = K.r * unit * MeadowTuning.flowerSize * 1.18
            var leaf: Double = 1.15
            switch K.rosette {
            case let .ring(_, _, _, length, _, _): leaf = max(leaf, Flowers.top(length))
            case let .cross(main, _, extra):
                for l in main { leaf = max(leaf, Flowers.top(l.length)) }
                for l in extra { leaf = max(leaf, Flowers.top(l.length)) }
            }
            longest = max(longest, R * leaf)
        }
        for f in all { longest = max(longest, f.reach - 2 * cw) }
        return longest + 2 * cw
    }

    private static func top(_ p: MeadowTuning.Pick) -> Double {
        switch p {
        case .fixed(let v): return v
        case .between(let a, let b): return max(a, b)
        }
    }

    private func overlapsAny(_ f: Flower) -> Bool {
        for o in all {
            let dx: Double = o.x - f.x
            let dy: Double = o.y - f.y
            if (dx * dx + dy * dy).squareRoot() < (o.radius + f.radius) * 1.05 { return true }
        }
        return false
    }

    /// Keeps `f`'s storage, only into room made at planting, so this never allocates.
    private func keep(_ f: Flower) {
        if f.leaves.capacity > 0 && spareLeaves.count < spareLeaves.capacity { spareLeaves.append(f.leaves) }
        if f.florets.capacity > 0 && spareFlorets.count < spareFlorets.capacity { spareFlorets.append(f.florets) }
    }

    /// Removes the flowers `gone` picks, in order, keeping their storage.
    private func remove(where gone: (Flower) -> Bool) {
        var n = 0
        for i in all.indices {
            if gone(all[i]) { keep(all[i]); continue }
            if n != i { all.swapAt(n, i) }
            n += 1
        }
        all.removeLast(all.count - n)
    }

    /// One step: lift, fade, growth, the visited dim and each head's spring in the wind at its centre.
    public func step(_ dt: Double = OceanClock.step) {
        guard dt == OceanClock.step else { return }
        var gone = false
        let liftK: Double = min(1, dt * 1.6)
        let dragSize: Double = 30 * unit
        for i in all.indices {
            let fed: Double = all[i].feeding ? 1 : 0
            all[i].lift += (fed - all[i].lift) * liftK
            if all[i].fading {
                all[i].fade -= dt / 2
                if all[i].fade <= 0 { gone = true }
            }
            if all[i].age < 1 { all[i].age = min(1, all[i].age + dt / 2.2) }
            if all[i].dimT > 0 { all[i].dimT = max(0, all[i].dimT - dt) }
            let air = breeze.sample(all[i].x, all[i].y)
            let w: Double = TAU * all[i].f0
            let k: Double = 0.0035 * (1 + 0.6 * (all[i].radius / dragSize))
            let fx: Double = air.x * air.speed * k
            let fy: Double = air.y * air.speed * k
            let ax: Double = fx - w * w * all[i].ox - 2 * 0.12 * w * all[i].vx
            let ay: Double = fy - w * w * all[i].oy - 2 * 0.12 * w * all[i].vy
            all[i].vx += ax * dt
            all[i].vy += ay * dt
            all[i].ox += all[i].vx * dt
            all[i].oy += all[i].vy * dt
            let lim: Double = 0.45 * all[i].radius
            let m: Double = (all[i].ox * all[i].ox + all[i].oy * all[i].oy).squareRoot()
            if m > lim {
                all[i].ox *= lim / m
                all[i].oy *= lim / m
            }
            if !(all[i].ox.isFinite && all[i].oy.isFinite && all[i].vx.isFinite && all[i].vy.isFinite) {
                all[i].ox = 0; all[i].oy = 0; all[i].vx = 0; all[i].vy = 0
            }
        }
        if gone { remove { $0.fading && $0.fade <= 0 } }
    }

    /// A butterfly's nod: an impulse to the head along (dx, dy), `0.12 R · size · 2π f0 · k` (landing 1, take-off 0.5).
    public func nod(id: Int, dx: Double, dy: Double, size: Double, k: Double) {
        guard let i = index(of: id), dx.isFinite, dy.isFinite, size.isFinite, k.isFinite else { return }
        let v: Double = 0.12 * all[i].radius * size * TAU * all[i].f0 * k
        all[i].vx += dx * v
        all[i].vy += dy * v
    }

    /// A butterfly fed and left: the disc dims for 20–40 s.
    public func visited(id: Int, rng: MeadowRandom) {
        guard let i = index(of: id) else { return }
        all[i].dimMax = rng.range(20, 40)
        all[i].dimT = all[i].dimMax
    }

    public func setBusy(id: Int, by butterfly: Int) {
        if let i = index(of: id) { all[i].busy = butterfly }
    }

    public func setFeeding(id: Int, _ on: Bool) {
        if let i = index(of: id) { all[i].feeding = on }
    }

    public func showOnly(_ list: [Flower]) { all = list }

    public func updateFeeding(_ fed: (Int) -> Bool) {
        for i in all.indices { all[i].feeding = fed(all[i].id) }
    }

    /// On or near a bloom (from its swaying head), touch the nearest; on open ground, a new bloom where it has room,
    /// else touch the bloom in the way whose edge is nearest; then the click limit. Draws from the input stream.
    @discardableResult
    public func click(x: Double, y: Double, rng: MeadowRandom) -> FlowerClick {
        guard x.isFinite && y.isFinite && terrain.contains(SIMD2(x, y)) else { return .ignored }
        var hit = -1
        var hd = 1e9
        for i in all.indices where !all[i].fading {
            let f = all[i]
            let ex: Double = f.x + f.ox - x
            let ey: Double = f.y + f.oy - y
            let d: Double = (ex * ex + ey * ey).squareRoot()
            let rr: Double = max(f.radius * f.grow, 0.35 * f.radius) + 0.5 * cw
            if d < rr && d / rr < hd { hd = d / rr; hit = i }
        }
        if hit >= 0 { return touch(index: hit, x: x, y: y, rng: rng) }
        let kind = pickKind(rng)
        var f = make(kind, x: x, y: y, grown: false, rng: rng)
        f.screen = screen(at: x, y) ?? 0
        var block = -1
        var bd = 1e9
        for i in all.indices where !all[i].fading {
            let o = all[i]
            let ex: Double = o.x - x
            let ey: Double = o.y - y
            let d: Double = (ex * ex + ey * ey).squareRoot()
            let need: Double = (o.radius + f.radius) * 1.05
            if d - need < 0 && abs(d - o.radius) < bd { bd = abs(d - o.radius); block = i }
        }
        if block >= 0 {
            keep(f)
            return touch(index: block, x: x, y: y, rng: rng)
        }
        all.append(f)
        for _ in 0..<16 {
            let a = rng.range(0, TAU)
            let v: Double = rng.range(20, 70) * unit
            let life = rng.range(1.2, 2.2)
            addSpark(PollenSpark(x: x, y: y, vx: cos(a) * v, vy: sin(a) * v, life: life, max: 2.2))
        }
        limitClicked()
        capFading()
        return .bloomed(id: f.id, sparks: 16)
    }

    /// The head nods away from the click (less if already swung far), a puff of pollen (8, or 3 within 0.5 s of the
    /// last touch), and a butterfly feeding on it takes off. The port counts a touch at time 0 (the sketch's `||`
    /// doesn't).
    private func touch(index i: Int, x: Double, y: Double, rng: MeadowRandom) -> FlowerClick {
        let hx: Double = all[i].x + all[i].ox
        let hy: Double = all[i].y + all[i].oy
        var dx: Double = hx - x
        var dy: Double = hy - y
        let d: Double = (dx * dx + dy * dy).squareRoot()
        if d < 0.15 * all[i].radius {
            let a = rng.range(0, TAU)
            dx = cos(a)
            dy = sin(a)
        } else {
            dx /= d
            dy /= d
        }
        let swung: Double = (all[i].ox * all[i].ox + all[i].oy * all[i].oy).squareRoot()
        let room: Double = clamp(1 - swung / (0.45 * all[i].radius), 0.2, 1)
        let v: Double = 0.25 * all[i].radius * TAU * all[i].f0 * room
        all[i].vx += dx * v
        all[i].vy += dy * v
        let now = breeze.time
        let n = now - all[i].touchedAt < 0.5 ? 3 : 8
        all[i].touchedAt = now
        let R = all[i].radius
        let push: Double = 20 * unit
        for _ in 0..<n {
            let a = rng.range(0, TAU)
            let v: Double = rng.range(15, 45) * unit
            let r: Double = rng.range(0, 0.3) * R
            let life = rng.range(0.7, 1.4)
            let sx: Double = cos(a) * v + dx * push
            let sy: Double = sin(a) * v + dy * push
            addSpark(PollenSpark(x: hx + cos(a) * r, y: hy + sin(a) * r, vx: sx, vy: sy, life: life, max: 1.4))
        }
        let id = all[i].id
        onTouched?(id, x, y)
        return .touched(id: id, sparks: n)
    }

    private func addSpark(_ s: PollenSpark) {
        if sparks.count < 256 { sparks.append(s) }
    }

    /// The sparks since the last call, for the world's dust.
    public func takeSparks(_ into: (PollenSpark) -> Void) {
        for s in sparks { into(s) }
        sparks.removeAll(keepingCapacity: true)
    }

    public var clickedOpen: Int { all.reduce(0) { $0 + ($1.clicked && !$1.fading ? 1 : 0) } }

    /// Past 12 clicked flowers open, the oldest close and fade.
    public func limitClicked() {
        var open = clickedOpen
        while open > MeadowTuning.clickLimit {
            var oldest = -1
            for i in all.indices where all[i].clicked && !all[i].fading {
                if oldest < 0 || all[i].id < all[oldest].id { oldest = i }
            }
            guard oldest >= 0 else { break }
            close(index: oldest)
            open -= 1
        }
    }

    public var fadingCount: Int { all.reduce(0) { $0 + ($1.fading ? 1 : 0) } }

    /// The port's cap: past 32 fading, the most faded goes at once (the oldest of equals).
    func capFading() {
        var n = fadingCount
        while n > 32 {
            var k = -1
            for i in all.indices where all[i].fading {
                if k < 0 || all[i].fade < all[k].fade || (all[i].fade == all[k].fade && all[i].id < all[k].id) { k = i }
            }
            guard k >= 0 else { break }
            keep(all[k])
            all.remove(at: k)
            n -= 1
        }
    }

    private func close(index i: Int) {
        all[i].fading = true
        all[i].fade = 1
        let id = all[i].id
        onClosing?(id)
        if let j = index(of: id) { all[j].busy = 0 }
    }

    /// The screens or the cell changed. A flower the change leaves off the screens closes and fades (a clicked one off
    /// them, a planted one that stood on a screen and no longer does, any that may no longer stand where it is). A
    /// screen moved or resized by more than 80 pt, screens coming or going, or a new cell size replant the meadow.
    public func relayout(terrain new: Terrain, cell: CGSize, rng: MeadowRandom) {
        let old = terrain
        let oldCell = cw
        terrain = new
        self.cell = cell
        breeze.layout(terrain: new, cell: cell)
        var big = old.rects.count != new.rects.count || cw != oldCell
        if !big {
            for (a, b) in zip(old.rects, new.rects) {
                let dw: Double = abs(Double(a.width - b.width))
                let dh: Double = abs(Double(a.height - b.height))
                let dx: Double = abs(Double(a.minX - b.minX))
                let dy: Double = abs(Double(a.minY - b.minY))
                if dw > 80 || dh > 80 || dx > 80 || dy > 80 { big = true; break }
            }
        }
        let count = terrain.rects.count
        for i in all.indices where !all[i].fading {
            let f = all[i]
            let p = SIMD2(f.x, f.y)
            let onNow = terrain.contains(p)
            let displaced = old.contains(p) && !onNow
            let k = screen(at: f.x, f.y) ?? f.screen
            let stands = k >= 0 && k < count ? mayStand(f.x, f.y, screen: k, from: SIMD2(f.rootX, f.rootY)) : mayStand(f.x, f.y)
            if displaced || (f.clicked && !onNow) || (!f.clicked && !stands) { close(index: i) }
        }
        for i in all.indices {
            if let k = screen(at: all[i].x, all[i].y) { all[i].screen = k }
        }
        if big { replant(fresh: false, rng: rng) }
        capFading()
    }

    /// Keeps the clicked flowers still on the meadow (none when `fresh`) at the current size, the newer of two now
    /// overlapping closing; plants the rest. The port keeps every fading flower until its fade ends.
    public func replant(fresh: Bool, rng: MeadowRandom) {
        if fresh {
            remove { _ in true }
        } else {
            remove { f in !(f.fading || (f.clicked && terrain.contains(SIMD2(f.x, f.y)))) }
        }
        for i in all.indices { resize(index: i) }
        var mine: [Int] = all.indices.filter { !all[$0].fading }
        mine.sort { all[$0].id < all[$1].id }
        if mine.count > 1 {
            for a in 1..<mine.count {
                let fi = all[mine[a]]
                for b in 0..<a {
                    let o = all[mine[b]]
                    if o.fading { continue }
                    let dx: Double = o.x - fi.x
                    let dy: Double = o.y - fi.y
                    if (dx * dx + dy * dy).squareRoot() < (o.radius + fi.radius) * 1.05 {
                        close(index: mine[a])
                        break
                    }
                }
            }
        }
        plant(rng: rng)
        limitClicked()
        capFading()
        onReplanted?()
    }

    /// A clicked flower follows the cell, scaled from the size it was made at.
    private func resize(index i: Int) {
        let now: Double = MeadowTuning.flowerSize * unit
        let k: Double = now / all[i].sizeK
        guard k.isFinite && k > 0 && abs(k - 1) >= 1e-9 else { return }
        all[i].radius *= k
        for j in all[i].leaves.indices {
            all[i].leaves[j].length *= k
            all[i].leaves[j].width *= k
        }
        for j in all[i].florets.indices {
            all[i].florets[j].x *= k
            all[i].florets[j].y *= k
            all[i].florets[j].size *= k
        }
        all[i].sizeK = now
        all[i].reach = reach(of: all[i])
    }
}
