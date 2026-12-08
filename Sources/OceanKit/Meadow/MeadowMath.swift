import Foundation

// The sketch's random streams, hashes and noise (Tools/meadow-sketch/meadow.html, "Basics"), exact, so a seed gives
// the sketch's draws. Web's `hash3` and `WebRandom` port another original and give other numbers.

/// One of the sketch's Mulberry32 streams with `R`, `RI`, `gauss` and `shuffle`. A class: every part of the meadow
/// that draws from a stream shares it.
public final class MeadowRandom {
    @exclusivity(unchecked) private var state: UInt32

    public init(_ a: Int32) { state = UInt32(bitPattern: a) }

    /// The meadow's stream and the input's (clicks, resizing, pointer), so a click never shifts the meadow's draws.
    public static func pair(seed: Int32) -> (sim: MeadowRandom, input: MeadowRandom) {
        (MeadowRandom(seed), MeadowRandom(seed ^ Int32(bitPattern: 0x5BD1_E995)))
    }

    /// The sketch's seed from a number (`+v | 0`).
    public static func seed(_ v: Double) -> Int32 { toInt32(v) }

    /// Uniform in [0, 1).
    @inline(__always) public func unit() -> Double {
        state = state &+ 0x6D2B_79F5
        let a = state
        var t: UInt32 = (a ^ (a >> 15)) &* (1 | a)
        let u: UInt32 = (t ^ (t >> 7)) &* (61 | t)
        t = (t &+ u) ^ t
        return Double(t ^ (t >> 14)) / 4_294_967_296
    }

    @inline(__always) public func range(_ a: Double, _ b: Double) -> Double { a + (b - a) * unit() }

    /// a…b inclusive.
    @inline(__always) public func int(_ a: Int, _ b: Int) -> Int {
        let lo = Double(a)
        let span: Double = Double(b) - lo + 1
        return Int(floor(lo + span * unit()))
    }

    /// A standard normal draw (two draws, Box–Muller).
    public func gauss() -> Double {
        let a = max(unit(), 1e-12)
        let b = unit()
        return sqrt(-2 * log(a)) * cos(TAU * b)
    }

    /// Fisher–Yates, in place.
    public func shuffle<T>(_ a: inout [T]) {
        var i = a.count - 1
        while i > 0 {
            let j = Int(floor(unit() * Double(i + 1)))
            a.swapAt(i, j)
            i -= 1
        }
    }
}

public enum MeadowMath {
    /// A stable hash of three integers (each read as `| 0`) to [0, 1).
    public static func hash3(_ x: Double, _ y: Double, _ z: Double) -> Double {
        let hx: UInt32 = UInt32(bitPattern: toInt32(x)) &* 0x27D4_EB2D
        let hy: UInt32 = UInt32(bitPattern: toInt32(y)) &* 0x1656_67B1
        let hz: UInt32 = UInt32(bitPattern: toInt32(z)) &* 0x9E37_79B1
        var h: UInt32 = hx ^ hy ^ hz
        h = (h ^ (h >> 15)) &* 0x85EB_CA6B
        h = (h ^ (h >> 13)) &* 0xC2B2_AE35
        h ^= h >> 16
        return Double(h) / 4_294_967_296
    }

    /// `keyOf`: the hash as a 32-bit key.
    public static func key(_ x: Double, _ y: Double, _ s: Double) -> UInt32 {
        UInt32(hash3(x, y, s) * 4_294_967_296)
    }

    /// Smooth value noise in [0, 1].
    public static func vnoise(_ x: Double, _ y: Double, _ s: Double) -> Double {
        let xi = floor(x), yi = floor(y)
        return blend(hash3(xi, yi, s), hash3(xi + 1, yi, s), hash3(xi, yi + 1, s), hash3(xi + 1, yi + 1, s), x - xi, y - yi)
    }

    /// Value noise between four corners at (xf, yf) in the cell.
    @inline(__always) static func blend(_ a: Double, _ b: Double, _ c: Double, _ d: Double, _ x: Double, _ y: Double) -> Double {
        let xf: Double = x * x * (3 - 2 * x)
        let yf: Double = y * y * (3 - 2 * y)
        let ab: Double = (b - a) * xf
        let ac: Double = (c - a) * yf
        let abcd: Double = (a - b - c + d) * xf * yf
        return a + ab + ac + abcd
    }

    /// One-dimensional noise in [-1, 1].
    @inline(__always) public static func n1(_ t: Double, _ s: Double) -> Double { vnoise(t, 0.5, s) * 2 - 1 }

    @inline(__always) public static func smooth(_ a: Double, _ b: Double, _ x: Double) -> Double { smoothstep(a, b, x) }

    /// A bloom's growth, overshoot 1.4.
    public static func easeOutBack(_ t: Double) -> Double {
        let u: Double = t - 1
        return 1 + 2.4 * u * u * u + 1.4 * u * u
    }

    /// JavaScript's `Math.round` (halves up).
    @inline(__always) public static func round(_ x: Double) -> Double { mathRound(x) }
}
