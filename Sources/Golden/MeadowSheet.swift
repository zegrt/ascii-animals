import Foundation
@_spi(Checks) import OceanKit

// The sketch's sheets (Tools/meadow-sketch/meadow.html, `?sheet=`): a look at every flower and every wing, for the
// tool and the golden frames.
extension MeadowWorld {
    public enum Sheet: String, Sendable { case flowers, flies }

    /// One bloom of each kind, grown, at the sketch's places; or each species at four wing phases at height `z`. Draws
    /// on the meadow's stream after the opening, as the sketch does. One screen.
    public func showSheet(_ sheet: Sheet, z: Double = 0.5) {
        guard let r = flowers.terrain.rects.first else { return }
        let minX = Double(r.minX), minY = Double(r.minY), W = Double(r.width), H = Double(r.height)
        setFlies([])
        flowers.showOnly([])
        switch sheet {
        case .flowers:
            var list: [Flower] = []
            for (i, k) in FlowerKind.allCases.enumerated() {
                let x: Double = minX + W * (0.14 + 0.24 * Double(i % 4)), y: Double = minY + H * (i < 4 ? 0.28 : 0.72)
                var f = flowers.make(k, x: x, y: y, grown: true, rng: simRandom)
                f.radius = k.spec.r * breeze.unit * MeadowTuning.flowerSize * 1.05
                list.append(f)
            }
            flowers.showOnly(list)
        case .flies:
            let phases: [Double] = [0, 1.2, 2.2, 3.4]
            for (j, k) in ButterflyKind.allCases.enumerated() {
                for (i, ph) in phases.enumerated() {
                    let b = makeFly(k, edge: false)
                    b.x = minX + W * (0.13 + 0.25 * Double(i))
                    b.y = minY + H * (0.13 + 0.245 * Double(j))
                    b.heading = -Double.pi / 2 + (j % 2 == 1 ? 0.5 : -0.3)
                    b.phase = ph
                    b.stroke = b.sp.mid + b.sp.amp * cos(ph)
                    b.z = z
                    b.zs = z
                    setFlies(flies + [b])
                }
            }
        }
    }
}
