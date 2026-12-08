import CoreGraphics
import Foundation

// The Meadow's numbers, from the director's sketch (Tools/meadow-sketch/meadow.html). Lengths are sketch points at a
// 13-pt cell, scaled by S = cell width / 13; times are seconds, stepped at 1/60 s.

/// What the app's settings choose. Every other slider is the director's, fixed here or where it is used.
public struct MeadowTuning: Equatable, Sendable {
    public var count = 7
    /// Each screen counts by its area (on in the app; the sketch's default is off).
    public var areaCount = false
    /// In `ButterflyKind` order.
    public var species: [Bool] = [true, true, true, true]
    /// Hold the pointer still and one lands on it.
    public var cursorLand = true

    public init() {}
    public static let director = MeadowTuning()

    // The director's sliders read in more than one file.
    public static let flowerSize = 1.32
    static let breeze = 1.7, speed = 2.0, depth = 1.0, shadow = 1.0, life = 1.0

    /// Places are held to ±1e7 pt before the wind's arithmetic, so nothing derived from them overflows.
    static let coordinateLimit = 1e7

    /// The cell width the meadow uses: 2…100 pt, 13 when it isn't a positive number.
    static func cellWidth(_ w: Double) -> Double {
        guard w.isFinite && w > 0 else { return 13 }
        return min(100, max(2, w))
    }

    /// The director's laptop, 1800 × 1169 pt, where the count of 7 was tuned.
    public static let areaCountReference = 1800.0 * 1169.0

    /// The most butterflies on the desk however many screens (the director: "Scale, but cap at 12 total").
    public static let areaCountLimit = 12

    /// Each screen's butterflies when every screen is its own scene: its own count by area while the desk's total is
    /// within the limit; above it, the limit shared in proportion, largest remainders first, each screen at least 1
    /// while places are left, so the desk holds exactly what one scene across it would.
    public static func areaCountShares(_ count: Int, screens: [CGSize]) -> [Int] {
        let wants: [Int] = screens.map { (s: CGSize) -> Int in areaCount(count, width: Double(s.width), height: Double(s.height)) }
        let total: Int = wants.reduce(0, +)
        guard total > areaCountLimit else { return wants }
        let limit: Int = areaCountLimit
        let exact: [Double] = wants.map { (w: Int) -> Double in Double(limit) * Double(w) / Double(total) }
        var shares: [Int] = exact.map { (e: Double) -> Int in max(1, Int(e)) }
        var sum: Int = shares.reduce(0, +)
        // Over (small screens raised to 1): take from the screen furthest above its share, those above 1 first.
        while sum > limit {
            var pick = -1
            for floor in [1, 0] {
                var most = -Double.infinity
                for i in shares.indices where shares[i] > floor {
                    let over: Double = Double(shares[i]) - exact[i]
                    if over > most { most = over; pick = i }
                }
                if pick >= 0 { break }
            }
            guard pick >= 0 else { break }
            shares[pick] -= 1
            sum -= 1
        }
        while sum < limit {
            var pick = 0
            var most = -Double.infinity
            for i in shares.indices {
                let under: Double = exact[i] - Double(shares[i])
                if under > most { most = under; pick = i }
            }
            shares[pick] += 1
            sum += 1
        }
        return shares
    }

    /// The sketch's `wantedCount` for one screen: the count in proportion to its area, rounded, at most 24. A screen
    /// smaller than the reference keeps the count, so the small previews show the line-up itself.
    public static func areaCount(_ count: Int, width: Double, height: Double) -> Int {
        let area: Double = width * height
        guard area.isFinite, area > 0 else { return count }
        let scale: Double = max(1, area / areaCountReference)
        let n: Double = (Double(count) * scale).rounded()
        return min(24, max(1, Int(n)))
    }

    /// A recipe's number: `between` draws once, `fixed` draws nothing, so the stream stays the sketch's.
    public enum Pick: Sendable {
        case fixed(Double)
        case between(Double, Double)
    }

    public struct Leaf: Sendable {
        public var offset: Double
        public var length: Pick
        public var width: Pick
        public var kind: Int
    }

    /// A leaf rosette: `count` leaves evenly round (`step` nil) or `step` rad apart, each jittered; or fixed leaves,
    /// then with `chance` the `extra` ones. Leaf kinds: 0 plain, 1 thread, 2 toothed, 3 trefoil, 4 lobed.
    public enum Rosette: Sendable {
        case ring(count: ClosedRange<Int>, step: Double?, jitter: Double, length: Pick, width: Pick, kind: Int)
        case cross(main: [Leaf], chance: Double, extra: [Leaf])
    }

    /// A kind's radius r, blooms per patch, weight, head frequency range (Hz), petals and rosette.
    public struct Kind: Sendable {
        public var r: Double
        public var perPatch: ClosedRange<Int>
        public var weight: Double
        public var f0: (Double, Double)
        public var petals: ClosedRange<Int>
        public var rosette: Rosette
    }

    /// In the sketch's `KINDS` order.
    public static let kinds: [Kind] = [
        // daisy
        Kind(r: 66, perPatch: 2...4, weight: 1.4, f0: (1.5, 2.2), petals: 10...13,
             rosette: .ring(count: 4...6, step: nil, jitter: 0.3, length: .between(1.3, 1.6), width: .between(0.24, 0.3), kind: 2)),
        // coneflower
        Kind(r: 72, perPatch: 1...3, weight: 1.2, f0: (0.7, 1.1), petals: 10...12,
             rosette: .ring(count: 3...4, step: nil, jitter: 0.3, length: .between(1.5, 1.85), width: .between(0.26, 0.32), kind: 0)),
        // milkweed
        Kind(r: 52, perPatch: 1...3, weight: 0.9, f0: (0.8, 1.2), petals: 0...0,
             rosette: .cross(main: [Leaf(offset: 0, length: .between(1.7, 2.0), width: .fixed(0.5), kind: 0),
                                    Leaf(offset: Double.pi, length: .between(1.6, 1.9), width: .fixed(0.48), kind: 0)],
                             chance: 0.6,
                             extra: [Leaf(offset: Double.pi / 2, length: .fixed(1.4), width: .fixed(0.42), kind: 0),
                                     Leaf(offset: -Double.pi / 2, length: .fixed(1.35), width: .fixed(0.42), kind: 0)])),
        // fennel
        Kind(r: 80, perPatch: 1...2, weight: 0.8, f0: (0.7, 1.0), petals: 6...9,
             rosette: .ring(count: 7...10, step: nil, jitter: 0.2, length: .between(1.1, 1.45), width: .fixed(0.06), kind: 1)),
        // clover
        Kind(r: 38, perPatch: 3...5, weight: 0.5, f0: (1.8, 2.5), petals: 0...0,
             rosette: .ring(count: 1...2, step: 2.6, jitter: 0.3, length: .between(1.5, 1.8), width: .fixed(0.9), kind: 3)),
        // mustard
        Kind(r: 52, perPatch: 1...3, weight: 0.5, f0: (1.2, 1.8), petals: 0...0,
             rosette: .ring(count: 3...4, step: nil, jitter: 0.3, length: .between(1.4, 1.7), width: .between(0.3, 0.36), kind: 2)),
        // dandelion
        Kind(r: 50, perPatch: 2...4, weight: 1, f0: (1.6, 2.4), petals: 30...36,
             rosette: .ring(count: 6...8, step: nil, jitter: 0.2, length: .between(1.5, 1.9), width: .between(0.2, 0.24), kind: 4)),
    ]
}
