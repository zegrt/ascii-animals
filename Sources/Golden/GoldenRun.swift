import CoreGraphics
import Foundation
import OceanKit

/// One golden case: a desk, a habitat and what happens to it, frame by frame (`GoldenMatrix` lists them).
public struct GoldenCase {
    /// `<group>/<id>`: the manifests' paths start with it.
    public var name: String
    public var settings: Settings
    /// The screens in global points, top-left origin.
    public var screens: [CGRect]
    public var seed: UInt64
    /// 60 Hz steps before the first frame, taken directly as `StillRenderer` and `FrameRecorder` take them.
    public var warmup: Int = 480
    /// `StillRenderer`'s settle: `settle()` first, and no warm-up for a canvas habitat.
    public var settle = false
    public var frames: Int = 1
    /// Display ticks (1/60 s, through each scene's clock) between frames.
    public var every: Int = 4
    public var scale: CGFloat = 1
    public var accent = SIMD3<Float>(0.2, 0.5, 1)
    public var script: GoldenScript.Kind? = nil
    /// Pointer events per second.
    public var inputHz: Int = 60
    /// Before frame n: new screens, new settings, or a held frame.
    public var changes: [Int: Change] = [:]
    public var sheet: (MeadowWorld.Sheet, Double)? = nil

    public enum Change { case screens([CGRect]), settings(Settings), hold }

    public var group: String { String(name.split(separator: "/")[0]) }
}

/// Runs a case the app's way: scenes laid out by `HabitatScene.arrange` on one `SceneDesk`, stepped by display ticks
/// through their clocks, the scripted pointer delivered between ticks. `frame` is called once per frame; OceanTool
/// renders the scenes there, the checks take `digests()` alone.
public final class GoldenRun {
    public let c: GoldenCase
    public private(set) var scenes: [HabitatScene] = []
    public let theme: ThemeParams
    private let desk = SceneDesk()
    private var settings: Settings
    private var tick = 0
    private var script: GoldenScript?
    private var nextSeed: UInt64
    /// Each sim drawn so far, kept so its number stays its own: its CPU state per screen is keyed by that number.
    private var sims: [HabitatSim] = []
    private var packs: [String: (seq: Int, u: UnsafeMutableRawPointer, fish: UnsafeMutablePointer<UInt8>)] = [:]
    private var canvases: [String: CellCanvas] = [:]

    public init(_ c: GoldenCase) {
        self.c = c
        settings = c.settings.sanitized()
        theme = ThemeParams.make(settings, systemIsDark: true, accent: c.accent)
        nextSeed = c.seed
        arrange(c.screens)
    }

    deinit { for p in packs.values { p.u.deallocate(); p.fish.deallocate() } }

    private func arrange(_ rects: [CGRect]) {
        let infos: [ScreenInfo] = rects.enumerated().map { ScreenInfo(id: $0.offset + 1, frame: $0.element, scale: 2) }
        scenes = HabitatScene.arrange(scenes, plans: SceneLayout.plan(infos, shared: settings.sharedOcean),
                                      settings: settings, fresh: false, desk: desk, seeds: { [unowned self] () -> UInt64 in
                                          defer { self.nextSeed += 1 }
                                          return self.nextSeed
                                      })
    }

    /// Each screen: its scene, id and area in the scene.
    public var views: [(scene: HabitatScene, id: Int, rect: CGRect)] {
        scenes.flatMap { s in s.plan.views.map { (s, $0.screenID, $0.rect) } }
    }

    /// `warm` runs on each of the warm-up's last 180 steps (the Ocean's wake), `frame` once per frame.
    public func run(warm: () -> Void = {}, frame: (Int) throws -> Void) rethrows {
        if let (sheet, z) = c.sheet, let m = scenes.first?.sim as? MeadowSim { m.world.showSheet(sheet, z: z) }
        let first: [HabitatSim] = scenes.map(\.sim)
        if c.settle { for s in first { s.settle() } }
        let total: Int = c.sheet != nil || (c.settle && settings.habitat != .ocean) ? 0 : max(1, c.warmup)
        for i in 0..<total {
            for s in first { s.step(OceanClock.step) }
            if i >= total - 180 { warm() }
        }
        if let kind = c.script, let sim = first.first { script = GoldenScript(kind, sim: sim) }
        for s in scenes { s.advance(to: 1000, speed: settings.speed) }
        for f in 0..<c.frames {
            switch c.changes[f] {
            case .screens(let rects)?: arrange(rects)
            case .settings(let s)?: change(s)
            case .hold?: for v in views { v.scene.sim.settle() }
            case nil: break
            }
            if case .hold? = c.changes[f] {} else { advance(ticks: c.every) }
            try frame(f)
        }
    }

    /// OceanDirector.settingsChanged without a dissolve: rebuilt when it must be, else in place.
    private func change(_ new: Settings) {
        let s = new.sanitized()
        if Habitats.needsRebuild(old: settings, new: s) {
            for scene in scenes { scene.rebuild(s) }
        } else {
            for scene in scenes { scene.sim.update(settings: s) }
        }
        settings = s
    }

    /// `n` display ticks, the pointer's events before each.
    private func advance(ticks n: Int) {
        for _ in 0..<n {
            tick += 1
            let t: Double = Double(tick) / 60
            script?.deliver(until: t, hz: c.inputHz)
            for s in scenes { s.advance(to: 1000 + t, speed: settings.speed) }
        }
    }

    /// One line per screen: `<case>/<frame>-<screen> <digest>`, the cells as the CPU hands them to the GPU (the
    /// Meadow's and the Web's `CellCanvas`, the Ocean's packed uniforms and fish grid).
    public func digests(frame f: Int) -> [String] {
        views.map { v in
            let grid = GridSpec.make(viewportSize: v.rect.size, cell: v.scene.plan.cell)
            if !sims.contains(where: { $0 === v.scene.sim }) { sims.append(v.scene.sim) }
            let serial: Int = sims.firstIndex { $0 === v.scene.sim }!
            let key = "\(serial)-\(v.id)-\(grid.cols)x\(grid.rows)"
            var d = GoldenDigest()
            if let ocean = v.scene.sim as? OceanSim {
                let n: Int = grid.cols * grid.rows * 4
                let p = packs[key] ?? (ocean.world.eventSeq, .allocate(byteCount: FrameLayout.bytes, alignment: 16), .allocate(capacity: n))
                p.u.initializeMemory(as: UInt8.self, repeating: 0, count: FrameLayout.bytes)
                p.fish.initialize(repeating: 0, count: n)
                let px = CGSize(width: v.rect.width * c.scale, height: v.rect.height * c.scale)
                let seq: Int = FramePacker.pack(world: ocean.world, viewport: v.rect, afterEventSeq: p.seq, grid: grid, pixelSize: px,
                                                scale: Float(c.scale), theme: theme, clearWake: packs[key] == nil,
                                                uniforms: p.u, fishGrid: p.fish)
                packs[key] = (seq, p.u, p.fish)
                d.add(UnsafeRawBufferPointer(start: p.u, count: FrameLayout.bytes))
                d.add(UnsafeRawBufferPointer(start: p.fish, count: n))
            } else if let painter = v.scene.sim as? CellPainter {
                let canvas = canvases[key] ?? CellCanvas(cols: grid.cols, rows: grid.rows)
                canvases[key] = canvas
                canvas.clear()
                painter.paint(viewport: v.rect, grid: grid, theme: theme, into: canvas)
                d.add(canvas)
            }
            return String(format: "%@/%04d-%d %016llx", c.name, f, v.id, d.h)
        }
    }
}

/// FNV-1a over bytes.
public struct GoldenDigest {
    public var h: UInt64 = 0xcbf2_9ce4_8422_2325
    public init() {}
    public mutating func add(_ b: UnsafeRawBufferPointer) { for x in b { h = (h ^ UInt64(x)) &* 0x100_0000_01b3 } }
    public mutating func add<T>(_ a: [T]) { a.withUnsafeBytes { add($0) } }
    /// Everything a canvas hands the GPU (the ground only when painted, so a canvas without one digests as before).
    public mutating func add(_ c: CellCanvas) {
        add(c.block); add(c.ink); add(c.glyph); add(c.overGlyph); add(c.overInk)
        add([c.background.x, c.background.y, c.background.z, c.gridColor.x, c.gridColor.y, c.gridColor.z, c.gridColor.w])
        if c.hasGround { add(c.ground) }
    }
}
