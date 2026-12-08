import CoreGraphics
import Foundation
import OceanKit
import simd

// The Meadow's world and painter: only what can hurt. Finite and near the screens over a long run, bad input and
// bad screens, nothing allocated per frame, the pointer, one called at a time, and the CPU budget against Web.

private let tick: Double = 1.0 / 60.0
private let cell13 = CGSize(width: 13, height: 19)
/// The owner's desk: a 2560 x 1440 monitor above the 1800 x 1169 laptop, offset 375 pt (as `bench --desk`).
private let desk = Terrain(rects: [CGRect(x: 0, y: 0, width: 2560, height: 1440), CGRect(x: 375, y: 1440, width: 1800, height: 1169)])
private let laptop = Terrain.single(width: 1440, height: 900)
private let wideGap = Terrain(rects: [CGRect(x: 0, y: 0, width: 1440, height: 900), CGRect(x: 1480, y: 0, width: 1440, height: 900)])
private let dark: ThemeParams = ThemeParams.make(Settings.defaults, systemIsDark: true, accent: .zero)
private let paperCalm: ThemeParams = {
    var s = Settings.defaults
    s.appearance = .light
    s.calm = true
    return ThemeParams.make(s, systemIsDark: true, accent: .zero)
}()

func meadowFlightChecks() {
    check("meadowLongRunNearTheScreens", meadowLongRunNearTheScreens)
    check("meadowWorldSurvivesBadInput", meadowWorldSurvivesBadInput)
    check("meadowFramesAllocateNothing", meadowFramesAllocateNothing)
    check("meadowPointerLandingRules", meadowPointerLandingRules)
    check("meadowClicksCallOneButterfly", meadowClicksCallOneButterfly)
    check("meadowCostsNoMoreThanWeb", meadowCostsNoMoreThanWeb)
}

/// The span the flight's distances use (the sketch's `spanRef`).
private func spanRef(_ w: MeadowWorld, _ b: Butterfly) -> Double { b.sp.span * 13 * w.breeze.unit * b.size * 0.6 }

/// The butterflies a world on `t` holds at `count`: each screen's by area, at most 12 in all.
func meadowWanted(_ t: Terrain, _ count: Int = 7) -> Int {
    min(12, t.rects.reduce(0) { $0 + MeadowTuning.areaCount(count, width: Double($1.width), height: Double($1.height)) })
}

private func finite(_ w: MeadowWorld) -> Bool {
    for b in w.flies {
        let v: [Double] = [b.x, b.y, b.z, b.heading, b.stroke, b.vx, b.vy, b.bank, b.phase]
        if !v.allSatisfy({ $0.isFinite }) || b.z < 0 || b.z > 1 { return false }
    }
    return w.flowers.all.allSatisfy { $0.ox.isFinite && $0.oy.isFinite } && w.dust.allSatisfy { $0.x.isFinite && $0.y.isFinite }
}

private typealias Screen = (rect: CGRect, grid: GridSpec, canvas: CellCanvas)

private func screens(_ t: Terrain, _ cell: CGSize) -> [Screen] {
    t.rects.map { r in
        let g = GridSpec.make(viewportSize: r.size, cell: cell)
        return (r, g, CellCanvas(cols: g.cols, rows: g.rows))
    }
}

private func paint(_ p: MeadowPainter, _ w: MeadowWorld, _ vs: [Screen], _ theme: ThemeParams) {
    for v in vs { v.canvas.clear(); p.paint(w, viewport: v.rect, grid: v.grid, theme: theme, into: v.canvas) }
}

/// 30 minutes on the desk and 5 on the Settings preview's 340 x 150: everyone finite, height in 0…1, the count kept,
/// painted in dark and on paper; nobody ever more than 4 spans off the desk (a take-off's escape boost carries one past
/// the quarter span the sketch steers back at), nor 3 off the preview at the end, and the preview draws something.
private func meadowLongRunNearTheScreens() throws {
    let preview = Terrain.single(width: 340, height: 150)
    let runs: [(Terrain, CGSize, Int32, Int, Double)] = [(desk, cell13, 9, 30, 4), (preview, GridSpec.cell(forWidth: 340), 4, 5, 3)]
    for (t, cell, seed, minutes, bound) in runs {
        let w = MeadowWorld(terrain: t, cell: cell, seed: seed)
        let painter = MeadowPainter()
        let vs = screens(t, cell)
        var worst = 0.0
        for s in 1...(minutes * 3600) {
            w.step(tick)
            if s % 600 == 0 {
                try expect(finite(w) && w.flies.count == meadowWanted(t), "\(t.rects.count) screens: count \(w.flies.count) or not finite at \(s / 60) s")
                paint(painter, w, vs, s % 1200 == 0 ? dark : paperCalm)
            }
            if s % 10 == 0 && (t == desk || s == minutes * 3600) {
                for b in w.flies where b.wait <= 0 && !b.leaving { worst = max(worst, t.signedOutside(SIMD2(b.x, b.y)) / spanRef(w, b)) }
            }
        }
        try expect(worst < bound, "a butterfly went \(worst) spans off \(t.rects)")
        let drawn: Int = vs.reduce(0) { n, v in n + v.canvas.glyph.filter { $0 != CellCanvas.noGlyph }.count }
        try expect(drawn > 0, "nothing drawn on \(t.rects)")
    }
}

/// NaN and huge numbers into every entry point; empty, zero, thin, 1e-10 pt, overflowing and far-off screens and
/// broken cells, with the count raised: nothing traps or goes non-finite, the butterflies hold still on no usable
/// screen, and the meadow comes back on a good one.
private func meadowWorldSurvivesBadInput() throws {
    let w = MeadowWorld(terrain: laptop, cell: cell13, seed: 3)
    for v in [Double.nan, .infinity, -.infinity, 1e300, -1e300] {
        w.pointerMoved(x: v, y: 400); w.pointerMoved(x: 400, y: v); w.pointerDown(x: v, y: v)
        w.step(tick); w.pointerLeft(); w.step(.nan); w.step(1)
    }
    for _ in 0..<600 { w.step(tick) }
    try expect(finite(w), "not finite after bad pointer input")
    let tiny = Terrain(rects: [CGRect(x: 0, y: 0, width: 1e-10, height: 1e-10), CGRect(x: 10, y: 10, width: 1e-10, height: 1e-10)])
    let layouts: [(Terrain, CGSize)] = [
        (Terrain(rects: []), cell13), (.single(width: 0, height: 0), cell13), (.single(width: 1, height: 5000), cell13),
        (laptop, CGSize(width: 0, height: 0)), (laptop, CGSize(width: Double.nan, height: 19)), (tiny, cell13),
        (Terrain(rects: [CGRect(x: 1.5e308, y: 0, width: 1e308, height: 900)]), cell13),
        (Terrain(rects: [CGRect(x: -2e7, y: 0, width: 1440, height: 900)]), cell13), (laptop, cell13),
    ]
    let painter = MeadowPainter()
    for (t, c) in layouts {
        w.layout(terrain: t, cell: c)
        w.tuning.count = 12
        w.syncFlies()
        for _ in 0..<120 { w.step(tick) }
        try expect(finite(w), "not finite on \(t.rects) cell \(c)")
        if let r = t.rects.first, r.width >= 1, r.height >= 1, abs(r.minX) < 1e7, r.maxX < 1e7, c.width.isFinite, c.width > 0 {
            let g = GridSpec.make(viewportSize: r.size, cell: c)
            painter.paint(w, viewport: r, grid: g, theme: dark, into: CellCanvas(cols: g.cols, rows: g.rows))
        }
    }
    try expect(w.flies.count == 12 && !w.flowers.all.isEmpty, "the meadow did not come back: \(w.flies.count) butterflies")
    let empty = MeadowWorld(terrain: Terrain(rects: []), cell: cell13, seed: 1)
    for _ in 0..<60 { empty.step(tick) }
    try expect(empty.flies.isEmpty && finite(empty), "an empty terrain made butterflies")
}

/// Open spots on `t`: grid points at least `room` from every flower and each other.
private func openSpots(_ w: MeadowWorld, _ t: Terrain, room: Double) -> [SIMD2<Double>] {
    var out: [SIMD2<Double>] = []
    for r in t.rects {
        for x in stride(from: Double(r.minX) + 60, to: Double(r.maxX) - 60, by: 37) {
            for y in stride(from: Double(r.minY) + 60, to: Double(r.maxY) - 60, by: 41) {
                let p = SIMD2(x, y)
                if w.flowers.all.allSatisfy({ hypot($0.x - x, $0.y - y) >= room }) && out.allSatisfy({ simd_distance($0, p) >= room }) {
                    out.append(p)
                }
            }
        }
    }
    return out
}

/// Once warm, on the desk: a frame (steps and both screens painted, the pointer moving, in dark and on paper with
/// Calm, after a warm-up with clicks), and the steps while newcomers arrive and leavers go after a count change
/// allocate nothing. A click itself may allocate (a new flower and its recording).
private func meadowFramesAllocateNothing() throws {
    var three = MeadowTuning.director
    three.count = 3
    let w = MeadowWorld(terrain: desk, cell: cell13, tuning: three, seed: 5)
    let painter = MeadowPainter()
    let vs = screens(desk, cell13)
    let spots = openSpots(w, desk, room: 90)
    guard spots.count >= 8 else { throw CheckFailure(detail: "too few open spots") }
    var f = 0
    func frame(_ theme: ThemeParams, click: Bool = false) {
        if click { w.pointerDown(x: spots[(f * 7) % spots.count].x, y: spots[(f * 7) % spots.count].y) }
        for k in 0..<4 {
            let t = Double(f * 4 + k) * tick
            w.pointerMoved(x: 1200 + 300 * cos(t), y: 700 + 200 * sin(t))
            w.step(tick)
        }
        paint(painter, w, vs, theme)
        f += 1
    }
    var counts: [String: Int] = [:]
    for theme in [dark, paperCalm] {
        for i in 0..<1500 { frame(theme, click: i % 20 == 0) }
        guard let n = allocations({ for _ in 0..<300 { frame(theme) } }) else { print("  (allocator not watchable here: skipped)"); return }
        counts[theme.light ? "paper frames" : "dark frames"] = n
    }
    w.tuning.count = 7
    w.syncFlies()
    counts["arrivals"] = allocations({ for _ in 0..<1200 { w.step(tick) } }) ?? 0
    try expect(w.flies.filter { !$0.leaving && !$0.entering && $0.wait <= 0 }.count == 12, "the newcomers did not arrive in 20 s")
    w.tuning.count = 3
    w.syncFlies()
    counts["departures"] = allocations({ for _ in 0..<1200 { w.step(tick) } }) ?? 0
    let bad = counts.filter { $0.value > 0 }
    try expect(bad.isEmpty, "allocations once warm: \(bad)")
}

private func stepUntil(_ w: MeadowWorld, seconds: Double, _ done: () -> Bool) -> Bool {
    for _ in 0..<Int(seconds * 60) { w.step(tick); if done() { return true } }
    return false
}

private func answering(_ w: MeadowWorld) -> Bool { w.flies.contains { $0.goal == .cursor || $0.state == .cursor } }
private func perched(_ w: MeadowWorld) -> Butterfly? { w.flies.first { $0.state == .cursor } }

/// A still pointer on a screen draws one to sit on it, its whole body on the screen even at a corner, and a move
/// sends it off; a pointer still in a gap or past a real edge is never answered; a move of under 2.5 pt off the
/// terrain ends an approach and sends off one perched.
private func meadowPointerLandingRules() throws {
    for (px, py) in [(720.0, 450.0), (6.0, 4.0), (1436.0, 897.0)] {
        let w = MeadowWorld(terrain: laptop, cell: cell13, seed: 8)
        for _ in 0..<120 { w.step(tick) }
        w.pointerMoved(x: px, y: py)
        guard stepUntil(w, seconds: 40, { perched(w) != nil }), let b = perched(w) else {
            throw CheckFailure(detail: "nobody landed on the pointer at (\(px), \(py)) in 40 s")
        }
        for _ in 0..<60 { w.step(tick) }
        let hh: Double = b.sp.span * 13 * w.breeze.unit * b.size * w.depthScale(b.z) * b.sp.aspect / 2
        for a in stride(from: -0.78 * hh, through: 0.4 * hh, by: hh / 8) {
            try expect(laptop.contains(SIMD2(b.x + cos(b.heading) * a, b.y + sin(b.heading) * a)), "the sitter's body leaves the screen at (\(px), \(py))")
        }
        try expect(b.state == .cursor, "the sitter left a still pointer")
        w.pointerMoved(x: px + 30, y: py)
        w.step(tick)
        try expect(b.state != .cursor, "a move did not send the sitter off")
    }
    let off: [(Terrain, Double, Double)] = [(wideGap, 1442, 430), (wideGap, 720, -6), (wideGap, 2930, 450), (laptop, -6, 450)]
    for (t, px, py) in off {
        for seed: Int32 in [5, 6] {
            let w = MeadowWorld(terrain: t, cell: cell13, seed: seed)
            w.pointerMoved(x: px, y: py)
            try expect(!stepUntil(w, seconds: 30, { answering(w) }), "seed \(seed): a pointer at (\(px), \(py)) off the screens is answered")
        }
    }
    let moves: [(Terrain, Double, Double, Double)] = [(wideGap, 1439.6, 430, 1441.5), (laptop, 1439.1, 450, 1441.0)]
    for (t, x0, y0, x1) in moves {
        var tested = 0
        for seed: Int32 in [5, 6, 7] {
            let a = MeadowWorld(terrain: t, cell: cell13, seed: seed)
            a.pointerMoved(x: x0, y: y0)
            if stepUntil(a, seconds: 40, { answering(a) && perched(a) == nil }) {
                a.pointerMoved(x: x1, y: y0)
                try expect(!answering(a) && !stepUntil(a, seconds: 10, { perched(a) != nil }), "seed \(seed): \(x1 - x0) pt off left the approach on")
                tested += 1
            }
            let p = MeadowWorld(terrain: t, cell: cell13, seed: seed)
            p.pointerMoved(x: x0, y: y0)
            if stepUntil(p, seconds: 60, { perched(p) != nil }) {
                p.pointerMoved(x: x1, y: y0)
                try expect(perched(p) == nil, "seed \(seed): \(x1 - x0) pt off left the sitter on")
                tested += 1
            }
        }
        try expect(tested >= 4, "only \(tested) approaches and perches to test at x \(x0)")
    }
}

/// Clicks on open ground bloom flowers; a fresh bloom calls at most one butterfly at a time.
private func meadowClicksCallOneButterfly() throws {
    let w = MeadowWorld(terrain: .single(width: 1728, height: 1117), cell: cell13, seed: 42)
    for _ in 0..<60 { w.step(tick) }
    let before = w.flowers.all.count
    var most = 0
    for k in 0..<60 {
        w.pointerDown(x: 100 + Double(k % 12) * 130, y: 120 + Double(k / 12) * 200)
        for _ in 0..<12 {
            w.step(tick)
            most = max(most, w.flies.filter { $0.called && $0.state == .approach }.count)
        }
    }
    try expect(w.flowers.all.count > before && w.flowers.clickedOpen <= 12 && finite(w), "\(w.flowers.clickedOpen) clicked open")
    try expect(most <= 1, "\(most) butterflies called at once")
}

/// On the desk the Meadow (steps and both screens painted, no GPU) costs no more than Web at 30 and 15 fps: this
/// thread's CPU time, measured in pairs back to back (order swapped each pair) at user-interactive QoS; the median of
/// the pairs' Meadow ÷ Web ratios is at most 1.
private func meadowCostsNoMoreThanWeb() throws {
    let cell = GridSpec.cell(forWidth: 2560)
    let qos = qos_class_self()
    pthread_set_qos_class_self_np(QOS_CLASS_USER_INTERACTIVE, 0)
    defer { pthread_set_qos_class_self_np(qos, 0) }
    func cost(_ kind: HabitatKind, fps: Int, seed: Int) -> Double {
        var s = Settings.defaults
        s.habitat = kind
        let sim = Habitats.make(s, seed: UInt64(seed)) as! CellPainter
        sim.layout(terrain: desk, cell: cell, settings: s)
        let vs = screens(desk, cell)
        func frame(_ steps: Int) {
            for _ in 0..<steps { sim.step(tick) }
            for v in vs { v.canvas.clear(); sim.paint(viewport: v.rect, grid: v.grid, theme: dark, into: v.canvas) }
        }
        for _ in 0..<300 { frame(2) }
        let t0 = clock_gettime_nsec_np(CLOCK_THREAD_CPUTIME_ID)
        for _ in 0..<(4 * fps) { frame(60 / fps) }
        return Double(clock_gettime_nsec_np(CLOCK_THREAD_CPUTIME_ID) - t0) / 4e6
    }
    for fps in [30, 15] {
        var ratios: [Double] = []
        for p in 0..<9 {
            let seed: Int = 1 + p % 3
            var web = 0.0, meadow = 0.0
            if p % 2 == 0 { web = cost(.web, fps: fps, seed: seed); meadow = cost(.meadow, fps: fps, seed: seed) }
            else { meadow = cost(.meadow, fps: fps, seed: seed); web = cost(.web, fps: fps, seed: seed) }
            ratios.append(meadow / max(web, 1e-9))
        }
        let ratio: Double = ratios.sorted()[4]
        print(String(format: "  %d fps: Meadow ÷ Web median %.2f over 9 pairs (%.2f–%.2f)", fps, ratio, ratios.min() ?? 0, ratios.max() ?? 0))
        try expect(ratio <= 1, String(format: "at %d fps the Meadow costs %.2f× Web", fps, ratio))
    }
}
