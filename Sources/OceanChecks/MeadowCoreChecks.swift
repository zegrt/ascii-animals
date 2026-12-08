import CoreGraphics
import Foundation
import OceanKit
import simd

// The Meadow's air and flowers: one coarse replay of the sketch's own fixture (Tools/meadow-sketch), then what can
// hurt: clicks and their cap, blooms on their own screens, relayout, bad input and allocation per step.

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
    check("meadowClicksTouchOrBloom", meadowClicksTouchOrBloom)
    check("meadowClicksBounded", meadowClicksBounded)
    check("meadowBloomsStandOnTheirScreen", meadowBloomsStandOnTheirScreen)
    check("meadowRelayoutFadesFlowersOff", meadowRelayoutFadesFlowersOff)
    check("meadowAirFiniteOnBadInput", meadowAirFiniteOnBadInput)
    check("meadowAirStepAllocatesNothing", meadowAirStepAllocatesNothing)
}

/// The sketch's `air-flowers` fixture (format 2, at the director's sliders): its pointer trace fed as the sketch's
/// handlers take it, one `OceanClock.step` a tick; at each sample the air and every flower are where the eye would
/// see the sketch's. The tolerances are what the eye can see on a 13 pt cell: the air within 1 pt/s (the breeze alone
/// is about 40), a flower's place and head within 0.5 pt (a 26th of a cell), its age within 0.01 s.
private let replayAir: Double = 1, replayPlace: Double = 0.5, replayAge: Double = 0.01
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
                try expect(worstAir <= replayAir, "tick \(t): air at (\(x), \(y)) \(got) vs \(want)")
            }
            let rows = s["flowers"] as? [[String: Any]] ?? []
            try expect(rows.count == rig.flowers.all.count, "tick \(t): \(rig.flowers.all.count) flowers vs \(rows.count)")
            for (row, f) in zip(rows, rig.flowers.all) {
                guard let head = finite(row["head"], 2) else { throw CheckFailure(detail: "tick \(t): a broken flower row \(row)") }
                try expect(f.id == int(row["id"]) && f.kind.name == row["kind"] as? String, "tick \(t): flower \(f.id) vs \(row)")
                let place: [Double] = [f.x - num(row["x"]), f.y - num(row["y"]), f.radius - num(row["r"])]
                try expect(place.allSatisfy { abs($0) <= replayPlace } && abs(f.age - num(row["age"])) <= replayAge,
                           "tick \(t): flower \(f.id) off by \(place), age \(f.age) vs \(num(row["age"]))")
                worstHead = max(worstHead, abs(f.ox - head[0]), abs(f.oy - head[1]))
                try expect(worstHead <= replayPlace, "tick \(t): flower \(f.id) head (\(f.ox), \(f.oy)) vs \(head)")
            }
        }
        if t == 1800 { break }
        while ev < trace.count && int(trace[ev]["tick"]) == t { send(trace[ev]); ev += 1 }
        rig.step()
    }
    try expect(ev == trace.count, "replayed \(ev) of \(trace.count) events")
    print(String(format: "  air-flowers: %d events; worst air %.1e pt/s, worst head %.1e pt", ev, worstAir, worstHead))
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

/// Clicks on one open spot bloom once, then touch that bloom (by id, with the click's place), never stacking; the
/// head stays on its stem; a click off the meadow is ignored.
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
}

/// At most 12 clicked blooms open, the oldest closing first and gone within 3 s; 2,000 clicks with no step between
/// keep at most 32 fading, so never more than 44 clicked flowers.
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
    rig.step(180)
    try expect(rig.flowers.flower(id: last) == nil, "the last closed bloom is still there after 3 s")

    let w = Rig(.single(width: 1440, height: 900), seed: 12, plant: false)
    var bursts = 0
    for k in 0..<2000 {
        let x: Double = 160 + 280 * Double(k % 5), y: Double = 150 + 300 * Double((k / 5) % 3)
        if case .bloomed = w.flowers.click(x: x, y: y, rng: MeadowRandom(Int32(k))) { bursts += 1 }
        try expect(w.flowers.fadingCount <= 32 && w.flowers.all.count <= 12 + 32,
                   "after \(k + 1) clicks: \(w.flowers.fadingCount) fading, \(w.flowers.all.count) in all")
    }
    w.step(150)
    try expect(bursts == 2000 && w.flowers.fadingCount == 0 && w.flowers.clickedOpen == 12, "\(bursts) bloomed, then \(w.flowers.fadingCount) fading")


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
/// edge, with and without a replant); a replant stands on its screens.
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
    let two = Terrain(rects: [CGRect(x: 0, y: 0, width: 1000, height: 700), CGRect(x: 1000, y: 200, width: 900, height: 600)])
    c.flowers.relayout(terrain: two, cell: CGSize(width: 12, height: 17), rng: c.input)
    for f in c.flowers.all where !f.fading { if let why = misplaced(f, two) { throw CheckFailure(detail: "after the replant flower \(f.id) \(why)") } }
}

/// NaN, infinities and huge numbers into every air and flower entry point, broken terrains and cells, wild pointer
/// input at every pace: the air and the flowers stay finite and the grid bounded.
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
    let b = Breeze(terrain: .single(width: 1600, height: 1000), cell: CGSize(width: 13, height: 19))
    func calm() -> Bool {
        for r in 0..<b.rows { for c in 0..<b.columns { let v: SIMD2<Double> = b.stirSample(c, r); if !(abs(v.x) <= 260 && abs(v.y) <= 260) { return false } } }
        return true
    }
    let rng = MeadowRandom(99)
    let paces: [Double] = [1, 0.05, 1.5, 0, -1, .nan, .infinity, 1e300]
    let wild: [Double] = [.nan, .infinity, -.infinity, 1e300, 1e12, Double.greatestFiniteMagnitude]
    for k in 0..<600 {
        let r = rng.unit()
        if r < 0.1 { b.pointerLeft() } else if r < 0.3 { b.pointerMoved(x: wild[k % wild.count], y: rng.unit() * 1000) }
        else { b.pointerMoved(x: rng.unit() * 2400 - 400, y: rng.unit() * 1600 - 300) }
        b.step(tick, speed: paces[k % paces.count])
        if k % 20 == 0 { try expect(calm() && b.sample(800, 500).speed.isFinite, "step \(k): the stir ran wild") }
    }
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
