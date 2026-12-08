import CoreGraphics
import Foundation

// The sketch's breeze, stir and downwash (Tools/meadow-sketch/meadow.html: `updateWind`, `gustAt`, `windAt`, `stir`,
// `wash`, `stirStep`).

/// The air at one point, in pt/s (ocean space, y down).
public struct MeadowAir: Equatable, Sendable {
    /// All the air: what grass, flowers, pollen and a flying butterfly's drift feel.
    public var x = 0.0
    public var y = 0.0
    /// What a landed butterfly feels: the breeze and the pointer's stir, not the wings' downwash.
    public var landedX = 0.0
    public var landedY = 0.0
    /// The pointer's stir alone.
    public var pointerX = 0.0
    public var pointerY = 0.0
    /// The gust, 0…1.
    public var gust = 0.0
    public var speed = 0.0

    public init() {}
}

/// A slowly turning wind with gust bands rolling downwind, plus two fields on a coarse grid (the pointer's stir and
/// the wings' downwash) that decay with a half-life of about 0.43 s. Stepped at `OceanClock.step` only.
///
/// The host calls `pointerMoved` as the pointer moves over the meadow and `pointerLeft` when it leaves or pauses;
/// each step stirs the way from the last step's position to the latest. The port's one addition: the way the pointer
/// went between the last step and leaving is still stirred, by the next step.
public final class Breeze {
    public private(set) var time = 0.0
    public private(set) var steps = 0
    /// The wind's direction (unit) and base speed this step.
    public private(set) var directionX = 1.0
    public private(set) var directionY = 0.0
    public private(set) var base = 0.0
    /// `S`: sketch points per point.
    public private(set) var unit = 1.0

    /// The grid never holds more than this many samples: a huge viewport widens the spacing instead.
    public static let maxSamples = 1 << 20

    public private(set) var spacing = 48.0
    private var originX = 0.0, originY = 0.0
    public var origin: SIMD2<Double> { SIMD2(originX, originY) }
    public private(set) var columns = 0
    public private(set) var rows = 0
    // Float, as the sketch's Float32Arrays, so the rounding is the same.
    private var pfx: [Float] = [], pfy: [Float] = []
    private var dwx: [Float] = [], dwy: [Float] = []

    public private(set) var pointerActive = false
    private var pointerX = 0.0, pointerY = 0.0
    private var stirredX = 0.0, stirredY = 0.0
    private var leftWay = false
    private var leftFromX = 0.0, leftFromY = 0.0, leftToX = 0.0, leftToY = 0.0
    private var lastReal = OceanClock.step

    public init(terrain: Terrain, cell: CGSize) {
        layout(terrain: terrain, cell: cell)
    }

    /// The grid over the terrain's bounds (`pfInit`), both fields still.
    public func layout(terrain: Terrain, cell: CGSize) {
        unit = MeadowTuning.cellWidth(Double(cell.width)) / 13
        let b = terrain.bounds
        let bx = Double(b.minX), by = Double(b.minY), bw = Double(b.width), bh = Double(b.height)
        originX = bx.isFinite ? bx : 0
        originY = by.isFinite ? by : 0
        let W = bw.isFinite ? max(0, bw) : 0
        let H = bh.isFinite ? max(0, bh) : 0
        var pg: Double = 48 * unit
        func cells(_ pg: Double) -> (Int, Int) {
            let c: Double = min(1e9, ceil(W / pg) + 1)
            let r: Double = min(1e9, ceil(H / pg) + 1)
            return (Int(c), Int(r))
        }
        var (c, r) = cells(pg)
        while c * r > Breeze.maxSamples {
            pg = pg > 0 && pg.isFinite ? pg * 2 : 1
            (c, r) = cells(pg)
        }
        spacing = pg
        columns = c
        rows = r
        pfx = [Float](repeating: 0, count: c * r)
        pfy = pfx
        dwx = pfx
        dwy = pfx
        leftWay = false
    }

    /// The pointer is at (x, y) over the meadow; the next step stirs the way there.
    public func pointerMoved(x: Double, y: Double) {
        guard x.isFinite && y.isFinite else { return }
        let lim = MeadowTuning.coordinateLimit
        let px: Double = clamp(x, -lim, lim)
        let py: Double = clamp(y, -lim, lim)
        if !pointerActive {
            stirredX = px
            stirredY = py
        }
        pointerX = px
        pointerY = py
        pointerActive = true
    }

    /// The pointer left: its way since the last step waits for the next step (an earlier waiting way is stirred now).
    public func pointerLeft() {
        guard pointerActive else { return }
        pointerActive = false
        guard pointerX != stirredX || pointerY != stirredY else { return }
        if leftWay {
            stirWay(fromX: leftFromX, fromY: leftFromY, toX: leftToX, toY: leftToY, dt: OceanClock.step, real: lastReal)
        }
        leftWay = true
        leftFromX = stirredX
        leftFromY = stirredY
        leftToX = pointerX
        leftToY = pointerY
        stirredX = pointerX
        stirredY = pointerY
    }

    /// One step: the wind turns and the fields decay, then the pointer stirs. `speed` is the app's speed setting (the
    /// sketch's Slow motion, held to 0.05…1.5): a step is `OceanClock.step / speed` of the pointer's real time.
    public func step(_ dt: Double = OceanClock.step, speed: Double = 1) {
        guard dt == OceanClock.step else { return }
        let pace: Double = speed.isFinite && speed > 0 ? min(1.5, max(0.05, speed)) : 1
        time += dt
        steps += 1
        let dir: Double = 0.35 + 1.1 * MeadowMath.n1(time * 0.013, 91)
        directionX = cos(dir)
        directionY = sin(dir)
        let swing: Double = 0.75 + 0.35 * MeadowMath.n1(time * 0.05, 17)
        base = 26 * unit * MeadowTuning.breeze * swing
        let k: Double = exp(-1.6 * dt)
        Breeze.decay(&pfx, k)
        Breeze.decay(&pfy, k)
        Breeze.decay(&dwx, k)
        Breeze.decay(&dwy, k)
        let real: Double = dt / pace
        lastReal = real
        if leftWay {
            leftWay = false
            stirWay(fromX: leftFromX, fromY: leftFromY, toX: leftToX, toY: leftToY, dt: dt, real: real)
        }
        guard pointerActive else { return }
        stirWay(fromX: stirredX, fromY: stirredY, toX: pointerX, toY: pointerY, dt: dt, real: real)
        stirredX = pointerX
        stirredY = pointerY
    }

    private static func decay(_ a: inout [Float], _ k: Double) {
        a.withUnsafeMutableBufferPointer { p in
            for i in 0..<p.count { p[i] = Float(Double(p[i]) * k) }
        }
    }

    /// One stir per grid spacing of the way, at the pointer's speed (each axis held to ±1500 pt/s).
    private func stirWay(fromX: Double, fromY: Double, toX: Double, toY: Double, dt: Double, real: Double) {
        let dx: Double = toX - fromX
        let dy: Double = toY - fromY
        if dx == 0 && dy == 0 { return }
        let k: Double = 60 * dt
        let vx: Double = clamp(dx / real, -1500, 1500) * k
        let vy: Double = clamp(dy / real, -1500, 1500) * k
        let way: Double = (dx * dx + dy * dy).squareRoot() / spacing
        let n = Int(max(1, min(100_000, ceil(way))))
        let nd = Double(n)
        for i in 1...n {
            let back: Double = Double(n - i) / nd
            stir(toX - dx * back, toY - dy * back, vx / nd, vy / nd)
        }
    }

    /// A grid index held to −1…count; the loops skip the samples outside.
    @inline(__always) private static func index(_ v: Double, _ count: Int) -> Int {
        Int(min(Double(count), max(-1, v)))
    }

    /// The pointer's push within 3 grid cells, weight `(1 − d)² · 0.16`, each sample held to ±260 pt/s.
    public func stir(_ x: Double, _ y: Double, _ vx: Double, _ vy: Double) {
        guard x.isFinite && y.isFinite && vx.isFinite && vy.isFinite, !pfx.isEmpty else { return }
        let cx: Double = (x - originX) / spacing
        let cy: Double = (y - originY) / spacing
        let r0 = Breeze.index(floor(cy - 3), rows), r1 = Breeze.index(ceil(cy + 3), rows)
        let c0 = Breeze.index(floor(cx - 3), columns), c1 = Breeze.index(ceil(cx + 3), columns)
        guard r0 <= r1 && c0 <= c1 else { return }
        for r in r0...r1 {
            for c in c0...c1 {
                if c < 0 || r < 0 || c >= columns || r >= rows { continue }
                let ox: Double = Double(c) - cx
                let oy: Double = Double(r) - cy
                let d: Double = (ox * ox + oy * oy).squareRoot() / 3
                if d >= 1 { continue }
                let w: Double = (1 - d) * (1 - d) * 0.16
                let i = r * columns + c
                pfx[i] = Float(clamp(Double(pfx[i]) + vx * w, -260, 260))
                pfy[i] = Float(clamp(Double(pfy[i]) + vy * w, -260, 260))
            }
        }
    }

    /// Pushes the air out from (x, y): `v` at the centre falling to 0 at `radius` pt, each sample held to ±200 pt/s.
    public func wash(_ x: Double, _ y: Double, _ v: Double, _ radius: Double) {
        guard x.isFinite && y.isFinite && v.isFinite && radius.isFinite && radius > 0, !dwx.isEmpty else { return }
        let cx: Double = (x - originX) / spacing
        let cy: Double = (y - originY) / spacing
        let rr: Double = min(radius / spacing, 1e4)
        let r0 = Breeze.index(floor(cy - rr), rows), r1 = Breeze.index(ceil(cy + rr), rows)
        let c0 = Breeze.index(floor(cx - rr), columns), c1 = Breeze.index(ceil(cx + rr), columns)
        guard r0 <= r1 && c0 <= c1 else { return }
        for r in r0...r1 {
            for c in c0...c1 {
                if c < 0 || r < 0 || c >= columns || r >= rows { continue }
                let ox: Double = Double(c) - cx
                let oy: Double = Double(r) - cy
                let d: Double = (ox * ox + oy * oy).squareRoot()
                if d >= rr || d < 1e-3 { continue }
                let w: Double = 1 - d / rr
                let i = r * columns + c
                dwx[i] = Float(clamp(Double(dwx[i]) + ox / d * v * w, -200, 200))
                dwy[i] = Float(clamp(Double(dwy[i]) + oy / d * v * w, -200, 200))
            }
        }
    }

    /// A flying butterfly's downstroke: below z 0.35, while `sinθ` is positive, `520 · S · (1 − z / 0.35) · sinθ · dt`
    /// within 1.2 spans.
    public func downstroke(x: Double, y: Double, z: Double, sinStroke s: Double, span: Double,
                           dt: Double = OceanClock.step) {
        guard dt == OceanClock.step, z.isFinite && s.isFinite && s > 0 && z < 0.35 else { return }
        let v: Double = 520 * unit * (1 - max(0, z) / 0.35) * s * dt
        wash(x, y, v, 1.2 * span)
    }

    /// A swallowtail fluttering on a flower: `300 · S · sinθ · dt` within one span.
    public func flutter(x: Double, y: Double, sinStroke s: Double, span: Double, dt: Double = OceanClock.step) {
        guard dt == OceanClock.step, s.isFinite && s > 0 else { return }
        wash(x, y, 300 * unit * s * dt, span)
    }

    /// A point's place in the gust bands (300 · S pt along the wind by 520 · S across, rolling at 0.42 bands/s).
    @inline(__always) static func bands(_ x: Double, _ y: Double, _ dx: Double, _ dy: Double, _ unit: Double,
                                        _ time: Double) -> (a: Double, b: Double) {
        let lim = MeadowTuning.coordinateLimit
        let px: Double = clamp(x, -lim, lim)
        let py: Double = clamp(y, -lim, lim)
        let along: Double = (px * dx + py * dy) / (300 * unit)
        return (along - time * 0.42, (-px * dy + py * dx) / (520 * unit))
    }

    /// The gust at a point now, 0…1.
    public func gust(_ x: Double, _ y: Double) -> Double {
        guard x.isFinite && y.isFinite else { return 0 }
        let (a, b) = Breeze.bands(x, y, directionX, directionY, unit, time)
        let o1: Double = 0.62 * MeadowMath.vnoise(a, b, 5)
        let o2: Double = 0.38 * MeadowMath.vnoise(a * 2.3 + 3.3, b * 1.9, 9)
        let g: Double = MeadowMath.smooth(0.42, 0.82, o1 + o2)
        return g.isFinite ? g : 0
    }

    /// The air at a point now; still air wherever it isn't a number.
    public func sample(_ x: Double, _ y: Double) -> MeadowAir {
        var out = MeadowAir()
        guard x.isFinite && y.isFinite else { return out }
        let g = gust(x, y)
        let m: Double = base * (0.2 + 1.7 * g)
        var px = 0.0, py = 0.0, dx = 0.0, dy = 0.0
        if !pfx.isEmpty {
            let gx: Double = clamp((x - originX) / spacing, 0, max(0, Double(columns) - 1.001))
            let gy: Double = clamp((y - originY) / spacing, 0, max(0, Double(rows) - 1.001))
            let ix = Int(gx), iy = Int(gy)
            let fx: Double = gx - Double(ix)
            let fy: Double = gy - Double(iy)
            let i = iy * columns + ix
            let i1 = ix + 1 < columns ? i + 1 : i
            let i2 = iy + 1 < rows ? i + columns : i
            let i3 = ix + 1 < columns ? i2 + 1 : i2
            let a: Double = (1 - fx) * (1 - fy)
            let b: Double = fx * (1 - fy)
            let c: Double = (1 - fx) * fy
            let d: Double = fx * fy
            px = Double(pfx[i]) * a + Double(pfx[i1]) * b + Double(pfx[i2]) * c + Double(pfx[i3]) * d
            py = Double(pfy[i]) * a + Double(pfy[i1]) * b + Double(pfy[i2]) * c + Double(pfy[i3]) * d
            dx = Double(dwx[i]) * a + Double(dwx[i1]) * b + Double(dwx[i2]) * c + Double(dwx[i3]) * d
            dy = Double(dwy[i]) * a + Double(dwy[i1]) * b + Double(dwy[i2]) * c + Double(dwy[i3]) * d
        }
        out.pointerX = px
        out.pointerY = py
        out.landedX = directionX * m + px
        out.landedY = directionY * m + py
        out.x = out.landedX + dx
        out.y = out.landedY + dy
        out.gust = g
        out.speed = (out.x * out.x + out.y * out.y).squareRoot()
        guard out.x.isFinite && out.y.isFinite && out.speed.isFinite else { return MeadowAir() }
        return out
    }

    /// The stir field at grid sample (c, r), pt/s.
    public func stirSample(_ c: Int, _ r: Int) -> SIMD2<Double> {
        guard c >= 0 && r >= 0 && c < columns && r < rows else { return SIMD2(0, 0) }
        let i = r * columns + c
        return SIMD2(Double(pfx[i]), Double(pfy[i]))
    }

    /// The downwash field at grid sample (c, r), pt/s.
    public func washSample(_ c: Int, _ r: Int) -> SIMD2<Double> {
        guard c >= 0 && r >= 0 && c < columns && r < rows else { return SIMD2(0, 0) }
        let i = r * columns + c
        return SIMD2(Double(dwx[i]), Double(dwy[i]))
    }
}
