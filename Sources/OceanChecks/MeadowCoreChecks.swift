import CoreGraphics
import Foundation
import OceanKit
import simd

// The Meadow's air and flowers: one replay of the sketch's own fixture (Tools/meadow-sketch), then what can hurt:
// clicks and their bounds, blooms kept off gaps, relayout, bad input and allocation per step.

private let tick: Double = 1.0 / 60.0

/// The air and flowers on a terrain, with the meadow's two streams.
private struct Rig {
    let breeze: Breeze, flowers: Flowers, sim: MeadowRandom, input: MeadowRandom

    init(_ terrain: Terrain, cell: Double = 13, seed: Int32, plant: Bool = true) {
        let size = CGSize(width: cell, height: (cell * 1.45).rounded())
        breeze = Breeze(terrain: terrain, cell: size)
        flowers = Flowers(terrain: terrain, cell: size, breeze: breeze)
        let streams = MeadowRandom.pair(seed: seed)
        (sim, input) = (streams.sim, streams.input)
        if plant { flowers.plant(rng: sim) }
    }

    func step(_ n: Int = 1) { for _ in 0..<n { breeze.step(tick); flowers.step(tick) } }
}

/// A sketch fixture: the single copy in Tools/meadow-sketch/fixtures, found from this file's place in the repository,
/// so the checks load it from any working directory.
func meadowSketchFixtureURL(_ name: String) -> URL {
    URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("Tools/meadow-sketch/fixtures/\(name).json")
}

private func num(_ v: Any?) -> Double { (v as? NSNumber)?.doubleValue ?? .nan }

/// A whole JSON number, else -1, so a broken fixture fails a check instead of trapping.
private func int(_ v: Any?) -> Int {
    let d = num(v)
    return d.isFinite && d == d.rounded() && abs(d) < 1e15 ? Int(d) : -1
}

/// `n` finite JSON numbers, else nil.
private func finite(_ v: Any?, _ n: Int) -> [Double]? {
    guard let a = v as? [Any], a.count == n else { return nil }
    let d: [Double] = a.map { num($0) }
    return d.allSatisfy { $0.isFinite } ? d : nil
}

func meadowCoreChecks() {
    check("meadowSketchReplay", meadowSketchReplay)
    check("meadowSketchGeometry", meadowSketchGeometry)
    check("meadowHeadSpringEnvelope", meadowHeadSpringEnvelope)
    check("meadowGrowthLiftAndDim", meadowGrowthLiftAndDim)
    check("meadowClicksTouchOrBloom", meadowClicksTouchOrBloom)
    check("meadowClicksBounded", meadowClicksBounded)
    check("meadowBloomsStandOnTheirScreen", meadowBloomsStandOnTheirScreen)
    check("meadowRelayoutFadesFlowersOff", meadowRelayoutFadesFlowersOff)
    check("meadowAirFiniteOnBadInput", meadowAirFiniteOnBadInput)
    check("meadowAirStepAllocatesNothing", meadowAirStepAllocatesNothing)
    check("meadowAllocationCounterCountsThisThread", meadowAllocationCounterCountsThisThread)
}

/// The sketch's `air-flowers` fixture (format 2, at the director's sliders): its pointer trace fed as the sketch's
/// handlers take it, one `OceanClock.step` a tick; at each sample the air at its points and every flower agree.
private func meadowSketchReplay() throws {
    let url = meadowSketchFixtureURL("air-flowers")
    guard let data = try? Data(contentsOf: url), let d = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
        throw CheckFailure(detail: "can't read \(url.path)")
    }
    try expect(num(d["fixture"]) == 2 && d["scenario"] as? String == "air-flowers" && d["problems"] == nil,
               "not the sketch's air-flowers fixture, format 2")
    let settings = d["settings"] as? [String: Any] ?? [:]
    let director: [String: Double] = ["breeze": 1.7, "downwash": 1, "nod": 1, "density": 0.85, "flowerSize": 1.32,
                                      "leaves": 0.9, "clickLimit": 12, "timeScale": 1]
    for (k, v) in director { try expect(num(settings[k]) == v, "the fixture's \(k) is \(num(settings[k])), the meadow's \(v)") }
    let view = d["viewport"] as? [String: Any] ?? [:]
    let cell = view["cell"] as? [String: Any] ?? [:]
    let rig = Rig(.single(width: num(view["width"]), height: num(view["height"])), cell: num(cell["w"]),
                  seed: MeadowRandom.seed(num(d["seed"])))
    let trace = d["trace"] as? [[String: Any]] ?? [], samples = d["samples"] as? [[String: Any]] ?? []
    let ticks: [Int] = samples.map { int($0["tick"]) }
    let rows: [Int] = samples.map { ($0["wind"] as? [Any])?.count ?? 0 }
    try expect(ticks == [0, 1, 60, 600, 1800] && rows == [15, 15, 16, 16, 15] && trace.count == 295,
               "sample ticks \(ticks), wind rows \(rows), \(trace.count) events")
    var has = false, down = false, moved = 0.0, px = 0.0, py = 0.0
    func send(_ e: [String: Any]) {
        let x = num(e["x"]), y = num(e["y"])
        switch e["type"] as? String ?? "" {
        case "move":
            if has { moved += hypot(x - px, y - py) }
            (px, py, has) = (x, y, true)
            rig.breeze.pointerMoved(x: x, y: y)
        case "down": (down, moved) = (true, 0)
        case "up":
            if down && moved < 6 { _ = rig.flowers.click(x: x, y: y, rng: rig.input) }
            down = false
        case "leave":
            (down, has) = (false, false)
            rig.breeze.pointerLeft()
        default: break
        }
    }
    var worstAir = 0.0, worstHead = 0.0, ev = 0
    for t in 0...1800 {
        if let s = samples.first(where: { int($0["tick"]) == t }) {
            try expectClose(rig.breeze.time, num(s["t"]), tol: 1e-6, "tick \(t): the clock")
            for w in s["wind"] as? [[String: Any]] ?? [] {
                guard let p = finite([w["x"], w["y"]], 2), let all = finite(w["all"], 2), let landed = finite(w["landed"], 2),
                      let stir = finite(w["stir"], 2) else { throw CheckFailure(detail: "tick \(t): a broken wind row \(w)") }
                let (x, y) = (p[0], p[1])
                let a = rig.breeze.sample(x, y)
                let got: [Double] = [a.x, a.y, a.landedX, a.landedY, a.pointerX, a.pointerY]
                let want: [Double] = all + landed + stir
                for (g, v) in zip(got, want) { worstAir = max(worstAir, abs(g - v)) }
                try expect(worstAir <= 1e-3, "tick \(t): air at (\(x), \(y)) \(got) vs \(want)")
            }
            let rows = s["flowers"] as? [[String: Any]] ?? []
            try expect(rows.count == rig.flowers.all.count, "tick \(t): \(rig.flowers.all.count) flowers vs \(rows.count)")
            for (row, f) in zip(rows, rig.flowers.all) {
                guard let head = finite(row["head"], 2) else { throw CheckFailure(detail: "tick \(t): a broken flower row \(row)") }
                try expect(f.id == int(row["id"]) && f.kind.name == row["kind"] as? String, "tick \(t): flower \(f.id) vs \(row)")
                let place: [Double] = [f.x - num(row["x"]), f.y - num(row["y"]), f.radius - num(row["r"]), f.age - num(row["age"])]
                try expect(place.allSatisfy { abs($0) <= 1e-5 }, "tick \(t): flower \(f.id) off by \(place)")
                worstHead = max(worstHead, abs(f.ox - head[0]), abs(f.oy - head[1]))
                try expect(worstHead <= 1e-3, "tick \(t): flower \(f.id) head (\(f.ox), \(f.oy)) vs \(head)")
            }
        }
        if t == 1800 { break }
        while ev < trace.count && int(trace[ev]["tick"]) == t { send(trace[ev]); ev += 1 }
        rig.step()
    }
    try expect(ev == trace.count, "replayed \(ev) of \(trace.count) events")
    print(String(format: "  air-flowers: %d events; worst air %.1e pt/s, worst head %.1e pt", ev, worstAir, worstHead))
}

/// The m1 probe of the sketch (Tools/meadow-sketch/fixtures, its script beside it): the planted meadow and one flower
/// of each kind made by the sketch's own `makeFlower` on `mulberry32(777)`, every leaf and floret.
private func meadowSketchGeometry() throws {
    let url = meadowSketchFixtureURL("meadow-probe-1600x913")
    guard let data = try? Data(contentsOf: url), let d = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
        throw CheckFailure(detail: "can't read \(url.path)")
    }
    func near(_ a: Double, _ b: Any?) -> Bool { abs(a - num(b)) <= 1e-5 }
    func shape(_ f: Flower, _ leaves: Any?, _ florets: Any?, _ at: String) throws {
        let ls = leaves as? [[Any]] ?? [], fs = florets as? [[Any]] ?? []
        try expect(ls.count == f.leaves.count && fs.count == f.florets.count,
                   "\(at): \(f.leaves.count) leaves, \(f.florets.count) florets vs \(ls.count), \(fs.count)")
        for (v, l) in zip(ls, f.leaves) {
            let same: Bool = v.count == 4 && near(l.angle, v[0]) && near(l.length, v[1]) && near(l.width, v[2]) && l.kind == int(v[3])
            try expect(same, "\(at): leaf \(l) vs \(v)")
        }
        for (v, u) in zip(fs, f.florets) {
            let same: Bool = v.count == 5 && near(u.x, v[0]) && near(u.y, v[1]) && near(u.size, v[2]) && u.open == (num(v[3]) == 1)
                && near(u.turn, v[4])
            try expect(same, "\(at): floret \(u) vs \(v)")
        }
    }
    let rig = Rig(.single(width: 1600, height: 913), seed: 4242)
    let planted = d["planted"] as? [[Any]] ?? [], shapes = d["plantedGeometry"] as? [[Any]] ?? []
    try expect(planted.count == 14 && shapes.count == 14 && rig.flowers.all.count == 14,
               "planted \(rig.flowers.all.count) vs the sketch's \(planted.count) (\(shapes.count) shapes)")
    for (row, (g, f)) in zip(planted, zip(shapes, rig.flowers.all)) {
        let at = "planted \(f.id)"
        let same: Bool = row.count == 16 && g.count == 3 && int(row[0]) == f.id && int(g[0]) == f.id && row[1] as? String == f.kind.name
            && int(row[6]) == f.seed && int(row[7]) == f.petals
        try expect(same && near(f.x, row[2]) && near(f.y, row[3]) && near(f.radius, row[4]) && near(f.turn, row[5]) && near(f.f0, row[8]),
                   "\(at): \(row.prefix(9))")
        try shape(f, g[1], g[2], at)
    }
    let kinds = d["kinds"] as? [[Any]] ?? []
    try expect(kinds.count == FlowerKind.allCases.count, "\(kinds.count) kinds in the probe")
    let stream = MeadowRandom(777)
    for (row, kind) in zip(kinds, FlowerKind.allCases) {
        let f = rig.flowers.make(kind, x: 100, y: 100, grown: true, rng: stream)
        let same: Bool = row.count == 10 && row[1] as? String == kind.name && int(row[4]) == f.seed && int(row[5]) == f.petals
        try expect(same && near(f.radius, row[2]) && near(f.turn, row[3]) && near(f.f0, row[6]) && near(f.reach, row[7]),
                   "kind \(kind.name): R \(f.radius), reach \(f.reach) vs \(row.prefix(8))")
        try shape(f, row[8], row[9], "kind \(kind.name)")
    }
}

/// A nod rings a head at its f0 with ζ 0.12 (the breeze's own swing taken away: the same meadow, not nodded), and
/// the breeze and a stirring pointer never swing a head past 0.45 R.
private func meadowHeadSpringEnvelope() throws {
    let nodded = Rig(.single(width: 1600, height: 1000), seed: 21), still = Rig(.single(width: 1600, height: 1000), seed: 21)
    var worstF = 0.0, worstZ = 0.0
    for f in nodded.flowers.all.prefix(6) {
        nodded.flowers.nod(id: f.id, dx: 1, dy: 0, size: 1, k: 1)
        var xs: [Double] = []
        for _ in 0..<600 {
            nodded.step()
            still.step()
            xs.append((nodded.flowers.flower(id: f.id)?.ox ?? 0) - (still.flowers.flower(id: f.id)?.ox ?? 0))
        }
        // Upward zero crossings give the period; successive positive peaks the decay.
        var ups: [Double] = [], peaks: [Double] = []
        for i in 1..<(xs.count - 1) {
            if xs[i - 1] < 0 && xs[i] >= 0 { ups.append(Double(i - 1) - xs[i - 1] / (xs[i] - xs[i - 1])) }
            if xs[i] > xs[i - 1] && xs[i] >= xs[i + 1] && xs[i] > 0 { peaks.append(xs[i]) }
        }
        try expect(ups.count >= 4 && peaks.count >= 4, "flower \(f.id) doesn't ring")
        let freq: Double = 3 / ((ups[3] - ups[0]) * tick)
        let decrement: Double = log(peaks[0] / peaks[3]) / 3
        let zeta: Double = decrement / (4 * Double.pi * Double.pi + decrement * decrement).squareRoot()
        (worstF, worstZ) = (max(worstF, abs(freq / f.f0 - 1)), max(worstZ, abs(zeta - 0.12)))
        try expect(abs(freq / f.f0 - 1) < 0.05 && abs(zeta - 0.12) < 0.02, "\(f.kind.name) rings at \(freq) Hz (f0 \(f.f0)), ζ \(zeta)")
    }
    print(String(format: "  head spring: within %.1f %% of f0, ζ within %.3f of 0.12", worstF * 100, worstZ))
    let gale = Rig(.single(width: 1600, height: 1000), seed: 22)
    for k in 0..<3600 {
        let t: Double = Double(k) / 60
        gale.breeze.pointerMoved(x: 800 + 700 * sin(7 * t), y: 500 + 450 * cos(5 * t))
        gale.step()
        for f in gale.flowers.all where hypot(f.ox, f.oy) > 0.45 * f.radius + 1e-9 {
            throw CheckFailure(detail: "step \(k): \(f.kind.name) swung \(hypot(f.ox, f.oy) / f.radius) R")
        }
    }
}

/// A bloom overshoots to easeOutBack's peak and is grown in 2.2 s; a fed flower lifts at 1.6/s and settles back; a
/// visited one dims fully for 65 % of its 20–40 s, then eases back; a nod moves only its own head.
private func meadowGrowthLiftAndDim() throws {
    let rig = Rig(.single(width: 1600, height: 1000), seed: 81)
    let spot = openSpot(rig)
    guard case .bloomed(let id, _) = rig.flowers.click(x: spot.x, y: spot.y, rng: rig.input) else {
        throw CheckFailure(detail: "no bloom at \(spot)")
    }
    var peak = 0.0, steps = 0
    while (rig.flowers.flower(id: id)?.age ?? 1) < 1 && steps < 400 {
        rig.step()
        steps += 1
        peak = max(peak, rig.flowers.flower(id: id)?.grow ?? 0)
    }
    let u: Double = -2.8 / 7.2
    let top: Double = 1 + 2.4 * u * u * u + 1.4 * u * u
    try expect(abs(peak - top) < 0.002 && abs(Double(steps) - 132) <= 1 && rig.flowers.flower(id: id)?.grow == 1,
               "growth peaks at \(peak) (want \(top)), grown in \(steps) steps (want 132)")
    let target = rig.flowers.all[0].id
    func lift() -> Double { rig.flowers.flower(id: target)?.lift ?? -1 }
    rig.flowers.setFeeding(id: target, true)
    rig.step()
    try expect(abs(lift() - tick * 1.6) < 1e-12, "lift after one step \(lift())")
    rig.step(179)
    let want: Double = 1 - pow(1 - tick * 1.6, 180)
    try expect(abs(lift() - want) < 1e-9, "lift after 3 s \(lift()), want \(want)")
    rig.flowers.setFeeding(id: target, false)
    rig.step(300)
    try expect(lift() >= 0 && lift() < 0.001, "the lift stays up after the feeding: \(lift())")
    rig.flowers.visited(id: target, rng: rig.sim)
    guard let v = rig.flowers.flower(id: target) else { throw CheckFailure(detail: "visited flower gone") }
    try expect(v.dimMax >= 20 && v.dimMax <= 40 && v.dimT == v.dimMax && v.visitDim == 1, "visited: \(v.dimMax) s, dim \(v.visitDim)")
    var dims: [Double] = []
    for share in [0.6, 0.25, 0.2] {
        rig.step(Int(v.dimMax * share * 60))
        dims.append(rig.flowers.flower(id: target)?.visitDim ?? -1)
    }
    try expect(dims[0] == 1 && dims[1] > 0 && dims[1] < 1 && dims[2] == 0, "the dim at 60, 85 and 105 % of its time: \(dims)")
    let others = rig.flowers.all.filter { $0.id != target }.map { ($0.id, $0.vx) }
    rig.flowers.nod(id: target, dx: 1, dy: 0, size: 1, k: 1)
    try expect((rig.flowers.flower(id: target)?.vx ?? 0) > 0, "the nod didn't move its head")
    for (oid, vx) in others { try expect(rig.flowers.flower(id: oid)?.vx == vx, "a nod moved flower \(oid)") }
}

/// The open spot farthest from every bloom.
private func openSpot(_ rig: Rig) -> SIMD2<Double> {
    let b = rig.flowers.terrain.bounds
    var spot = SIMD2<Double>(0, 0), best = -1.0
    for y in stride(from: 60.0, to: Double(b.height) - 60, by: 20) {
        for x in stride(from: 60.0, to: Double(b.width) - 60, by: 20) {
            let d: Double = rig.flowers.all.reduce(1e9) { min($0, hypot($1.x - x, $1.y - y) - $1.radius) }
            if d > best { (best, spot) = (d, SIMD2(x, y)) }
        }
    }
    return spot
}

/// Clicks on one open spot bloom once, then touch that bloom (by id, with the click's place), never stacking; a
/// touch puffs 8 sparks, 3 within 0.5 s of the last; the head stays within 0.45 R; a click off the meadow is ignored.
private func meadowClicksTouchOrBloom() throws {
    let rig = Rig(.single(width: 1600, height: 1000), seed: 31)
    rig.step(30)
    let spot = openSpot(rig)
    var blooms: [Int] = [], touches = 0, told: [Int] = []
    rig.flowers.onTouched = { id, x, y in if x == spot.x && y == spot.y { told.append(id) } }
    for _ in 0..<30 {
        switch rig.flowers.click(x: spot.x, y: spot.y, rng: rig.input) {
        case .bloomed(let id, _): blooms.append(id)
        case .touched(let id, _): touches += 1; try expect(blooms == [id] && told.last == id, "touched \(id), bloomed \(blooms)")
        case .ignored: break
        }
        rig.step(6)
    }
    try expect(blooms.count == 1 && touches == 29 && told.count == 29, "30 clicks on one spot: \(blooms) bloomed, \(touches) touches")
    for f in rig.flowers.all { try expect(hypot(f.ox, f.oy) <= 0.45 * f.radius + 1e-9, "flower \(f.id)'s head swung too far") }
    try expect(rig.flowers.click(x: -50, y: 300, rng: rig.input) == .ignored, "a click off the meadow counted")
    let fresh = Rig(.single(width: 1600, height: 1000), seed: 31)
    let f0 = fresh.flowers.all[fresh.flowers.all.count - 1]
    let puffs: [FlowerClick] = [fresh.flowers.click(x: f0.x, y: f0.y, rng: fresh.input), fresh.flowers.click(x: f0.x, y: f0.y, rng: fresh.input)]
    fresh.step(31)
    let third = fresh.flowers.click(x: f0.x, y: f0.y, rng: fresh.input)
    try expect(puffs == [.touched(id: f0.id, sparks: 8), .touched(id: f0.id, sparks: 3)] && third == .touched(id: f0.id, sparks: 8),
               "puffs \(puffs), then \(third) after 0.52 s")
}

/// At most 12 clicked blooms open, the oldest closing first and fading over 2 s; 2,000 clicks with no step between
/// keep at most 32 fading and never pass `most`; 30 blooms in a step keep 256 of their 480 sparks, the stream as if
/// every one were taken.
private func meadowClicksBounded() throws {
    let rig = Rig(.single(width: 2560, height: 1440), seed: 41)
    var closed: [Int] = [], bloomed: [Int] = []
    rig.flowers.onClosing = { closed.append($0) }
    for y in stride(from: 120.0, to: 1400, by: 230) {
        for x in stride(from: 120.0, to: 2500, by: 230) {
            if case .bloomed(let id, _) = rig.flowers.click(x: x, y: y, rng: rig.input) { bloomed.append(id) }
            try expect(rig.flowers.clickedOpen <= 12, "\(rig.flowers.clickedOpen) clicked flowers open")
            rig.step()
        }
    }
    try expect(bloomed.count >= 16 && closed == Array(bloomed.prefix(bloomed.count - 12)), "closed \(closed) of \(bloomed)")
    let last = closed[closed.count - 1]
    let fade0: Double = rig.flowers.flower(id: last)?.fade ?? -1
    var steps = 0
    while rig.flowers.flower(id: last) != nil && steps < 400 { rig.step(); steps += 1 }
    try expect(abs(steps - Int((fade0 * 2 / tick).rounded(.up))) <= 1, "faded in \(steps) steps from \(fade0)")

    let w = Rig(.single(width: 1440, height: 900), seed: 12, plant: false)
    var bursts = 0
    for k in 0..<2000 {
        let x: Double = 160 + 280 * Double(k % 5), y: Double = 150 + 300 * Double((k / 5) % 3)
        if case .bloomed = w.flowers.click(x: x, y: y, rng: MeadowRandom(Int32(k))) { bursts += 1 }
        try expect(w.flowers.fadingCount <= 32 && w.flowers.all.count <= w.flowers.most,
                   "after \(k + 1) clicks: \(w.flowers.fadingCount) fading, \(w.flowers.all.count) of \(w.flowers.most)")
    }
    w.step(150)
    try expect(bursts == 2000 && w.flowers.fadingCount == 0 && w.flowers.clickedOpen == 12, "\(bursts) bloomed, then \(w.flowers.fadingCount) fading")

    func thirty(takingEach: Bool) throws -> (kept: Int, asked: Int, next: Double) {
        let r = Rig(.single(width: 2600, height: 1600), seed: 5, plant: false)
        var asked = 0, kept = 0
        for k in 0..<30 {
            guard case .bloomed(_, let n) = r.flowers.click(x: 150 + 260 * Double(k % 10), y: 200 + 400 * Double(k / 10), rng: r.input)
            else { throw CheckFailure(detail: "click \(k) didn't bloom") }
            asked += n
            if takingEach { r.flowers.takeSparks { _ in kept += 1 } }
        }
        if !takingEach { r.flowers.takeSparks { _ in kept += 1 } }
        return (kept, asked, r.input.unit())
    }
    let burst = try thirty(takingEach: false), taken = try thirty(takingEach: true)
    try expect(burst.asked == 480 && burst.kept == 256 && taken.kept == 480 && burst.next == taken.next,
               "sparks: \(burst), taken each click \(taken)")
}

/// Why flower `f` may not stand where it is on `t` (nil when it may): on its screen, or up to 10 pt past a real edge,
/// on no other screen, not in a gap, reached from its patch's centre on its screen without crossing another.
private func misplaced(_ f: Flower, _ t: Terrain) -> String? {
    guard f.screen >= 0 && f.screen < t.rects.count else { return "no screen \(f.screen)" }
    let r = t.rects[f.screen]
    func on(_ o: CGRect, _ p: SIMD2<Double>) -> Bool {
        Double(o.minX) <= p.x && p.x <= Double(o.maxX) && Double(o.minY) <= p.y && p.y <= Double(o.maxY)
    }
    let p = SIMD2(f.x, f.y), root = SIMD2(f.rootX, f.rootY)
    if on(r, p) { return nil }
    let past: Double = max(Double(r.minX) - f.x, f.x - Double(r.maxX), Double(r.minY) - f.y, f.y - Double(r.maxY))
    if past > 10 + 1e-9 { return "\(past) pt past its screen" }
    if t.contains(p) { return "on another screen" }
    if on(t.bounds, p) { return "in a gap" }
    let q = SIMD2(min(Double(r.maxX), max(Double(r.minX), f.x)), min(Double(r.maxY), max(Double(r.minY), f.y)))
    if !on(r, root) { return "its patch centre is off its screen" }
    for (j, o) in t.rects.enumerated() where j != f.screen {
        if on(o, q) { return "across the edge it shares with screen \(j)" }
        for k in 0...4000 where on(o, root + (p - root) * (Double(k) / 4000)) { return "reached across screen \(j)" }
    }
    return nil
}

/// On offset, gapped, stacked, corner-only and few-point-offset desks, every planted bloom stands on its own screen's
/// terms (some in the slack past a real edge), and the review's corner and seam cases are refused.
private func meadowBloomsStandOnTheirScreen() throws {
    let layouts: [[CGRect]] = [
        [CGRect(x: 0, y: 0, width: 1512, height: 982), CGRect(x: 1512, y: 0, width: 1920, height: 1080)],
        [CGRect(x: 0, y: 0, width: 1440, height: 900), CGRect(x: 1500, y: 100, width: 1280, height: 800)],
        [CGRect(x: 0, y: 0, width: 2560, height: 1440), CGRect(x: 375, y: 1440, width: 1800, height: 1169)],
        [CGRect(x: 0, y: 0, width: 1000, height: 700), CGRect(x: 1000, y: 0, width: 1000, height: 700)],
        [CGRect(x: 0, y: 100, width: 900, height: 600), CGRect(x: 900, y: 0, width: 1000, height: 800), CGRect(x: 1900, y: 200, width: 800, height: 500)],
        [CGRect(x: 0, y: 0, width: 800, height: 600), CGRect(x: 800, y: 600, width: 800, height: 600)],
        [CGRect(x: 0, y: 0, width: 1000, height: 700), CGRect(x: 1000, y: 2, width: 1000, height: 700)],
        [CGRect(x: 0, y: 0, width: 1000, height: 700), CGRect(x: 1000, y: -3, width: 1000, height: 700)],
        [CGRect(x: 0, y: 0, width: 1000, height: 700), CGRect(x: 4, y: 700, width: 1000, height: 700)],
    ]
    var past = 0
    for (li, rects) in layouts.enumerated() {
        for seed in Int32(1)...Int32(24) {
            for f in Rig(Terrain(rects: rects), seed: seed).flowers.all {
                if let why = misplaced(f, Terrain(rects: rects)) { throw CheckFailure(detail: "layout \(li) seed \(seed): flower \(f.id) \(why)") }
                if !rects[f.screen].contains(CGPoint(x: f.x, y: f.y)) { past += 1 }
            }
        }
    }
    try expect(past > 0, "no bloom stood in the slack past a real edge: the test proves nothing")
    // The re-check's seed on the offset seam: its patch at (943.43, 74.54) once put a bloom across the shared edge.
    let seeded = Rig(Terrain(rects: layouts[6]), seed: 7773).flowers
    try expect(seeded.all.contains { abs($0.rootX - 943.43) < 0.01 }, "seed 7773 no longer plants the seam's patch: untested")
    for f in seeded.all { if let why = misplaced(f, seeded.terrain) { throw CheckFailure(detail: "seed 7773: flower \(f.id) \(why)") } }
    let two = Rig(Terrain(rects: layouts[3]), seed: 1, plant: false).flowers
    let cases: [(Double, Double, Int, Bool)] = [(1005, -4, 0, false), (1005, 300, 0, false), (1005, 704, 0, false), (995, -4, 1, false),
                                                (500, -4, 0, true), (-5, -5, 0, true), (2005, 705, 1, true), (995, 705, 0, true)]
    for (x, y, i, ok) in cases { try expect(two.mayStand(x, y, screen: i) == ok, "(\(x), \(y)) on screen \(i): want \(ok)") }
    let seam = Rig(Terrain(rects: layouts[6]), seed: 1, plant: false).flowers
    try expect(!seam.mayStand(1004.84, -1.28, screen: 0, from: SIMD2(943.43, 74.54)) && seam.mayStand(1004, -4, screen: 0, from: SIMD2(1000, 0)),
               "the offset seam: reached across the shared edge, or refused straight out")
    let corner = Rig(Terrain(rects: layouts[5]), seed: 1, plant: false).flowers
    try expect(!corner.mayStand(805, 595, screen: 0) && !corner.mayStand(795, 605, screen: 1), "a bloom reached round a corner")
}

/// Flower `id` is closing now and is gone 2 s later.
private func expectFadesOut(_ rig: Rig, _ id: Int, _ closed: [Int], _ what: String) throws {
    let f = rig.flowers.flower(id: id)
    try expect(closed.contains(id) && f?.fading == true && (f?.fade ?? 0) > 0.99, "\(what): \(id) isn't closing")
    rig.step(121)
    try expect(rig.flowers.flower(id: id) == nil, "\(what): \(id) didn't go after 2 s")
}

/// A relayout closes what it leaves off the screens (a clicked bloom after a small resize; planted ones past a moved
/// edge, with and without a replant); a cell change resizes a clicked bloom and the air; a replant stands on its screens.
private func meadowRelayoutFadesFlowersOff() throws {
    let rig = Rig(.single(width: 1600, height: 1000), seed: 51)
    var closed: [Int] = []
    rig.flowers.onClosing = { closed.append($0) }
    let id: Int = stride(from: 1590.0, to: 1500, by: -10).lazy.compactMap { (x: Double) -> Int? in
        if case .bloomed(let i, _) = rig.flowers.click(x: x, y: 500, rng: rig.input) { return i }
        return nil
    }.first ?? 0
    let x: Double = rig.flowers.flower(id: id)?.x ?? 0
    rig.flowers.relayout(terrain: .single(width: x - 30, height: 1000), cell: CGSize(width: 13, height: 19), rng: rig.input)
    try expectFadesOut(rig, id, closed, "a clicked bloom after a small resize")
    for big in [false, true] {
        let r = Rig(.single(width: 1600, height: 913), seed: 4242)
        r.step(10)
        let planted = r.flowers.all.filter { !$0.clicked && (big ? $0.y > 300 && $0.y < 853 : $0.y > 0 && $0.y < 70) }
        guard let near = big ? planted.max(by: { $0.y < $1.y }) : planted.min(by: { $0.y < $1.y }) else {
            throw CheckFailure(detail: "no planted flower to move an edge past")
        }
        var shut: [Int] = [], replanted = 0
        r.flowers.onClosing = { shut.append($0) }
        r.flowers.onReplanted = { replanted += 1 }
        let edge = big ? CGRect(x: 0, y: 0, width: 1480, height: near.y - 40) : CGRect(x: 0, y: near.y + 5, width: 1600, height: 913 - near.y - 5)
        r.flowers.relayout(terrain: Terrain(rects: [edge]), cell: CGSize(width: 13, height: 19), rng: r.input)
        try expect(replanted == (big ? 1 : 0), "big \(big): replanted \(replanted) times")
        try expectFadesOut(r, near.id, shut, big ? "a planted bloom in a big resize" : "a planted bloom 5 pt off")
        for f in r.flowers.all where !f.fading { try expect(r.flowers.mayStand(f.x, f.y), "flower \(f.id) stands off the screen") }
    }
    let c = Rig(.single(width: 1600, height: 1000), seed: 52)
    var cid = 0
    for x in stride(from: 300.0, to: 1300, by: 50) where cid == 0 {
        if case .bloomed(let i, _) = c.flowers.click(x: x, y: 500, rng: c.input) { cid = i }
    }
    guard let r0 = c.flowers.flower(id: cid)?.radius else { throw CheckFailure(detail: "no bloom along y 500") }
    c.flowers.relayout(terrain: .single(width: 1600, height: 1000), cell: CGSize(width: 15, height: 22), rng: c.input)
    let k: Double = 15.0 / 13.0
    let f = c.flowers.flower(id: cid)
    try expect(abs((f?.radius ?? 0) - r0 * k) < 1e-9 && abs(c.breeze.unit - k) < 1e-12, "after 13 → 15: radius \(f?.radius ?? -1), unit \(c.breeze.unit)")
    let two = Terrain(rects: [CGRect(x: 0, y: 0, width: 1000, height: 700), CGRect(x: 1000, y: 200, width: 900, height: 600)])
    c.flowers.relayout(terrain: two, cell: CGSize(width: 12, height: 17), rng: c.input)
    for f in c.flowers.all where !f.fading { if let why = misplaced(f, two) { throw CheckFailure(detail: "after the replant flower \(f.id) \(why)") } }
}

/// NaN, infinities and huge numbers into every air and flower entry point, broken terrains and cells, wild pointer
/// input at every pace: the air and the flowers stay finite, the stir within ±260 pt/s (reached), the grid bounded,
/// and only the clock's tick steps.
private func meadowAirFiniteOnBadInput() throws {
    func finite(_ rig: Rig, _ at: String) throws {
        for f in rig.flowers.all { try expect(f.ox.isFinite && f.oy.isFinite && f.x.isFinite && f.radius.isFinite, "\(at): flower \(f.id)") }
        let big = Double.greatestFiniteMagnitude
        let points: [(Double, Double)] = [(0, 0), (700, 400), (1e9, 1e9), (big, -big), (1e300, 3)]
        for (x, y) in points {
            let a = rig.breeze.sample(x, y)
            try expect(a.x.isFinite && a.y.isFinite && a.speed.isFinite && a.gust.isFinite, "\(at): air at (\(x), \(y)) \(a)")
        }
        let u: Double = rig.breeze.unit
        try expect(rig.breeze.columns * rig.breeze.rows <= Breeze.maxSamples && u >= 2.0 / 13 - 1e-12 && u <= 100.0 / 13 + 1e-12,
                   "\(at): grid \(rig.breeze.columns) x \(rig.breeze.rows), unit \(u)")
    }
    let rig = Rig(.single(width: 1440, height: 900), seed: 61)
    for v in [Double.nan, .infinity, -.infinity, 1e300, -1e300] {
        rig.breeze.pointerMoved(x: v, y: 300); rig.breeze.pointerMoved(x: 300, y: v)
        rig.breeze.stir(v, 300, 50, 50); rig.breeze.stir(300, 300, v, 50)
        rig.breeze.wash(300, 300, v, 100); rig.breeze.wash(v, 300, 10, v)
        rig.breeze.downstroke(x: 300, y: 300, z: v, sinStroke: v, span: v, dt: tick)
        _ = rig.flowers.click(x: v, y: 200, rng: rig.input)
        if let f = rig.flowers.all.first { rig.flowers.nod(id: f.id, dx: v, dy: 1, size: 1, k: 1) }
        rig.breeze.step(v); rig.flowers.step(v)
        try expect(v.isFinite || rig.breeze.sample(v, v) == MeadowAir(), "air at a broken point")
        try finite(rig, "bad value \(v)")
    }
    let terrains: [Terrain] = [.single(width: 0, height: 0), Terrain(rects: []), .single(width: 1, height: 5000), .single(width: 1e6, height: 1e6)]
    for t in terrains {
        let cells: [Double] = [13, 0, -5, .nan, Double.leastNonzeroMagnitude, 1e300]
        for cell in cells {
            let r = Rig(t, cell: cell, seed: 62)
            r.breeze.pointerMoved(x: 10, y: 10); r.breeze.pointerMoved(x: 400, y: 300)
            _ = r.flowers.click(x: 5, y: 5, rng: r.input)
            r.step(3)
            try finite(r, "\(t.rects) at cell \(cell)")
        }
    }
    // Strokes at one place drive the stir to its clamp; then wild input at every pace keeps it there.
    let b = Breeze(terrain: .single(width: 1600, height: 1000), cell: CGSize(width: 13, height: 19))
    for _ in 0..<30 { b.pointerMoved(x: 825, y: 500); b.step(tick); b.pointerLeft(); b.pointerMoved(x: 800, y: 500) }
    func peak() -> Double {
        var m = 0.0
        for r in 0..<b.rows {
            for c in 0..<b.columns {
                let v: SIMD2<Double> = b.stirSample(c, r)
                m = v.x.isFinite && v.y.isFinite ? max(m, abs(v.x), abs(v.y)) : .infinity
                if !m.isFinite { return m }
            }
        }
        return m
    }
    try expect(peak() == 260, "repeated strokes reached \(peak()) pt/s, not the clamp of 260")
    let rng = MeadowRandom(99)
    let paces: [Double] = [1, 0.05, 1.5, 0, -1, .nan, .infinity, 1e300]
    let wild: [Double] = [.nan, .infinity, -.infinity, 1e300, 1e12, Double.greatestFiniteMagnitude]
    for k in 0..<600 {
        let r = rng.unit()
        if r < 0.1 { b.pointerLeft() } else if r < 0.3 { b.pointerMoved(x: wild[k % wild.count], y: rng.unit() * 1000) }
        else { b.pointerMoved(x: rng.unit() * 2400 - 400, y: rng.unit() * 1600 - 300) }
        b.step(tick, speed: paces[k % paces.count])
        if k % 20 == 0 { try expect(peak() <= 260 && b.sample(800, 500).speed.isFinite, "step \(k): stir \(peak())") }
    }
    // A step that isn't the tick is refused: the clock, the air and the heads unchanged.
    let (time, heads) = (rig.breeze.time, rig.flowers.all.map { SIMD2($0.ox, $0.oy) })
    for dt in [1.0 / 30, 0.1, 1e-300, tick + 1e-15, -tick] {
        rig.breeze.step(dt); rig.flowers.step(dt)
        rig.breeze.downstroke(x: 700, y: 300, z: 0, sinStroke: 1, span: 100, dt: dt)
    }
    try expect(rig.breeze.time == time && rig.flowers.all.map { SIMD2($0.ox, $0.oy) } == heads, "a step that isn't the tick was taken")
}

/// Once warm, the air and flowers step on two screens without allocating: the pointer moving at 30 Hz and every
/// seventh step, leaving and coming back (once within a step), wings washing and fluttering.
private func meadowAirStepAllocatesNothing() throws {
    let rig = Rig(Terrain(rects: [CGRect(x: 0, y: 0, width: 1512, height: 982), CGRect(x: 1512, y: 0, width: 2560, height: 1440)]), seed: 71)
    _ = rig.flowers.click(x: 700, y: 500, rng: rig.input)
    rig.step(120)
    func steps(_ from: Int) {
        for k in from..<(from + 600) {
            if k % 2 == 0 || k % 7 == 0 { rig.breeze.pointerMoved(x: 1500 + 900 * sin(Double(k) / 60), y: 600 + 400 * cos(1.7 * Double(k) / 60)) }
            if k % 120 == 60 { rig.breeze.pointerLeft() }
            if k % 120 == 90 { rig.breeze.pointerLeft(); rig.breeze.pointerMoved(x: 300, y: 300) }
            rig.breeze.downstroke(x: 1200, y: 500, z: 0.1, sinStroke: 0.8, span: 170, dt: tick)
            rig.breeze.flutter(x: 1300, y: 520, sinStroke: 0.8, span: 120, dt: tick)
            rig.step()
            _ = rig.breeze.sample(400, 300)
        }
    }
    steps(0)
    guard let n = allocations({ steps(600) }) else { print("  (allocator not watchable here: skipped the count)"); return }
    try expect(n == 0, "\(n) allocations in 600 warmed steps")
}

nonisolated(unsafe) private var churnSink: UnsafeMutableRawPointer?

/// The counter counts the calling thread only: another thread allocating all through the count adds nothing.
private func meadowAllocationCounterCountsThisThread() throws {
    let flags = UnsafeMutablePointer<Int>.allocate(capacity: 2)
    flags.initialize(repeating: 0, count: 2)
    defer { flags.deallocate() }
    let done = DispatchSemaphore(value: 0)
    Thread {
        while flags[0] == 0 {
            let p = UnsafeMutableRawPointer.allocate(byteCount: 96, alignment: 16)
            churnSink = p
            p.deallocate()
            flags[1] += 1
            usleep(50)
        }
        done.signal()
    }.start()
    while flags[1] < 10 { usleep(1000) }
    _ = allocationSites()
    let n = allocations({ usleep(100_000) })
    let elsewhere: Int = allocationsElsewhere()
    flags[0] = 1
    done.wait()
    guard let n else { print("  (allocator not watchable here: skipped the count)"); return }
    try expect(elsewhere > 0 && n == 0, "\(n) counted from another thread, \(elsewhere) seen there")
}
