import Foundation
@_spi(Checks) import OceanKit

// The world's test-only entry points under the names the checks use (the butterfly writes are OceanKit's SPI).
extension MeadowWorld {
    func probeSignedOutside(x: Double, y: Double) -> Double { signedOutside(x, y) }
    func probeSendAway(_ b: Butterfly) { sendAway(b) }
    func probeStep(_ b: Butterfly) { stepFly(b, OceanClock.step) }
    func probeInGap(_ x: Double, _ y: Double) -> Bool { inGap(x, y) }
}
