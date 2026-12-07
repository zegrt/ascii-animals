import CoreGraphics
import CryptoKit
import Foundation
import Golden
import ImageIO
import OceanKit
import UniformTypeIdentifiers

/// `OceanTool golden <dir>`: renders the golden cases (Golden's `GoldenMatrix`) on the GPU and writes, per group,
/// `<group>.png.sha256` (each frame's PNG and its SHA-256) and `<group>.cpu` (each frame's CPU digest). The PNGs
/// themselves are written only with `keep`. Tools/golden.sh compares the manifests with Fixtures/golden.
enum GoldenFrames {
    static func run(out dir: URL, groups: [String], quick: Bool, keep: Bool) throws {
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        for group in groups {
            var png = "", cpu = "# \(ProcessInfo.processInfo.operatingSystemVersionString)\n"
            for c in quick ? GoldenMatrix.quick(group) : GoldenMatrix.full(group) {
                let run = GoldenRun(c)
                var recs: [(sim: HabitatSim, plan: ScenePlan, rec: SceneRecorder)] = []
                func recorders() throws -> [SceneRecorder] {
                    try run.scenes.map { s in
                        if let r = recs.first(where: { $0.sim === s.sim && $0.plan == s.plan }) { return r.rec }
                        let r = try SceneRecorder(habitat: s.sim, viewports: s.plan.views.map(\.rect), cell: s.plan.cell,
                                                  scale: c.scale, theme: run.theme)
                        recs.append((s.sim, s.plan, r))
                        return r
                    }
                }
                _ = try recorders()
                try run.run(warm: { for r in recs { r.rec.advanceWake() } }) { f in
                    let images: [CGImage] = try recorders().flatMap { try $0.capture() }
                    for (img, v) in zip(images, run.views) {
                        let data = NSMutableData()
                        guard let dest = CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil) else { continue }
                        CGImageDestinationAddImage(dest, img, nil)
                        guard CGImageDestinationFinalize(dest) else { throw RenderError(description: "no PNG") }
                        let path = String(format: "%@/%04d-%d.png", c.name, f, v.id)
                        png += path + " " + SHA256.hash(data: data as Data).map { String(format: "%02x", $0) }.joined() + "\n"
                        if keep {
                            let url = dir.appendingPathComponent(path)
                            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
                            try (data as Data).write(to: url)
                        }
                    }
                    cpu += run.digests(frame: f).joined(separator: "\n") + "\n"
                }
            }
            try png.write(to: dir.appendingPathComponent("\(group).png.sha256"), atomically: true, encoding: .utf8)
            try cpu.write(to: dir.appendingPathComponent("\(group).cpu"), atomically: true, encoding: .utf8)
            print("\(group): \(png.split(separator: "\n").count) frames")
        }
    }
}
