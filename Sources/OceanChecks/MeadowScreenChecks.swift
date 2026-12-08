import CoreGraphics
import Foundation
@_spi(Checks) import OceanKit
import simd

// The Meadow on several screens: no butterfly enters or crosses a gap between screens, a relayout keeps everyone on
// a screen, every screen starts with butterflies, flowers outlive their world, and each screen's recordings stay
// bounded. The geometry here is the check's own, independent of the world's.

private let tick: Double = 1.0 / 60.0
private let cell13 = CGSize(width: 13, height: 19)
private func pair(_ x: Double, _ y: Double) -> Terrain {
    Terrain(rects: [CGRect(x: 0, y: 0, width: 1440, height: 900), CGRect(x: x, y: y, width: 1440, height: 900)])
}
private let one = Terrain.single(width: 1440, height: 900)
private let touching = pair(1440, 0)
/// One point apart, the right screen 2 pt lower; 40 pt apart; 320 pt apart and 2 pt lower; a 40 pt gap that is the
/// single line y = 900 at the corner.
private let hairline = pair(1441, 2), wideGap = pair(1480, 0), farGap = pair(1760, 2), cornerPair = pair(1480, 900)
private let desk = Terrain(rects: [CGRect(x: 0, y: 0, width: 2560, height: 1440), CGRect(x: 375, y: 1440, width: 1800, height: 1169)])
private let threeApart = Terrain(rects: [CGRect(x: 0, y: 0, width: 1440, height: 900), CGRect(x: 1480, y: 0, width: 1440, height: 900),
                                         CGRect(x: 2960, y: 0, width: 1440, height: 900)])

func meadowScreenChecks() {
    check("meadowGapGeometry", meadowGapGeometry)
    check("meadowGapsNeverEntered", meadowGapsNeverEntered)
    check("meadowRelayoutKeepsEveryoneOn", meadowRelayoutKeepsEveryoneOn)
    check("meadowEveryScreenStartsWithButterflies", meadowEveryScreenStartsWithButterflies)
    check("meadowFlowersOutliveTheirWorldAgain", meadowFlowersOutliveTheirWorldAgain)
    check("meadowRecordingsBoundedPerScreen", meadowRecordingsBoundedPerScreen)
}

private func inside(_ r: CGRect, _ x: Double, _ y: Double) -> Bool {
    x >= Double(r.minX) && x <= Double(r.maxX) && y >= Double(r.minY) && y <= Double(r.maxY)
}
private func on(_ t: Terrain, _ x: Double, _ y: Double) -> Bool { t.rects.contains { inside($0, x, y) } }

/// Off every screen, with a screen on each side of it, level with it.
private func inGap(_ t: Terrain, _ x: Double, _ y: Double) -> Bool {
    if on(t, x, y) { return false }
    var l = false, r = false, a = false, b = false
    for s in t.rects {
        if y >= Double(s.minY) && y <= Double(s.maxY) { l = l || Double(s.maxX) <= x; r = r || Double(s.minX) >= x }
        if x >= Double(s.minX) && x <= Double(s.maxX) { a = a || Double(s.maxY) <= y; b = b || Double(s.minY) >= y }
    }
    return (l && r) || (a && b)
}

/// Whether the segment passes through a gap, sampled every 0.05 pt (the gaps here are 1 pt or wider), or meets the
/// corner pair's line gap.
private func crossesGap(_ t: Terrain, _ ax: Double, _ ay: Double, _ bx: Double, _ by: Double) -> Bool {
    if t == cornerPair && (ay - 900) * (by - 900) <= 0 && ay != by {
        let x: Double = ax + (bx - ax) * (900 - ay) / (by - ay)
        if x > 1440 && x < 1480 { return true }
    }
    let n = max(2, Int((hypot(bx - ax, by - ay) / 0.05).rounded(.up)))
    return (0...n).contains { (i: Int) -> Bool in inGap(t, ax + (bx - ax) * Double(i) / Double(n), ay + (by - ay) * Double(i) / Double(n)) }
}

private func spanOf(_ w: MeadowWorld, _ b: Butterfly) -> Double { b.sp.span * 13 * w.breeze.unit * b.size * 0.6 }

/// Steps `w` for `seconds`; no butterfly may be in a gap or step through one.
private func watchGaps(_ w: MeadowWorld, _ t: Terrain, seconds: Double, _ what: String) throws {
    var last: [Int: (Double, Double)] = [:]
    for b in w.flies { last[b.id] = (b.x, b.y) }
    for s in 0..<Int(seconds * 60) {
        w.step(tick)
        for b in w.flies {
            let (px, py) = last[b.id] ?? (b.x, b.y)
            try expect(!inGap(t, b.x, b.y) && !crossesGap(t, px, py, b.x, b.y), "\(what): butterfly \(b.id) through a gap to (\(b.x), \(b.y)), step \(s)")
            last[b.id] = (b.x, b.y)
        }
    }
}

/// Steps one butterfly `n` times; none may go through the gap.
private func probeSteps(_ w: MeadowWorld, _ b: Butterfly, _ t: Terrain, _ n: Int, _ what: String) throws {
    for s in 0..<n {
        let (px, py) = (b.x, b.y)
        w.stepFly(b, OceanClock.step)
        try expect(!crossesGap(t, px, py, b.x, b.y), "\(what): step \(s) from (\(px), \(py)) through the gap to (\(b.x), \(b.y))")
    }
}

/// A way across a one-point gap is closed and a step across it seen; at an exact corner the zero-height gap still
/// counts; flight steps at the gap, a landed pull and an approach toward a bloom across it never go through.
private func meadowGapGeometry() throws {
    let w = MeadowWorld(terrain: hairline, cell: cell13, seed: 3)
    try expect(!w.wayOpen(840, 400, 2040, 400) && w.segmentEntersGap(1439.5, 400, 1444.63, 400), "the one-point gap is open")
    try expect(w.wayOpen(840, 400, 1400, 600) && !w.segmentEntersGap(840, 400, 1400, 600), "a way on one screen is refused")
    guard let b = w.flies.first else { throw CheckFailure(detail: "no butterflies") }
    for vx in [300.0, 600.0, 1200.0] { w.probeFly(b, x: 1439.5, y: 400, vx: vx, vy: 0); try probeSteps(w, b, hairline, 30, "flight at \(vx)") }
    let f = w.flowers.make(.daisy, x: 1442.5, y: 400, grown: true, rng: MeadowRandom(7))
    w.flowers.showOnly([f])
    w.probeLand(b, x: 1439.0, y: 400, onFlower: f.id)
    try probeSteps(w, b, hairline, 120, "a landed pull")
    w.probeApproach(b, x: 1439.0, y: 401, flower: f.id)
    try probeSteps(w, b, hairline, 120, "an approach")

    let c = MeadowWorld(terrain: cornerPair, cell: cell13, seed: 3)
    try expect(c.inGap(1460, 900) && c.segmentEntersGap(1460, 899, 1459.999, 901.773) && c.segmentEntersGap(1450, 890, 1470, 910),
               "the corner gap is not seen")
    try expect(!c.segmentEntersGap(1400, 890, 1430, 899) && !c.segmentEntersGap(1500, 1000, 1500, 901), "a step on a screen enters the corner gap")
    guard let cb = c.flies.first else { throw CheckFailure(detail: "no butterflies") }
    let starts: [(Double, Double, Double, Double)] = [(1460, 899, -0.06, 166.38), (1460, 899, 0, 120), (1450, 898.5, 60, 200), (1470, 899.5, -90, 300)]
    for (x, y, vx, vy) in starts { c.probeFly(cb, x: x, y: y, vx: vx, vy: vy); try probeSteps(c, cb, cornerPair, 20, "the corner from (\(x), \(y))") }
}

/// Ten minutes on the hairline pair and on a 160 pt gap, every step: nobody in or through a gap, flowers off it, both
/// screens visited; six to twelve on a 320 pt gap: newcomers wait off the screens and come in without crossing;
/// a departure beside a 40 pt gap leaves the desk within two minutes without entering it; and on the desk (touching,
/// offset) butterflies really cross between the screens.
private func meadowGapsNeverEntered() throws {
    try watchGaps(MeadowWorld(terrain: hairline, cell: cell13, seed: 3), hairline, seconds: 600, "hairline pair")
    let gapped = Terrain(rects: [CGRect(x: 0, y: 0, width: 1440, height: 900), CGRect(x: 1600, y: 100, width: 1440, height: 900)])
    let g = MeadowWorld(terrain: gapped, cell: cell13, seed: 11)
    var sides = Set<Bool>()
    for _ in 0..<20 {
        try watchGaps(g, gapped, seconds: 30, "160 pt gap")
        for b in g.flies where on(gapped, b.x, b.y) { sides.insert(b.x > 1500) }
    }
    try expect(sides.count == 2 && g.flowers.all.allSatisfy { !inGap(gapped, $0.x, $0.y) }, "a screen stayed empty, or a flower in the gap")

    var three = MeadowTuning.director
    three.count = 3
    let w = MeadowWorld(terrain: farGap, cell: cell13, tuning: three, seed: 1)
    w.tuning.count = 7
    w.syncFlies()
    for b in w.flies where b.wait > 0 || b.entering { try expect(!inGap(farGap, b.x, b.y) && !on(farGap, b.x, b.y), "newcomer \(b.id) at (\(b.x), \(b.y))") }
    try watchGaps(w, farGap, seconds: 60, "count 6 → 12")
    try expect(w.flies.count == 12, "count \(w.flies.count)")
    for seed: Int32 in [1, 2, 3] {
        let d = MeadowWorld(terrain: wideGap, cell: cell13, seed: seed)
        guard let b = d.flies.first else { throw CheckFailure(detail: "no butterflies") }
        d.probeFly(b, x: 1439, y: 450, vx: 1, vy: 0)
        d.sendAway(b)
        var last = (b.x, b.y)
        for s in 0..<(120 * 60) where d.flies.contains(where: { $0 === b }) {
            d.step(tick)
            try expect(!crossesGap(wideGap, last.0, last.1, b.x, b.y), "seed \(seed): the departure went through the gap at step \(s)")
            last = (b.x, b.y)
        }
        try expect(!d.flies.contains { $0 === b }, "seed \(seed): the departure is still on the desk after two minutes")
    }
    let dw = MeadowWorld(terrain: desk, cell: cell13, seed: 3)
    var side: [Int: Bool] = [:], crossings = 0
    for _ in 0..<(5 * 3600) {
        dw.step(tick)
        for b in dw.flies where on(desk, b.x, b.y) && b.y != 1440 {
            if let was = side[b.id], was != (b.y > 1440) { crossings += 1 }
            side[b.id] = b.y > 1440
        }
    }
    try expect(crossings >= 3, "only \(crossings) crossings between the desk's screens in five minutes")
}

/// Many layouts in a row (one screen, touching, offset, gaps of 1, 40 and 320 pt) with count changes between: right
/// after each, nobody is in a gap, everyone who was on a screen (or landed) is on one, flyers are within a quarter
/// span, newcomers wait just past a real edge, and the count settles; a flyer (also a departing one) one point onto
/// an unplugged screen lands on the one left; an approach whose way now crosses a gap is given up.
private func meadowRelayoutKeepsEveryoneOn() throws {
    let layouts: [Terrain] = [desk, one, wideGap, hairline, touching, farGap, desk, one]
    let m = MeadowWorld(terrain: desk, cell: cell13, seed: 21)
    var now = desk
    for round in 0..<48 {
        for _ in 0..<(37 + round * 11) { m.step(tick) }
        if round == 20 || round == 34 { m.tuning.count = round == 20 ? 12 : 5; m.syncFlies() }
        let next = layouts[round % layouts.count]
        var was: [Int: Bool] = [:]
        for b in m.flies { was[b.id] = on(now, b.x, b.y) }
        m.layout(terrain: next, cell: cell13)
        now = next
        for b in m.flies {
            let out: Double = next.signedOutside(SIMD2(b.x, b.y))
            try expect(!inGap(next, b.x, b.y) && b.x.isFinite && b.y.isFinite, "round \(round): butterfly \(b.id) at (\(b.x), \(b.y))")
            if b.leaving { continue }
            if b.wait > 0 || b.entering {
                let reach: Double = b.sp.span * 13 * m.breeze.unit * b.size * m.depthScale(b.z) * 0.575 + 26 + 20 * m.breeze.unit
                try expect(out <= reach + 1e-6, "round \(round): newcomer \(b.id) waits \(out) pt off the screens")
            } else if was[b.id] == true || b.landed {
                try expect(on(next, b.x, b.y) || b.state == .cursor, "round \(round): butterfly \(b.id) left the screens")
            } else {
                try expect(out <= 0.25 * spanOf(m, b) + 1e-6, "round \(round): butterfly \(b.id) \(out) pt off the screens")
            }
        }
        if round % 8 == 7 {
            try watchGaps(m, next, seconds: 60, "round \(round)")
            let want: Int = meadowWanted(next, round >= 34 ? 5 : round >= 20 ? 12 : 7)
            try expect(m.flies.filter { !$0.leaving }.count == want, "round \(round): \(m.flies.filter { !$0.leaving }.count) staying, want \(want)")
        }
    }
    let cases: [(Int32, Bool)] = [(2, false), (3, true), (4, true)]
    for (seed, leaving) in cases {
        let w = MeadowWorld(terrain: one, cell: cell13, seed: seed)
        w.layout(terrain: touching, cell: cell13)
        guard let b = w.flies.first else { throw CheckFailure(detail: "no butterflies") }
        w.probeFly(b, x: 1441, y: 450, vx: 100, vy: 0)
        if leaving { w.sendAway(b) }
        w.layout(terrain: one, cell: cell13)
        try expect(on(one, b.x, b.y), "seed \(seed): after the unplug the flyer (leaving \(leaving)) is at (\(b.x), \(b.y))")

        let a = MeadowWorld(terrain: touching, cell: cell13, seed: seed)
        guard let ab = a.flies.first else { throw CheckFailure(detail: "no butterflies") }
        let f = a.flowers.make(.daisy, x: 1500, y: 450, grown: true, rng: MeadowRandom(7))
        a.flowers.showOnly([f])
        a.probeApproach(ab, x: 1300, y: 450, flower: f.id)
        try expect(ab.state == .approach && ab.flower == f.id, "seed \(seed): the probe did not start the approach")
        a.layout(terrain: wideGap, cell: cell13)
        try expect(a.flowers.index(of: f.id) != nil && ab.x < 1440, "seed \(seed): the case changed (bloom gone or flyer moved)")
        try expect(!(ab.state == .approach && ab.flower == f.id), "seed \(seed): still approaching the bloom across the gap")
    }
}

/// On screens no butterfly can fly between, every screen starts with butterflies (seeds 0…399 on the hairline pair,
/// 0…99 elsewhere); with fewer butterflies than screens, none gets two while one is empty.
private func meadowEveryScreenStartsWithButterflies() throws {
    func perScreen(_ w: MeadowWorld, _ t: Terrain) -> [Int] {
        var n = [Int](repeating: 0, count: t.rects.count)
        for b in w.flies { if let i = t.rects.firstIndex(where: { inside($0, b.x, b.y) }) { n[i] += 1 } }
        return n
    }
    let layouts: [(Terrain, Int32)] = [(hairline, 400), (wideGap, 100), (threeApart, 100)]
    for (t, seeds) in layouts {
        for seed: Int32 in 0..<seeds {
            let w = MeadowWorld(terrain: t, cell: cell13, seed: seed)
            let n = perScreen(w, t)
            try expect(!n.contains(0) && n.reduce(0, +) == w.flies.count, "\(t.rects.count) screens, seed \(seed): per screen \(n)")
        }
    }
    for seed: Int32 in 0..<50 {
        let n = perScreen(MeadowWorld(terrain: threeApart, cell: cell13, seed: seed, countLimit: 2), threeApart)
        try expect(n.max() == 1 && n.reduce(0, +) == 2, "three apart, count 2, seed \(seed): per screen \(n)")
    }
}

/// `Flowers` kept past its world: a replant, touches, clicks over the limit and a relayout don't crash.
private func meadowFlowersOutliveTheirWorldAgain() throws {
    let f = MeadowWorld(terrain: one, cell: cell13, seed: 4).flowers
    let rng = MeadowRandom(1)
    f.replant(fresh: false, rng: rng)
    if let first = f.all.first { _ = f.click(x: first.x, y: first.y, rng: rng) }
    for k in 0..<40 { _ = f.click(x: 30 + Double(k % 8) * 170, y: 40 + Double(k / 8) * 170, rng: rng) }
    f.relayout(terrain: touching, cell: cell13, rng: rng)
    f.step()
    try expect(!f.all.isEmpty, "the orphaned flowers are gone")
}

/// Two screens painted in turn while clicks bloom and fade on both: each screen records no more flowers than are
/// alive, and once the clicks stop neither keeps recordings of flowers that have gone.
private func meadowRecordingsBoundedPerScreen() throws {
    let w = MeadowWorld(terrain: touching, cell: cell13, seed: 30)
    let painter = MeadowPainter()
    let theme: ThemeParams = ThemeParams.make(Settings.defaults, systemIsDark: true, accent: .zero)
    let grids: [(CGRect, GridSpec)] = touching.rects.map { ($0, GridSpec.make(viewportSize: $0.size, cell: cell13)) }
    let canvases: [CellCanvas] = grids.map { CellCanvas(cols: $0.1.cols, rows: $0.1.rows) }
    var spots: [SIMD2<Double>] = []
    for x in stride(from: 60.0, to: 2820, by: 37) {
        for y in stride(from: 60.0, to: 840, by: 41) {
            let p = SIMD2(x, y)
            if w.flowers.all.allSatisfy({ hypot($0.x - x, $0.y - y) >= 90 }) && spots.allSatisfy({ simd_distance($0, p) >= 90 }) { spots.append(p) }
        }
    }
    try expect(spots.count >= 8, "too few open spots")
    for f in 0..<4000 {
        if f < 3000 && f % 3 == 0 { let p = spots[(f / 3 * 7) % spots.count]; w.pointerDown(x: p.x, y: p.y) }
        w.step(tick)
        for (k, (r, g)) in grids.enumerated() { canvases[k].clear(); painter.paint(w, viewport: r, grid: g, theme: theme, into: canvases[k]) }
        for (k, p) in painter.probeFlowerCaches(w).enumerated() {
            try expect(p.cached <= w.flowers.all.count + p.stale && p.stale <= 12 + 32, "frame \(f), screen \(k): \(p.cached) cached, \(p.stale) gone")
        }
    }
    for (k, p) in painter.probeFlowerCaches(w).enumerated() { try expect(p.stale == 0, "screen \(k) keeps \(p.stale) recordings of gone flowers") }
}
