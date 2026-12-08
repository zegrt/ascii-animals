import CoreGraphics
import Foundation
import OceanKit
import simd

// The pointer's stir and the butterflies' downwash where the sketch replay doesn't reach: the same stir at 30, 60 and
// 120 Hz input, no way lost across leaves and re-entries between ticks, and the wash only under low butterflies.

private let tick: Double = 1.0 / 60.0

private enum Input { case move(Double, Double), leave }

func meadowAirChecks() {
    check("meadowStirSameAtEveryInputRate", meadowStirSameAtEveryInputRate)
    check("meadowStirAcrossReentry", meadowStirAcrossReentry)
    check("meadowDownwashOnlyUnderLowButterflies", meadowDownwashOnlyUnderLowButterflies)
}

/// A fresh breeze over 1600 × 1000, `events(k)` delivered before step k (1-based), `each` after every step.
private func stir(steps: Int, _ events: (Int) -> [Input], _ each: (Int, Breeze) throws -> Void) rethrows {
    let breeze = Breeze(terrain: .single(width: 1600, height: 1000), cell: CGSize(width: 13, height: 19))
    for k in 1...steps {
        for e in events(k) {
            switch e {
            case .move(let x, let y): breeze.pointerMoved(x: x, y: y)
            case .leave: breeze.pointerLeft()
            }
        }
        breeze.step(tick)
        try each(k, breeze)
    }
}

/// The stir (px, py) on a 25 × 15 grid of points, after each step.
private func trace(steps: Int = 180, _ events: (Int) -> [Input]) -> [[Double]] {
    var out: [[Double]] = []
    stir(steps: steps, events) { _, b in
        var field: [Double] = []
        for y in stride(from: 150.0, through: 850, by: 50) {
            for x in stride(from: 200.0, through: 1400, by: 50) {
                let a = b.sample(x, y)
                field.append(a.pointerX)
                field.append(a.pointerY)
            }
        }
        out.append(field)
    }
    return out
}

/// The relative L2 difference between two fields; 0 where the reference is still.
private func difference(_ a: [Double], _ ref: [Double]) -> Double {
    var dd = 0.0, rr = 0.0
    for i in ref.indices {
        let d: Double = a[i] - ref[i]
        dd += d * d
        rr += ref[i] * ref[i]
    }
    return rr > 1 ? (dd / rr).squareRoot() : 0
}

/// The largest difference between two traces at the (0-based) steps `at` picks.
private func worst(_ a: [[Double]], _ ref: [[Double]], at: (Int) -> Bool = { _ in true }) -> Double {
    var w = 0.0
    for t in 0..<min(a.count, ref.count) where at(t) { w = max(w, difference(a[t], ref[t])) }
    return w
}

private func pct(_ v: Double) -> String { String(format: "%.1f %%", v * 100) }

/// A path's moves at `rate` Hz for 2 s: sample e is taken at e / rate s and delivered before the first step at or
/// after it (step k starts at (k − 1) / 60 s).
private func regular(_ path: @escaping (Double) -> SIMD2<Double>, rate: Double) -> (Int) -> [Input] {
    { k in
        var out: [Input] = []
        let from = Double(k - 2) / 60, to = Double(k - 1) / 60
        var e = max(0, Int((from * rate + 1e-6).rounded(.down)))
        while Double(e) / rate <= to + 1e-9 && Double(e) / rate <= 2 + 1e-9 {
            let t: Double = Double(e) / rate
            if k == 1 || t > from + 1e-9 { let p = path(t); out.append(.move(p.x, p.y)) }
            e += 1
        }
        return out
    }
}

/// Regular input at 30 and 120 Hz against 60 Hz. Only the latest position counts, so 120 Hz stirs as 60 Hz does; 30 Hz
/// is compared on the steps after a report once the stroke is under way (from 0.25 s), held on the slower loop
/// (150–450 pt/s) and printed for the faster gesture (300–900 pt/s).
private func meadowStirSameAtEveryInputRate() throws {
    func loop(_ t: Double) -> SIMD2<Double> { SIMD2(800 + 260 * sin(1.2 * t), 500 + 200 * sin(1.7 * t)) }
    func gesture(_ t: Double) -> SIMD2<Double> { SIMD2(400 + 300 * t + 150 * sin(3 * t), 450 + 200 * sin(2.2 * t)) }
    let paths: [(String, (Double) -> SIMD2<Double>, Bool)] = [("loop", loop, true), ("gesture", gesture, false)]
    for (name, path, held) in paths {
        let ref = trace(regular(path, rate: 60))
        let at120: Double = worst(trace(regular(path, rate: 120)), ref)
        let at30: Double = worst(trace(regular(path, rate: 30)), ref, at: { $0 % 2 == 0 && $0 >= 15 })
        print("  \(name): 120 Hz \(pct(at120)), 30 Hz \(pct(at30)) under way\(held ? "" : " (not held)")")
        try expect(at120 <= 0.05, "\(name): 120 Hz differs from 60 Hz by \(pct(at120))")
        if held { try expect(at30 <= 0.05, "\(name): 30 Hz differs from 60 Hz by \(pct(at30))") }
    }
}

/// Leaving and coming back, once or more between two ticks: the air is the two ways stirred apart (the way since the
/// last step before a leave is stirred by the next step) and nothing is stirred along the jump between them.
private func meadowStirAcrossReentry() throws {
    // The first way, (300, 300) to (580, 400) over 20 steps; the second from (1250, 800), away from it.
    func a(_ k: Int) -> Input { .move(300 + 14 * Double(k), 300 + 5 * Double(k)) }
    func b(_ k: Int) -> Input { .move(1250 + 8 * Double(k), 800 + 3 * Double(k)) }
    func first(_ k: Int) -> [Input] { k <= 20 ? [a(k)] : (k == 21 ? [.leave] : []) }
    func second(from e: Int) -> (Int) -> [Input] { { k in k >= e && k < e + 30 ? [b(k - e)] : [] } }
    func afterAStep(_ k: Int) -> [Input] { first(k) + second(from: 31)(k) }
    func withItsLastMove(_ k: Int) -> [Input] { k == 20 ? [a(20), .leave] : k == 21 ? [] : first(k) + second(from: 31)(k) }
    func backWithinAStep(_ k: Int) -> [Input] { k == 20 ? [a(20), .leave, b(0)] : k == 21 ? [b(1)] : first(k) + second(from: 20)(k) }
    func twice(_ k: Int) -> [Input] { k == 20 ? [a(20), .leave, b(0), b(1), .leave] : first(k) }
    func twiceApart(_ k: Int) -> [Input] { k == 20 ? [b(0), b(1), .leave] : [] }
    let jump: [(Double, Double)] = [(803, 533), (915, 600), (1027, 667)]
    func noJumpAir(_ events: (Int) -> [Input], _ what: String) throws {
        try stir(steps: 90, events) { k, br in
            for (x, y) in jump {
                let s = br.sample(x, y)
                try expect(s.pointerX == 0 && s.pointerY == 0, "\(what): air along the jump at (\(x), \(y)) after step \(k)")
            }
        }
    }
    func apart(_ both: [[Double]], _ one: [[Double]], _ two: [[Double]]) -> Double {
        var w = 0.0
        for t in 0..<90 { w = max(w, difference(both[t], zip(one[t], two[t]).map { $0 + $1 })) }
        return w
    }
    let onlyFirst = trace(steps: 90, first)
    let cases: [(String, (Int) -> [Input], Int)] = [("left after a step, back 10 steps later", afterAStep, 31),
                                                   ("left with its last move, back 10 steps later", withItsLastMove, 31),
                                                   ("left and back within one step", backWithinAStep, 20)]
    for (name, events, entry) in cases {
        let w: Double = apart(trace(steps: 90, events), onlyFirst, trace(steps: 90, second(from: entry)))
        try expect(w <= 1e-6, "\(name): the air differs from the two ways apart by \(w)")
        try noJumpAir(events, name)
    }
    // Left, back and left again within one step: the first way's end is stirred a step early, both ways all there.
    let w: Double = apart(trace(steps: 90, twice), onlyFirst, trace(steps: 90, twiceApart))
    print("  left, back and left again within one step: \(pct(w)) from the two ways apart")
    try expect(w <= 0.05, "left twice within a step: the air differs by \(pct(w))")
    try noJumpAir(twice, "left twice within a step")
    func sameStepLeave(_ k: Int) -> [Input] { k == 20 ? [a(20), .leave] : k == 21 ? [] : first(k) }
    try expect(trace(steps: 40, first) == trace(steps: 40, sameStepLeave), "a leave in the last move's step lost the way to it")
}

/// Only a butterfly below z 0.35 on its downstroke washes, more the lower it flies; the wash pushes all the air
/// outward on both axes, never the landed air or the pointer's stir; a flutter washes 300 of the flight's 520 within
/// its span, nothing on the upstroke.
private func meadowDownwashOnlyUnderLowButterflies() throws {
    func breeze() -> Breeze { Breeze(terrain: .single(width: 1200, height: 800), cell: CGSize(width: 13, height: 19)) }
    func washMax(_ b: Breeze, x: Bool = false) -> Double {
        var m = 0.0
        for r in 0..<b.rows { for c in 0..<b.columns { let v = b.washSample(c, r); m = max(m, x ? abs(v.x) : simd_length(v)) } }
        return m
    }
    let span: Double = 22 * 13 * 0.6
    let w = breeze()
    for z: Double in [0.35, 0.5, 0.9, 1.0] { w.downstroke(x: 600, y: 400, z: z, sinStroke: 1, span: span, dt: tick) }
    try expect(washMax(w, x: true) == 0, "downwash from z ≥ 0.35: \(washMax(w, x: true))")
    w.downstroke(x: 600, y: 400, z: 0.1, sinStroke: -0.5, span: span, dt: tick)
    try expect(washMax(w, x: true) == 0, "downwash on the upstroke")
    w.stir(600, 400, 90, -60)
    let points: [(Double, Double)] = [(660, 400), (540, 400), (600, 460), (600, 340), (650, 450)]
    let before = points.map { w.sample($0.0, $0.1) }
    w.downstroke(x: 600, y: 400, z: 0.34, sinStroke: 1, span: span, dt: tick)
    let weak: Double = washMax(w, x: true)
    w.downstroke(x: 600, y: 400, z: 0.0, sinStroke: 1, span: span, dt: tick)
    let strong: Double = washMax(w, x: true) - weak
    try expect(weak > 0 && strong > weak * 10, "low butterflies wash more: \(weak) at 0.34, \(strong) at 0")
    for (p, b) in zip(points, before) {
        let a = w.sample(p.0, p.1)
        try expect(a.landedX == b.landedX && a.landedY == b.landedY, "downwash in the landed air at \(p)")
        try expect(a.pointerX == b.pointerX && a.pointerY == b.pointerY, "downwash in the pointer's air at \(p)")
        let push: Double = (a.x - b.x) * (p.0 - 600) + (a.y - b.y) * (p.1 - 400)
        try expect(push > 0, "the wash at \(p) doesn't push outward (\(a.x - b.x), \(a.y - b.y))")
    }
    let below = w.sample(600, 460)
    try expect(below.y - below.landedY > 0, "no downwash on the y axis")
    let f = breeze(), g = breeze()
    f.flutter(x: 600, y: 400, sinStroke: -1, span: span)
    try expect(washMax(f) == 0, "a flutter on the upstroke washed")
    f.flutter(x: 600, y: 400, sinStroke: 1, span: span)
    g.downstroke(x: 600, y: 400, z: 0, sinStroke: 1, span: span / 1.2)
    let flutter: Double = washMax(f), flight: Double = washMax(g)
    try expect(flutter > 0 && abs(flutter / flight - 300.0 / 520.0) < 1e-3, "a flutter washes \(flutter), the flight \(flight)")
    let edge: Double = 600 + span + 2 * f.spacing
    try expect(f.sample(edge, 400).x == f.sample(edge, 400).landedX, "a flutter reached past its span")
}
