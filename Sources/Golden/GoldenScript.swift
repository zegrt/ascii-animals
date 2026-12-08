import Foundation
import OceanKit

/// The scripted pointer for each habitat, 20 s from the first frame, in the scene's points. The Web's is the parity
/// script (`WebScript`, one step per tick); the Ocean's and the Meadow's are events at `GoldenCase.inputHz`.
public final class GoldenScript {
    public enum Kind: String { case ocean, meadow, web }

    private let kind: Kind
    private let sim: HabitatSim
    private let w: Double, h: Double
    private let web: WebScript?
    private var last: Double = 0
    private var sample = 0

    init(_ kind: Kind, sim: HabitatSim) {
        self.kind = kind
        self.sim = sim
        let size = GoldenScript.size(sim)
        w = size.w
        h = size.h
        web = (sim as? WebSim).map { WebScript(world: $0.world) }
    }

    private static func size(_ sim: HabitatSim) -> (w: Double, h: Double) {
        if let o = sim as? OceanSim { return (o.world.width, o.world.height) }
        if let m = sim as? MeadowSim { return (m.world.terrain.bounds.width, m.world.terrain.bounds.height) }
        if let s = sim as? WebSim { return (s.world.width, s.world.height) }
        return (0, 0)
    }

    /// The events up to time `t` (s), sampled `hz` times a second.
    func deliver(until t: Double, hz: Int) {
        if let web {
            web.step()
            return
        }
        while Double(sample + 1) / Double(hz) <= t + 1e-9 {
            sample += 1
            let now: Double = Double(sample) / Double(hz)
            kind == .ocean ? ocean(now) : meadow(now)
            last = now
        }
    }

    /// A time in (last, now]: a one-off event at `at` is due.
    private func due(_ at: Double, _ now: Double) -> Bool { last < at && at <= now }

    private func move(_ fx: Double, _ fy: Double) { sim.pointerMoved(w * fx, h * fy) }

    /// Follow a loop, leave, eight clicks that splash, a slow drift, leave.
    private func ocean(_ t: Double) {
        if t >= 0.5 && t < 5 {
            let a: Double = 2 * Double.pi * t / 4.5
            move(0.5 + 0.3 * cos(a), 0.5 + 0.25 * sin(2 * a))
        }
        if due(5, t) || due(18, t) { sim.pointerLeft() }
        for i in 0..<8 where due(6 + 0.6 * Double(i), t) {
            let fx: Double = 0.15 + 0.1 * Double(i), fy: Double = i % 2 == 0 ? 0.3 : 0.7
            move(fx, fy)
            sim.pointerDown(w * fx, h * fy)
        }
        if t >= 12 && t < 18 { move(0.1 + 0.8 * (t - 12) / 6, 0.55) }
    }

    /// A sweep; the pointer still past 3 s (a butterfly lands); 15 clicks across the limit of 12, the eighth on a
    /// bloom; a pass faster than the speed clamp; leave; re-entry far off, then still.
    private func meadow(_ t: Double) {
        if t >= 0.5 && t <= 2.5 { move(0.1 + 0.8 * (t - 0.5) / 2, 0.5) }
        for i in 0..<15 where due(7 + 0.25 * Double(i), t) {
            var x: Double = w * (0.1 + 0.055 * Double(i)), y: Double = h * (0.35 + 0.15 * Double((i * 7) % 3))
            if i == 7, let m = sim as? MeadowSim, let f = m.world.flowers.all.first(where: { !$0.fading }) {
                x = f.x + f.ox
                y = f.y + f.oy
            }
            sim.pointerMoved(x, y)
            sim.pointerDown(x, y)
        }
        if t >= 11 && t <= 11.2 { move(0.05 + 0.9 * (t - 11) / 0.2, 0.6) }
        if due(12, t) { sim.pointerLeft() }
        if t >= 14 && t <= 14.3 { move(0.92 - 0.1 * (t - 14), 0.12) }
    }
}
