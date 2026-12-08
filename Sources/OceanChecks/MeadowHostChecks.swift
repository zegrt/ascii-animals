import CoreGraphics
import Foundation
import OceanKit

// The desk as the app's scene host lays it out (`HabitatScene.arrange`): displays attached, detached and resized,
// counts and line-ups changed live and while paused, never more than 12 butterflies across all screens, Ocean and
// Web left alone by changes that aren't theirs, and no allocation once warm.

/// A desk laid out by the scene host, with fixed seeds, stepped as `OceanDirector` steps it.
final class HostedDesk {
    let desk = SceneDesk()
    private(set) var scenes: [HabitatScene] = []
    private var seed: UInt64
    private(set) var settings: Settings

    init(_ screens: [ScreenInfo], shared: Bool, _ s: Settings, seed: UInt64) {
        self.seed = seed - 1
        settings = s.sanitized()
        arrange(screens, shared: shared)
    }

    func arrange(_ screens: [ScreenInfo], shared: Bool) {
        scenes = HabitatScene.arrange(scenes, plans: SceneLayout.plan(screens, shared: shared), settings: settings, fresh: false,
                                      desk: desk, seeds: { [unowned self] in self.seed += 1; return self.seed })
    }

    func update(_ s: Settings) {
        settings = s.sanitized()
        for sc in scenes { sc.sim.update(settings: settings) }
    }

    func held() { for sc in scenes { sc.sim.settle() } }
    func step(only: Int? = nil) { for (i, sc) in scenes.enumerated() where only == nil || only == i { sc.sim.step(OceanClock.step) } }

    /// Display frames, each scene advanced to the link's timestamp as the app does (one step per 1/60 s).
    private var clock = 0
    func frames(_ n: Int, only: Int? = nil) {
        for _ in 0..<n {
            clock += 1
            for (i, sc) in scenes.enumerated() where only == nil || only == i { sc.advance(to: 1000 + Double(clock) / 60, speed: settings.speed) }
        }
    }

    var meadows: [MeadowSim] { scenes.compactMap { $0.sim as? MeadowSim } }
    var drawn: [Int] { meadows.map { (m: MeadowSim) -> Int in m.world.flies.count } }
    var staying: [Int] { meadows.map { (m: MeadowSim) -> Int in m.world.flies.filter { !$0.leaving }.count } }
}

private func screen(_ id: Int, _ x: Double, _ y: Double, _ w: Double, _ h: Double) -> ScreenInfo {
    ScreenInfo(id: id, frame: CGRect(x: x, y: y, width: w, height: h), scale: 2)
}

private let monitor: ScreenInfo = screen(1, 0, 0, 2560, 1440)
private let laptop: ScreenInfo = screen(2, 375, 1440, 1800, 1169)
private let third: ScreenInfo = screen(3, 2560, 0, 1920, 1080)

private func meadow(_ count: Int = 7, _ kinds: [ButterflyKind]? = nil) -> Settings {
    var s = Settings.defaults
    s.habitat = .meadow
    s.meadowCount = count
    if let kinds { s.meadowButterflies = kinds }
    return s
}

private func shares(_ count: Int, _ screens: [ScreenInfo]) -> [Int] {
    MeadowTuning.areaCountShares(count, screens: screens.map { (s: ScreenInfo) -> CGSize in s.frame.size })
}

/// Steps `d` until every scene stays at and draws `want` with nobody leaving or coming, failing if the desk ever
/// draws more than 12 or it hasn't settled within `seconds`.
private func settle(_ d: HostedDesk, to want: [Int], within seconds: Double, _ what: String) throws {
    for i in 0..<Int(seconds * 60) {
        try expect(d.drawn.reduce(0, +) <= 12, "\(what): \(d.drawn) drawn at step \(i)")
        let calm: Bool = d.meadows.allSatisfy { (m: MeadowSim) -> Bool in m.world.flies.allSatisfy { !$0.leaving && $0.wait <= 0 && !$0.entering } }
        if d.staying == want && d.drawn == want && calm { return }
        d.step()
    }
    throw CheckFailure(detail: "\(what): staying \(d.staying), drawn \(d.drawn) after \(seconds) s, want \(want)")
}

func meadowHostChecks() {
    check("meadowHostHoldsTwelve", meadowHostHoldsTwelve)
    check("meadowHostHeldFrame", meadowHostHeldFrame)
    check("meadowHostLeavesOceanAndWeb", meadowHostLeavesOceanAndWeb)
    check("meadowHostLineUps", meadowHostLineUps)
    check("meadowHostAllocatesNothing", meadowHostAllocatesNothing)
}

/// Attach, a third display mid-change, detach, resize, count changes, more displays than places and a line-up change
/// across one scene: never more than 12 drawn on any step, each change settling at the desk's shares.
private func meadowHostHoldsTwelve() throws {
    let d = HostedDesk([monitor], shared: false, meadow(), seed: 11)
    try settle(d, to: [12], within: 5, "the monitor alone")
    for _ in 0..<300 { d.step() }
    d.arrange([monitor, laptop], shared: false)
    for _ in 0..<30 { d.step(); try expect(d.drawn.reduce(0, +) <= 12, "attach: \(d.drawn)") }
    d.arrange([monitor, laptop, third], shared: false)
    try settle(d, to: shares(7, [monitor, laptop, third]), within: 120, "three displays")
    d.arrange([monitor], shared: false)
    try settle(d, to: [12], within: 120, "detached")
    let small: ScreenInfo = screen(1, 0, 0, 1920, 1080), smallLaptop: ScreenInfo = screen(2, 0, 1080, 1800, 1169)
    d.arrange([small, smallLaptop], shared: false)
    try settle(d, to: shares(7, [small, smallLaptop]), within: 120, "attached and resized")
    for n in [12, 3] {
        d.update(meadow(n))
        try settle(d, to: shares(n, [small, smallLaptop]), within: 120, "count \(n)")
    }
    for n in [1, 7, 12] {
        for count in [12, 13, 20] {
            let got: [Int] = MeadowTuning.areaCountShares(n, screens: Array(repeating: CGSize(width: 1440, height: 900), count: count))
            try expect(got.reduce(0, +) <= 12 && got.allSatisfy { $0 >= (count == 12 ? 1 : 0) }, "count \(n) on \(count) displays: \(got)")
        }
    }
    let wall: [ScreenInfo] = (0..<13).map { (i: Int) -> ScreenInfo in screen(i + 1, Double(i) * 1440, 0, 1440, 900) }
    let w = HostedDesk(wall, shared: false, meadow(), seed: 61)
    try settle(w, to: shares(7, wall), within: 30, "13 displays")
    try expect(w.drawn.reduce(0, +) == 12, "13 displays: \(w.drawn)")
    let one = HostedDesk([monitor, laptop], shared: true, meadow(), seed: 21)
    try settle(one, to: [12], within: 5, "one scene")
    for _ in 0..<180 { one.step() }
    one.update(meadow(5, [.morpho]))
    try settle(one, to: [12], within: 120, "Blue Morphos across the desk")
    try expect(one.meadows[0].world.flies.allSatisfy { $0.kind == .morpho }, "not all Blue Morphos across the desk")
}

/// A held frame finishes a change at once (a line-up change, a display attached while paused) and changes nothing
/// else; after a display change a paused desk owes one held frame, a covered one none, a Low Power still one.
private func meadowHostHeldFrame() throws {
    let d = HostedDesk([monitor, laptop], shared: false, meadow(), seed: 31)
    try settle(d, to: [8, 4], within: 5, "fresh")
    for _ in 0..<180 { d.step() }
    d.update(meadow(5, [.morpho]))
    d.held()
    let want: [Int] = shares(5, [monitor, laptop])
    let kinds: [ButterflyKind] = d.meadows.flatMap { (m: MeadowSim) -> [ButterflyKind] in m.world.flies.map(\.kind) }
    try expect(d.drawn == want && d.staying == want && kinds.allSatisfy { $0 == .morpho }, "a paused line-up change: \(d.drawn), \(kinds)")
    func places() -> [Double] { d.meadows.flatMap { (m: MeadowSim) -> [Double] in m.world.flies.flatMap { [$0.x, $0.y] } } }
    let before = places()
    d.held()
    try expect(before == places(), "a held frame moved butterflies with nothing to finish")
    let p = HostedDesk([monitor], shared: false, meadow(), seed: 41)
    for _ in 0..<180 { p.step() }
    p.arrange([monitor, laptop], shared: false)
    p.held()
    try expect(p.drawn == [8, 4] && p.staying == [8, 4], "attached while paused: drawn \(p.drawn), staying \(p.staying)")
    let cases: [(RunMode, Bool, Bool, Bool)] = [(.paused, true, true, true), (.paused, false, false, false), (.still, false, true, true),
                                                (.live(fps: 30), false, false, true)]
    for (mode, userPaused, owes, runs) in cases {
        let pending: Bool = HeldFrame.stillPending(afterDisplayChange: mode, was: false, userPaused: userPaused)
        let link: (stillPending: Bool, running: Bool) = HeldFrame.link(mode, stillPending: pending, userPaused: userPaused)
        try expect(link.stillPending == owes && link.running == runs, "\(mode), paused \(userPaused): \(link)")
    }
    // A still owed from before the change stays owed while paused, and is dropped when covered.
    let kept: Bool = HeldFrame.stillPending(afterDisplayChange: .paused, was: true, userPaused: false)
    let covered: (stillPending: Bool, running: Bool) = HeldFrame.link(.paused, stillPending: kept, userPaused: false)
    try expect(kept && !covered.stillPending && !covered.running, "an owed still: kept \(kept), covered \(covered)")
}

/// What the Ocean and the Web show of their state: fish and sharks; the painted cells.
private func fingerprint(_ sim: HabitatSim) -> [Double] {
    if let o = sim as? OceanSim { return o.world.fish.flatMap { [$0.x, $0.y, $0.vx, $0.vy] } + o.world.sharks.flatMap { $0.nodes } }
    guard let p = sim as? CellPainter else { return [] }
    let r = CGRect(x: 0, y: 0, width: 2560, height: 1440)
    let g = GridSpec.make(viewportSize: r.size, cell: GridSpec.cell(forWidth: 2560))
    let c = CellCanvas(cols: g.cols, rows: g.rows)
    p.paint(viewport: r, grid: g, theme: ThemeParams.make(Settings.defaults, systemIsDark: true, accent: .zero), into: c)
    var h: UInt64 = 0xcbf2_9ce4_8422_2325
    func add<T>(_ a: [T]) { a.withUnsafeBytes { b in for x in b { h = (h ^ UInt64(x)) &* 0x100_0000_01b3 } } }
    add(c.block); add(c.ink); add(c.glyph); add(c.overGlyph); add(c.overInk)
    return [Double(h >> 32), Double(h & 0xffff_ffff)]
}

/// Each screen its own scene: a peer display attached, resized and detached never rebuilds or changes the monitor's
/// Ocean or Web, which matches a twin on a desk where nothing happened.
private func meadowHostLeavesOceanAndWeb() throws {
    for kind in [HabitatKind.ocean, .web] {
        var s = Settings.defaults
        s.habitat = kind
        let d = HostedDesk([monitor], shared: false, s, seed: 51), twin = HostedDesk([monitor], shared: false, s, seed: 51)
        let sim: HabitatSim = d.scenes[0].sim
        func run(_ n: Int, _ what: String) throws {
            for _ in 0..<n { d.step(only: 0); twin.step() }
            try expect(d.scenes[0].sim === sim && fingerprint(sim) == fingerprint(twin.scenes[0].sim), "\(kind) \(what): the monitor's scene changed")
        }
        try run(120, "before")
        d.arrange([monitor, laptop], shared: false)
        try run(300, "attach")
        d.arrange([monitor, screen(2, 375, 1440, 1512, 982)], shared: false)
        try run(120, "peer resized")
        d.arrange([monitor], shared: false)
        try run(300, "detach")
    }
}

/// A fresh scene's species split is the line-up's as Settings advertises it, on any seed; a reopened About takes a new
/// line-up (a live scene takes it in place); the "New" badge shows only to someone upgrading from before 3.1,
/// decided once.
private func meadowHostLineUps() throws {
    var lineUps: [([ButterflyKind], Int)] = MeadowLineUp.all.map { ($0.butterflies, $0.count) }
    lineUps.append(([.monarch, .white], 7))
    for (on, count) in lineUps {
        for seed in UInt64(1)...UInt64(12) {
            let flies = HostedDesk([screen(1, 0, 0, 1800, 1169)], shared: false, meadow(count, on), seed: seed).meadows[0].world.flies
            let got: [Int] = on.map { (k: ButterflyKind) -> Int in flies.filter { $0.kind == k }.count }
            try expect(got == MeadowLineUp.shares(on, count: count).map(\.count), "\(on), seed \(seed): \(got)")
        }
    }
    let mixed = meadow(7, ButterflyKind.allCases)
    var morphos = mixed, faster = mixed, ocean = Settings.defaults
    MeadowLineUp.all[2].apply(to: &morphos)
    faster.speed = 1.5
    ocean.meadowButterflies = [.morpho]
    try expect(!Habitats.needsRebuild(old: mixed, new: morphos) && Habitats.needsFreshLook(old: mixed, new: morphos), "a line-up change")
    try expect(!Habitats.needsFreshLook(old: mixed, new: faster) && !Habitats.needsFreshLook(old: Settings.defaults, new: ocean), "a fresh look")
    let fresh: Arrival = Arrival.decide(stored: nil, savedSettings: false, onboarded: false, handedOver: false)
    try expect(fresh == .since31 && !fresh.meadowIsNew(Settings.defaults), "a fresh install is \(fresh)")
    let traces: [(Bool, Bool, Bool)] = [(true, false, false), (false, true, false), (false, false, true)]
    for (saved, onboarded, handedOver) in traces {
        let a: Arrival = Arrival.decide(stored: nil, savedSettings: saved, onboarded: onboarded, handedOver: handedOver)
        try expect(a == .before31, "an upgrade (\(saved), \(onboarded), \(handedOver)) is \(a)")
    }
    let later: Arrival = Arrival.decide(stored: fresh.rawValue, savedSettings: true, onboarded: true, handedOver: false)
    let upgrade: Arrival = .before31
    try expect(later == .since31 && upgrade.meadowIsNew(Settings.defaults) && !upgrade.meadowIsNew(meadow().sanitized()), "the badge")
}

/// Once warm, a hosted desk steps without allocating: one scene across it, one per screen, and a scene whose
/// newcomers wait for room while another screen's leavers are still drawn (that screen's steps paused, as a covered
/// screen's are).
private func meadowHostAllocatesNothing() throws {
    let side: ScreenInfo = screen(2, 2560, 0, 1800, 1169)
    var bad: [String] = []
    for shared in [true, false] {
        let d = HostedDesk([monitor, side], shared: shared, meadow(), seed: 61)
        d.frames(600)
        guard let n = allocations({ d.frames(600) }) else { print("  (allocator not watchable here: skipped)"); return }
        if n > 0 { bad.append("shared \(shared): \(n) (\(allocationSites()))") }
    }
    let d = HostedDesk([monitor, side], shared: false, meadow(), seed: 61)
    d.frames(600)
    try expect(d.drawn == [8, 4], "before the swap: \(d.drawn)")
    d.arrange([screen(1, 0, 0, 1800, 1169), screen(2, 1800, 0, 2560, 1440)], shared: false)
    d.frames(120, only: 1)
    let n: Int = allocations({ d.frames(600, only: 1) }) ?? 0
    try expect(d.drawn == [8, 4] && d.staying == [4, 4], "the wait did not last: drawn \(d.drawn), staying \(d.staying)")
    if n > 0 { bad.append("waiting for room: \(n) (\(allocationSites()))") }
    try expect(bad.isEmpty, bad.joined(separator: "; "))
}
