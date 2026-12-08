import CoreGraphics
import Foundation
import OceanKit

// The pointer's stir where the sketch replay doesn't reach: leaving and coming back between ticks stirs nothing along
// the jump (a gust across the meadow where the pointer never went).

private let tick: Double = 1.0 / 60.0

private enum Input { case move(Double, Double), leave }

func meadowAirChecks() {
    check("meadowStirAcrossReentry", meadowStirAcrossReentry)
}

/// One way from (300, 300) to (580, 400) over 20 steps, a leave, and a second way from (1250, 800), away from it; the
/// leave and the return after a step, with the last move, within one step, and twice within one step. After every step
/// of 90 the air along the jump between the ways is still, and the first way was stirred.
private func meadowStirAcrossReentry() throws {
    func a(_ k: Int) -> Input { .move(300 + 14 * Double(k), 300 + 5 * Double(k)) }
    func b(_ k: Int) -> Input { .move(1250 + 8 * Double(k), 800 + 3 * Double(k)) }
    func first(_ k: Int) -> [Input] { k <= 20 ? [a(k)] : (k == 21 ? [.leave] : []) }
    func second(from e: Int, _ k: Int) -> [Input] { k >= e && k < e + 30 ? [b(k - e)] : [] }
    func afterAStep(_ k: Int) -> [Input] { first(k) + second(from: 31, k) }
    func withItsLastMove(_ k: Int) -> [Input] { k == 20 ? [a(20), .leave] : k == 21 ? [] : first(k) + second(from: 31, k) }
    func backWithinAStep(_ k: Int) -> [Input] { k == 20 ? [a(20), .leave, b(0)] : k == 21 ? [b(1)] : first(k) + second(from: 20, k) }
    func twice(_ k: Int) -> [Input] { k == 20 ? [a(20), .leave, b(0), b(1), .leave] : first(k) }
    let cases: [(String, (Int) -> [Input])] = [("left after a step", afterAStep), ("left with its last move", withItsLastMove),
                                               ("left and back within one step", backWithinAStep), ("left twice within a step", twice)]
    let jump: [(Double, Double)] = [(803, 533), (915, 600), (1027, 667)]
    for (name, events) in cases {
        let breeze = Breeze(terrain: .single(width: 1600, height: 1000), cell: CGSize(width: 13, height: 19))
        for k in 1...90 {
            for e in events(k) {
                switch e {
                case .move(let x, let y): breeze.pointerMoved(x: x, y: y)
                case .leave: breeze.pointerLeft()
                }
            }
            breeze.step(tick)
            for (x, y) in jump {
                let s = breeze.sample(x, y)
                try expect(s.pointerX == 0 && s.pointerY == 0, "\(name): air along the jump at (\(x), \(y)) after step \(k)")
            }
            if k == 21 { try expect(breeze.sample(580, 400).pointerX != 0, "\(name): the first way's end was never stirred") }
        }
    }
}
