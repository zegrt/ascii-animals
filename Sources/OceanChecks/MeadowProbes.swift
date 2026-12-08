import Foundation
@_spi(Checks) import OceanKit

// Puts a butterfly into a chosen state, so a check can hold the exact case it tests.
extension MeadowWorld {
    func probeSignedOutside(x: Double, y: Double) -> Double { signedOutside(x, y) }

    /// At (x, y) flying at (vx, vy) pt/s, heading that way, its waypoint ahead.
    func probeFly(_ b: Butterfly, x: Double, y: Double, vx: Double, vy: Double) {
        if b.landed { takeOff(b) }
        releaseFlower(b)
        b.state = .fly
        b.goal = .none
        b.spiral = nil
        b.circleT = 0
        b.wait = 0
        b.entering = false
        b.leaving = false
        b.x = x
        b.y = y
        b.ux = vx
        b.uy = vy
        b.heading = atan2(vy, vx)
        b.turn = 0
        b.jink = 0
        b.boost = 0
        b.wx = x + vx * 10
        b.wy = y + vy * 10
        b.wpLeft = 10
    }

    /// Landed at (x, y), feeding on flower `id`.
    func probeLand(_ b: Butterfly, x: Double, y: Double, onFlower id: Int) {
        probeFly(b, x: x, y: y, vx: 0, vy: 0)
        b.goal = .nectar
        b.flower = id
        flowers.setBusy(id: id, by: b.id)
        land(b)
    }

    /// At (x, y) on its way down to flower `id`, close enough to settle.
    func probeApproach(_ b: Butterfly, x: Double, y: Double, flower id: Int) {
        probeFly(b, x: x, y: y, vx: 0, vy: 0)
        guard let i = flowers.index(of: id) else { return }
        goToFlower(b, i)
        b.tag = 1
        b.zs = 0.05
        b.z = 0.05
    }

    func probeSendAway(_ b: Butterfly) { sendAway(b) }
    func probeStep(_ b: Butterfly) { stepFly(b, OceanClock.step) }
    func probeInGap(_ x: Double, _ y: Double) -> Bool { inGap(x, y) }
}
