import CoreGraphics
import Foundation
import OceanKit

/// The host's decisions over time, offscreen: `OceanDirector`'s rules (apply, screensChanged, settingsChanged, tick,
/// the pointer) restated on OceanKit's own parts (`PowerPolicy`, `HeldFrame`, `Dissolve`, `HabitatScene.arrange`,
/// `PointerRouter`), stepped through scripted sequences. Each step traces one line: the mode, each screen's link
/// (running, still owed, frames drawn and held), the scenes and their butterflies, the pointer's target.
/// Not covered: AppKit itself (windows, occlusion notices, display links, drawables, presentation); the live session.
public final class GoldenHost {
    public enum Event {
        case screens([CGRect]), power((inout PowerInputs) -> Void, String), settings((inout Settings) -> Void, String)
        case covered(Int, Bool), frames(Int), pointer(CGPoint, EventWindow), click(CGPoint)
    }

    private struct Screen { var id: Int; var rect: CGRect; var running = false, pending = false, visible = true, presented = false
                            var drawn = 0, held = 0 }

    private var inputs = PowerInputs()
    private var settings: Settings
    private var screens: [Screen] = []
    private var scenes: [HabitatScene] = []
    private let desk = SceneDesk()
    private var mode: RunMode = .paused
    private var dissolve: DissolveRun?
    private var pointerOn = false
    private var started = false
    private var t: Double = 1000
    private var seed: UInt64 = 20
    private var lastTarget = "-"
    public private(set) var trace: [String] = []

    public init(_ s: Settings, _ rects: [CGRect]) {
        settings = s.sanitized()
        screensChanged(rects)
        apply(PowerPolicy.mode(inputs))
        started = true
        log("start")
    }

    public func run(_ events: [Event]) -> [String] {
        for e in events {
            for i in screens.indices { screens[i].drawn = 0; screens[i].held = 0 }
            switch e {
            case .screens(let r): screensChanged(r); log("screens \(r.map { "\(Int($0.width))x\(Int($0.height))" })")
            case .power(let edit, let what):
                var i = inputs
                edit(&i)
                if i != inputs { inputs = i; apply(PowerPolicy.mode(inputs)) }
                log(what)
            case .settings(let edit, let what):
                var s = settings
                edit(&s)
                settingsChanged(s.sanitized())
                log(what)
            case .covered(let id, let covered):
                if let i = screens.firstIndex(where: { $0.id == id }) { screens[i].visible = !covered }
                // OceanDirector.visibilityChanged: the inputs, then apply whether or not they changed.
                inputs.anyWindowVisible = screens.contains { $0.visible || !$0.presented }
                apply(PowerPolicy.mode(inputs))
                log("screen \(id) \(covered ? "covered" : "uncovered")")
            case .frames(let n): frames(n); log("\(n) ticks")
            case .pointer(let p, let w): route(p, w, down: false); log("pointer \(Int(p.x)),\(Int(p.y)) \(w)")
            case .click(let p): route(p, .desktop, down: true); log("click \(Int(p.x)),\(Int(p.y))")
            }
        }
        return trace
    }

    private func log(_ what: String) {
        let link: String = screens.map { s in
            "\(s.id):\(live(s) ? "R" : "-")\(s.pending ? "P" : "-")\(s.visible ? "" : "c") \(s.drawn)/\(s.held)"
        }.joined(separator: " ")
        let flies: [String] = scenes.map { s in
            let ids: String = s.plan.views.map { "\($0.screenID)" }.joined(separator: "+")
            return (s.sim as? MeadowSim).map { "\(ids)=\($0.world.flies.count)" } ?? "\(ids)=\(s.sim.kind)"
        }
        trace.append("\(what) | \(mode) ptr \(pointerOn ? "on" : "off") \(lastTarget) | \(link) | \(flies.joined(separator: " "))\(dissolve == nil ? "" : " dissolving")")
    }

    private func live(_ s: Screen) -> Bool { s.running && (s.visible || !s.presented) }

    private func apply(_ m: RunMode) {
        mode = m
        if dissolve != nil, !Dissolve.shouldAnimate(m) {
            if let d = dissolve, !d.swapped { for s in scenes { s.rebuild(settings) } }
            dissolve = nil
            if Dissolve.drawsStillNow(m, userPaused: inputs.userPaused) { for i in screens.indices { screens[i].pending = true } }
        }
        for i in screens.indices {
            let link = HeldFrame.link(m, stillPending: screens[i].pending, userPaused: inputs.userPaused)
            screens[i].pending = link.stillPending
            screens[i].running = link.running
        }
        if case .live = m { pointerOn = settings.interaction } else { pointerOn = false }
    }

    private func screensChanged(_ rects: [CGRect]) {
        let infos: [ScreenInfo] = rects.enumerated().map { ScreenInfo(id: $0.offset + 1, frame: $0.element, scale: 2) }
        scenes = HabitatScene.arrange(scenes, plans: SceneLayout.plan(infos, shared: settings.sharedOcean), settings: settings,
                                      fresh: false, desk: desk, seeds: { [unowned self] () -> UInt64 in
                                          self.seed += 1
                                          return self.seed
                                      })
        screens = infos.map { i in screens.first { $0.id == i.id }.map { var s = $0; s.rect = i.frame; return s } ?? Screen(id: i.id, rect: i.frame) }
        let next: RunMode = mode == .paused ? PowerPolicy.mode(inputs) : mode
        if started {
            for i in screens.indices {
                screens[i].pending = HeldFrame.stillPending(afterDisplayChange: next, was: screens[i].pending, userPaused: inputs.userPaused)
            }
        }
        apply(next)
    }

    private func settingsChanged(_ new: Settings) {
        let old = settings
        settings = new
        var i = inputs
        i.userPaused = new.paused
        i.lowPowerAnimates = new.lowPowerAnimates
        if i != inputs { inputs = i; apply(PowerPolicy.mode(inputs)) }
        if old.habitat != new.habitat, Dissolve.shouldAnimate(mode) {
            if dissolve == nil { dissolve = DissolveRun(start: t) } else { dissolve?.restart(at: t) }
        } else if Habitats.needsRebuild(old: old, new: new) {
            if !(dissolve.map { !$0.swapped } ?? false) { for s in scenes { s.rebuild(new) } }
        } else {
            for s in scenes { s.sim.update(settings: new) }
        }
        if Dissolve.drawsStillNow(mode, userPaused: inputs.userPaused) {
            for i in screens.indices { screens[i].pending = true; screens[i].running = true }
        }
        if case .live = mode { pointerOn = new.interaction }
    }

    /// `n` display ticks at the mode's rate: each running link draws as `OceanDirector.tick` does.
    private func frames(_ n: Int) {
        var fps: Int = PowerPolicy.economyFPS
        if case .live(let f) = mode { fps = f }
        for _ in 0..<n {
            t += 1 / Double(fps)
            for i in screens.indices where live(screens[i]) {
                if var d = dissolve {
                    let f = d.frame(at: t)
                    dissolve = f.done ? nil : d
                    if f.swap { for s in scenes { s.rebuild(settings) } }
                }
                guard let scene = scenes.first(where: { $0.screenIDs.contains(screens[i].id) }) else { continue }
                if screens[i].pending {
                    scene.sim.settle()
                    screens[i].held += 1
                    screens[i].pending = false
                    screens[i].running = false
                } else {
                    scene.advance(to: t, speed: settings.speed)
                    screens[i].drawn += 1
                }
                screens[i].presented = true
            }
        }
    }

    /// `PointerMonitor` and `OceanDirector.pointerMoved` / `pointerDown`: routed only while the pointer plays.
    private func route(_ p: CGPoint, _ w: EventWindow, down: Bool) {
        guard pointerOn else { lastTarget = "-"; return }
        let vps: [Viewport] = screens.map { Viewport(id: $0.id, rect: $0.rect) }
        let target = PointerRouter.route(p, eventWindow: w, occluders: { [] }, viewports: vps)
        lastTarget = target.map { "\($0.viewportID)@\(Int($0.local.x)),\(Int($0.local.y))" } ?? "none"
        let hit = target.flatMap { tg in scenes.first { $0.screenIDs.contains(tg.viewportID) }.map { s -> (HabitatScene, Double, Double) in
            let r = s.rect(for: tg.viewportID)!
            return (s, Double(r.minX + tg.local.x), Double(r.minY + tg.local.y))
        } }
        if down {
            if let (s, x, y) = hit { s.sim.pointerDown(x, y) }
            return
        }
        for s in scenes { if let hit, hit.0 === s { s.sim.pointerMoved(hit.1, hit.2) } else { s.sim.pointerLeft() } }
    }
}

/// The timelines the checks and `Tools/golden.sh` run.
public enum GoldenTimelines {
    static let monitor = CGRect(x: 0, y: 0, width: 2560, height: 1440)
    static let laptop = CGRect(x: 375, y: 1440, width: 1800, height: 1169)

    static func meadow(shared: Bool) -> Settings {
        var s = Settings.defaults
        s.habitat = .meadow
        s.sharedOcean = shared
        return s
    }

    public static let all: [(String, () -> [String])] = [
        ("screen-removed-and-returned", {
            GoldenHost(meadow(shared: false), [monitor, laptop]).run([
                .frames(60), .screens([monitor]), .frames(60), .screens([monitor, laptop]), .frames(120),
                .settings({ $0.paused = true }, "user pause"), .frames(4), .screens([monitor]), .frames(4),
                .screens([monitor, laptop]), .frames(4), .settings({ $0.paused = false }, "resume"), .frames(30),
            ])
        }),
        ("pause-resume-and-covered", {
            GoldenHost(meadow(shared: true), [monitor, laptop]).run([
                .frames(30), .settings({ $0.paused = true }, "user pause"), .frames(10),
                .settings({ $0.meadowCount = 3 }, "line-up while paused"), .frames(10),
                .settings({ $0.paused = false }, "resume"), .frames(30), .covered(1, true), .frames(10), .covered(2, true),
                .frames(10), .power({ $0.screenLocked = true }, "lock"), .frames(5), .covered(1, false), .covered(2, false),
                .power({ $0.screenLocked = false }, "unlock"), .frames(30),
            ])
        }),
        ("low-power-and-reduce-motion", {
            GoldenHost(meadow(shared: false), [monitor, laptop]).run([
                .frames(30), .power({ $0.lowPowerMode = true }, "low power on"), .frames(10),
                .settings({ $0.meadowCount = 12 }, "line-up in a still"), .frames(10), .screens([monitor]), .frames(10),
                .power({ $0.lowPowerMode = false }, "low power off"), .frames(30), .power({ $0.onBattery = true }, "battery"),
                .frames(30), .power({ $0.reduceMotion = true }, "reduce motion on"), .frames(10),
                .settings({ $0.lowPowerAnimates = true }, "low power animates"), .frames(10),
                .power({ $0.reduceMotion = false }, "reduce motion off"), .frames(30),
                .power({ $0.lowPowerMode = true }, "low power, animating"), .frames(30),
            ])
        }),
        ("pointer-leaves-and-returns", {
            GoldenHost(meadow(shared: false), [CGRect(x: 0, y: 0, width: 1800, height: 1169), CGRect(x: 1900, y: 0, width: 1800, height: 1169)]).run([
                .frames(30), .pointer(CGPoint(x: 900, y: 600), .desktop), .frames(4), .pointer(CGPoint(x: 1850, y: 600), .desktop),
                .frames(4), .pointer(CGPoint(x: 2000, y: 600), .unknown), .click(CGPoint(x: 2100, y: 500)), .frames(4),
                .pointer(CGPoint(x: 2000, y: 600), .window), .frames(4), .settings({ $0.interaction = false }, "pointer off"),
                .pointer(CGPoint(x: 500, y: 500), .desktop), .settings({ $0.interaction = true }, "pointer on"),
                .pointer(CGPoint(x: 500, y: 500), .desktop), .power({ $0.reduceMotion = true }, "reduce motion on"),
                .pointer(CGPoint(x: 600, y: 500), .desktop), .power({ $0.reduceMotion = false }, "reduce motion off"),
                .pointer(CGPoint(x: 600, y: 500), .desktop), .frames(4),
            ])
        }),
        ("habitat-switch", {
            var s = meadow(shared: true)
            s.habitat = .ocean
            return GoldenHost(s, [monitor, laptop]).run([
                .frames(30), .settings({ $0.habitat = .meadow }, "to the meadow"), .frames(10),
                .settings({ $0.habitat = .web }, "to the web mid-switch"), .frames(60),
                .settings({ $0.habitat = .meadow }, "to the meadow"), .frames(5), .power({ $0.lowPowerMode = true }, "low power mid-switch"),
                .frames(5), .settings({ $0.paused = true }, "user pause"), .settings({ $0.habitat = .ocean }, "to the ocean, paused"),
                .frames(5), .power({ $0.lowPowerMode = false }, "low power off"), .settings({ $0.paused = false }, "resume"), .frames(30),
            ])
        }),
    ]

    /// Every timeline, `## name` then a line per step.
    public static func text() -> String {
        all.map { (name, run) in "## \(name)\n" + run().enumerated().map { "\($0.offset) \($0.element)" }.joined(separator: "\n") }
            .joined(separator: "\n") + "\n"
    }
}
