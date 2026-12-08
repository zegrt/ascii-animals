import CoreGraphics
import Foundation

/// The Meadow habitat (the sketch at Tools/meadow-sketch/meadow.html): its world and painter behind `HabitatSim`. The
/// app's settings choose the species, the laptop count (scaled by area) and landing on a still pointer.
public final class MeadowSim: CellPainter {
    public private(set) var world: MeadowWorld
    private let painter = MeadowPainter()
    private let seed: Int32
    private var tuning: MeadowTuning
    public private(set) var stepCount = 0
    private var laidOut = false
    /// The desk this scene sits on in the app (`HabitatScene.arrange`); nil alone (OceanTool, the previews).
    private weak var desk: SceneDesk?
    private var deskIndex = 0

    public init(settings: Settings, seed: UInt64, tuning: MeadowTuning = .director) {
        self.seed = Int32(truncatingIfNeeded: seed)
        let t = MeadowSim.tuning(tuning, settings)
        self.tuning = t
        world = MeadowWorld(terrain: Terrain(rects: []), cell: CGSize(width: 13, height: 19), tuning: t, seed: self.seed)
        world.speed = settings.speed
    }

    /// `base` with the app's settings: the species, the laptop count scaled by area, landing while the pointer plays.
    public static func tuning(_ base: MeadowTuning, _ s: Settings) -> MeadowTuning {
        var t = base
        let c = s.sanitized()
        t.species = ButterflyKind.allCases.map { c.meadowButterflies.contains($0) }
        t.count = c.meadowCount
        t.cursorLand = s.interaction
        return t
    }

    public var kind: HabitatKind { .meadow }
    public var time: Double { world.time }

    /// The sketch's `start` on the first layout, its `resize` after.
    public func layout(terrain: Terrain, cell: CGSize, settings: Settings) {
        if !laidOut {
            world = MeadowWorld(terrain: terrain, cell: cell, tuning: tuning, seed: seed, countLimit: countLimit,
                                room: { [weak self] in self?.room ?? MeadowTuning.areaCountLimit })
            laidOut = true
        } else {
            world.layout(terrain: terrain, cell: cell)
        }
        world.speed = settings.speed
    }

    /// This scene's place on the desk: each screen its own scene holds its share of the 12, taken the sketch's way.
    public func share(desk: SceneDesk, index: Int) {
        self.desk = desk
        deskIndex = index
        applyCountLimit()
    }

    /// The most this scene holds: 12, or its screen's share of the desk's 12.
    var countLimit: Int {
        guard let screens = desk?.screens, screens.count > 1, screens.indices.contains(deskIndex) else {
            return MeadowTuning.areaCountLimit
        }
        return MeadowTuning.areaCountShares(tuning.count, screens: screens)[deskIndex]
    }

    /// The desk's other Meadow scenes (none alone).
    private var others: [MeadowSim] {
        guard let desk else { return [] }
        return desk.sims.compactMap { (s: HabitatSim) -> MeadowSim? in s === self ? nil : s as? MeadowSim }
    }

    /// The desk's 12 less every butterfly its other scenes draw, leaving ones included ("never more than 12 across all
    /// screens"). Asked every step while newcomers wait, so it allocates nothing.
    var room: Int {
        var drawn = 0
        desk?.forEachSim { (s: HabitatSim) in
            if s !== self, let m = s as? MeadowSim { drawn += m.world.flies.count }
        }
        return max(0, MeadowTuning.areaCountLimit - drawn)
    }

    private func applyCountLimit() {
        let limit = countLimit
        guard world.countLimit != limit else { return }
        world.countLimit = limit
        if laidOut { world.syncFlies() }
    }

    public func step(_ dt: Double) {
        world.step(dt)
        stepCount += 1
    }

    public func pointerMoved(_ x: Double, _ y: Double) { world.pointerMoved(x: x, y: y) }
    public func pointerLeft() { world.pointerLeft() }
    public func pointerDown(_ x: Double, _ y: Double) { world.pointerDown(x: x, y: y) }

    /// The speed, and a new line-up the sketch's way (spares leave, newcomers fly in).
    public func update(settings: Settings) {
        world.speed = settings.speed
        let t = MeadowSim.tuning(tuning, settings)
        guard t != tuning else { return }
        tuning = t
        world.tuning = t
        world.countLimit = countLimit
        if laidOut { world.syncFlies() }
    }

    /// A held frame (pause, Low Power, Reduce Motion): a change on its way finishes at once across the desk, so a paused
    /// line-up change shows the new line-up, never more than 12. Otherwise nothing.
    public func settle() {
        let all: [MeadowSim] = [self] + others
        var any = false
        for m in all where m.world.dropInTransit() { any = true }
        if !any && !all.contains(where: { $0.world.shortOfCount }) { return }
        for m in all { m.world.fillAtOnce() }
    }

    public func paint(viewport: CGRect, grid: GridSpec, theme: ThemeParams, into canvas: CellCanvas) {
        painter.paint(world, viewport: viewport, grid: grid, theme: theme, into: canvas)
    }

    /// The blit copies the whole cached ground in (`MeadowFrame.blit`); nothing draws an overlay.
    public var fillsGround: Bool { true }
    public var drawsOverlay: Bool { false }
}
