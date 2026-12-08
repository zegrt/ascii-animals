import CoreGraphics
import Foundation
import OceanKit

func policyChecks() {
    check("policyDefaultLive30") { try expect(PowerPolicy.mode(PowerInputs()) == .live(fps: 30), "\(PowerPolicy.mode(PowerInputs()))") }
    check("policyBattery15") {
        var i = PowerInputs(); i.onBattery = true
        try expect(PowerPolicy.mode(i) == .live(fps: 15), "\(PowerPolicy.mode(i))")
    }
    check("policyRespects60Setting") {
        var i = PowerInputs(); i.fpsSetting = 60
        try expect(PowerPolicy.mode(i) == .live(fps: 60), "\(PowerPolicy.mode(i))")
        i.onBattery = true
        try expect(PowerPolicy.mode(i) == .live(fps: 15), "\(PowerPolicy.mode(i))")
    }
    check("policyLowPowerStill") {
        var i = PowerInputs(); i.lowPowerMode = true
        try expect(PowerPolicy.mode(i) == .still, "\(PowerPolicy.mode(i))")
    }
    check("policyLowPowerAnimatesWhenAllowed") {
        var i = PowerInputs(); i.lowPowerMode = true; i.lowPowerAnimates = true
        try expect(PowerPolicy.mode(i) == .live(fps: 15), "\(PowerPolicy.mode(i))")
    }
    check("policyHiddenBeatsEverything") {
        var i = PowerInputs(); i.screenLocked = true; i.userPaused = true; i.reduceMotion = true
        try expect(PowerPolicy.mode(i) == .paused, "\(PowerPolicy.mode(i))")
        for flip in [\PowerInputs.displaysAsleep, \PowerInputs.screensaverRunning] {
            var j = PowerInputs(); j[keyPath: flip] = true
            try expect(PowerPolicy.mode(j) == .paused, "flag did not pause")
        }
        var k = PowerInputs(); k.anyWindowVisible = false
        try expect(PowerPolicy.mode(k) == .paused, "occluded not paused")
        var s = PowerInputs(); s.sessionActive = false
        try expect(PowerPolicy.mode(s) == .paused, "inactive session not paused")
    }
    check("wakeResumes") {
        var i = PowerInputs(); i.screenLocked = true
        try expect(PowerPolicy.mode(i) == .paused, "locked not paused")
        i.screenLocked = false
        try expect(PowerPolicy.mode(i) == .live(fps: 30), "unlock did not resume")
    }
    check("userPauseSurvivesUnlock") {
        var i = PowerInputs(); i.userPaused = true; i.screenLocked = true
        i.screenLocked = false
        try expect(PowerPolicy.mode(i) == .paused, "user pause lost")
    }
    check("policyThermalSerious15") {
        var i = PowerInputs(); i.thermal = .serious
        try expect(PowerPolicy.mode(i) == .live(fps: 15), "\(PowerPolicy.mode(i))")
    }
    check("policyThermalCriticalStill") {
        var i = PowerInputs(); i.thermal = .critical
        try expect(PowerPolicy.mode(i) == .still, "\(PowerPolicy.mode(i))")
    }
    check("policyReduceMotionStill") {
        var i = PowerInputs(); i.reduceMotion = true
        try expect(PowerPolicy.mode(i) == .still, "\(PowerPolicy.mode(i))")
    }
    check("reconcileClearsStaleScreensaver") {
        var i = PowerInputs(); i.screensaverRunning = true; i.screenLocked = true
        let r = PowerPolicy.reconcile(i, session: SessionTruth(screenLocked: false, onConsole: true, screensaverEngineRunning: false))
        try expect(!r.screensaverRunning && !r.screenLocked && r.sessionActive, "\(r)")
        try expect(PowerPolicy.mode(r) == .live(fps: 30), "not live after reconcile")
    }
    check("reconcileUnlocks") {
        var i = PowerInputs(); i.screenLocked = true; i.sessionActive = false
        let r = PowerPolicy.reconcile(i, session: SessionTruth(screenLocked: false, onConsole: true, screensaverEngineRunning: false))
        try expect(!r.screenLocked && r.sessionActive, "\(r)")
    }
    check("reconcileKeepsRealLock") {
        let r = PowerPolicy.reconcile(PowerInputs(), session: SessionTruth(screenLocked: true, onConsole: true, screensaverEngineRunning: true))
        try expect(r.screenLocked && r.screensaverRunning, "\(r)")
    }

    let vps = [Viewport(id: 1, rect: CGRect(x: 0, y: 0, width: 1800, height: 1169)),
               Viewport(id: 2, rect: CGRect(x: 1800, y: 0, width: 2560, height: 1440))]
    check("routerBareDesktop") {
        try expect(PointerRouter.route(CGPoint(x: 100, y: 200), occluders: [], viewports: vps) == PointerTarget(viewportID: 1, local: CGPoint(x: 100, y: 200)), "wrong target")
    }
    check("routerOccluded") {
        try expect(PointerRouter.route(CGPoint(x: 100, y: 200), occluders: [CGRect(x: 50, y: 50, width: 300, height: 300)], viewports: vps) == nil, "occluded point routed")
    }
    check("routerSecondScreen") {
        try expect(PointerRouter.route(CGPoint(x: 1900, y: 30), occluders: [], viewports: vps) == PointerTarget(viewportID: 2, local: CGPoint(x: 100, y: 30)), "wrong local point")
    }
    check("routerGap") {
        try expect(PointerRouter.route(CGPoint(x: 100, y: 1300), occluders: [], viewports: vps) == nil, "gap routed")
    }

    check("clockFirstCallZero") {
        var c = OceanClock()
        try expect(c.advance(to: 100, speed: 1) == 0, "first call stepped")
    }
    check("clockSixtyHz") {
        var c = OceanClock(); _ = c.advance(to: 0, speed: 1)
        var total = 0
        for f in 1...60 { total += c.advance(to: Double(f) / 60, speed: 1) }
        try expect(total == 60, "60 frames gave \(total) steps")
    }
    check("clockThirtyHzTwoSteps") {
        var c = OceanClock(); _ = c.advance(to: 0, speed: 1)
        var total = 0
        for f in 1...30 { total += c.advance(to: Double(f) / 30, speed: 1) }
        try expect(total == 60, "30 frames gave \(total) steps")
    }
    check("clockClampsAfterSleep") {
        var c = OceanClock(); _ = c.advance(to: 0, speed: 1)
        try expect(c.advance(to: 3600, speed: 1) == 4, "sleep jump not clamped to 4")
        try expect(c.advance(to: 3600 + 1.0 / 60, speed: 1) == 1, "not steady after sleep")
    }
    check("clockSpeedHalf") {
        var c = OceanClock(); _ = c.advance(to: 0, speed: 0.5)
        var total = 0
        for f in 1...60 { total += c.advance(to: Double(f) / 60, speed: 0.5) }
        try expect(abs(total - 30) <= 1, "half speed gave \(total)")
    }
    check("screenCoveredBeforeFirstFrame", screenCoveredBeforeFirstFrame)
    check("coveredFirstFrameLeavesOtherStills", coveredFirstFrameLeavesOtherStills)
    check("attachToCoveredDeskDraws", attachToCoveredDeskDraws)
    check("flipRoundTrips") {
        let r = CGRect(x: 10, y: 20, width: 300, height: 100)
        let f = ScreenGeometry.flip(r, primaryHeight: 1169)
        try expect(f == CGRect(x: 10, y: 1049, width: 300, height: 100), "flip \(f)")
        try expect(ScreenGeometry.flip(f, primaryHeight: 1169) == r, "not a round trip")
        try expect(ScreenGeometry.flip(CGPoint(x: 5, y: 0), primaryHeight: 1169) == CGPoint(x: 5, y: 1169), "point flip")
    }
}

/// Displays as `OceanDirector` runs them (`apply`, `visibilityChanged`, `tick`, `firstFrame`, `screensChanged`'s
/// aggregate): each link runs while its mode's `HeldFrame.link` says so and its `ScreenSight` is seen; a tick draws a
/// running link (a still once, then stops). Setting the aggregate applies the mode only when it changes
/// (`SystemSignals.set`).
private struct SightDesk {
    var sights: [ScreenSight]
    var inputs = PowerInputs()
    var pending: [Bool]
    var link: [Bool]
    var draws: [Int]

    init(_ n: Int, _ edit: (inout PowerInputs) -> Void = { _ in }) {
        sights = [ScreenSight](repeating: ScreenSight(), count: n)
        pending = [Bool](repeating: false, count: n)
        link = [Bool](repeating: false, count: n)
        draws = [Int](repeating: 0, count: n)
        edit(&inputs)
        apply()
    }

    var mode: RunMode { PowerPolicy.mode(inputs) }
    func runs(_ i: Int) -> Bool { link[i] }

    mutating func apply() {
        for i in link.indices {
            let l = HeldFrame.link(mode, stillPending: pending[i], userPaused: inputs.userPaused)
            pending[i] = l.stillPending
            link[i] = l.running && sights[i].seen
        }
    }

    /// `SystemSignals.setWindowVisibility`: applies only on a change.
    mutating func setAggregate() {
        let seen: Bool = sights.contains { (s: ScreenSight) -> Bool in s.seen }
        if seen != inputs.anyWindowVisible { inputs.anyWindowVisible = seen; apply() }
    }

    /// `visibilityChanged`: the aggregate, then the mode applied whatever it did.
    mutating func notice(_ i: Int, visible: Bool) {
        sights[i].occluded(visible: visible)
        setAggregate()
        apply()
    }

    mutating func tick() {
        for i in link.indices where link[i] {
            draws[i] += 1
            if pending[i] { pending[i] = false; link[i] = false }
        }
    }

    /// The first frame showed on display `i`, its window's occlusion now `visible`: covered, it alone pauses.
    mutating func firstFrame(_ i: Int, visible: Bool) {
        if sights[i].firstFrameShown(visible: visible) {
            link[i] = false
            setAggregate()
        }
    }

    /// A display attached (`screensChanged`): its sight is new; the aggregate is set again, then the mode applied.
    /// `noticeWhileMade`: its window's occlusion notice (covered) arrives while it is made, before it is in `screens`.
    mutating func attach(noticeWhileMade covered: Bool = false) {
        var sight = ScreenSight()
        if covered {
            sight.occluded(visible: false)
            setAggregate()
            apply()
        }
        sights.append(sight); pending.append(false); link.append(false); draws.append(0)
        setAggregate()
        apply()
    }
}

/// A display covered before its first frame (a notice first, or born covered with none, or locked too) draws that
/// frame, then pauses like one covered later, and draws again once shown. One visible at its first frame applies
/// nothing again (a Low Power still is not drawn twice).
private func screenCoveredBeforeFirstFrame() throws {
    var one = SightDesk(1)
    one.notice(0, visible: false)
    try expect(one.runs(0) && one.mode == .live(fps: 30), "covered before its first frame: no first frame drawn")
    one.firstFrame(0, visible: false)
    try expect(!one.runs(0) && one.mode == .paused, "covered before its first frame: still drawing after it (\(one.mode))")
    one.notice(0, visible: true)
    try expect(one.runs(0) && one.mode == .live(fps: 30), "shown again: not drawing (\(one.mode))")

    var born = SightDesk(1)
    born.firstFrame(0, visible: false)
    try expect(!born.runs(0) && born.mode == .paused, "born covered, no notice: still drawing (\(born.mode))")

    var two = SightDesk(2)
    two.notice(1, visible: false)
    two.firstFrame(0, visible: true)
    two.firstFrame(1, visible: false)
    try expect(two.runs(0) && !two.runs(1) && two.mode == .live(fps: 30), "two displays, one covered: \(two.runs(0)) \(two.runs(1))")
    two.notice(1, visible: true)
    try expect(two.runs(1), "the covered display, shown again, not drawing")

    var locked = SightDesk(1)
    locked.inputs.screenLocked = true
    locked.notice(0, visible: false)
    try expect(!locked.runs(0), "locked before its first frame: drawing")
    locked.inputs.screenLocked = false
    locked.apply()
    try expect(locked.runs(0), "unlocked: its first frame not drawn")
    locked.firstFrame(0, visible: false)
    try expect(!locked.runs(0) && locked.mode == .paused, "unlocked under a cover: still drawing after its first frame")

    var sight = ScreenSight()
    try expect(!sight.firstFrameShown(visible: true), "a visible first frame asks to apply the mode again")
    try expect(!sight.firstFrameShown(visible: false) && sight.visible, "a second first frame changed the sight")
}

/// Low Power still or Reduce Motion on two displays, the second covered before its first frame (review-pf1 finding 1):
/// each draws one still; the covered one's first frame pauses it alone, so the visible one's still is not drawn again.
private func coveredFirstFrameLeavesOtherStills() throws {
    let edits: [(String, (inout PowerInputs) -> Void)] = [
        ("Low Power still", { (i: inout PowerInputs) -> Void in i.lowPowerMode = true }),
        ("Reduce Motion", { (i: inout PowerInputs) -> Void in i.reduceMotion = true }),
    ]
    for (what, edit) in edits {
        var desk = SightDesk(2, edit)
        try expect(desk.mode == .still, "\(what): \(desk.mode)")
        desk.notice(1, visible: false)
        desk.tick()
        desk.firstFrame(0, visible: true)
        desk.firstFrame(1, visible: false)
        for _ in 0..<5 { desk.tick() }
        try expect(desk.draws == [1, 1], "\(what): stills drawn \(desk.draws), want one each")
        try expect(!desk.runs(0) && !desk.runs(1), "\(what): a link still running")
    }
}

/// A display attached to a desk whose screens are all covered draws (review-pf1 noticed 1): the aggregate counts it.
/// And a launch under app windows whose notice arrives while the window is made: it draws its first frame, pauses,
/// and draws again once the desktop shows.
private func attachToCoveredDeskDraws() throws {
    var launch = SightDesk(0)
    launch.attach(noticeWhileMade: true)
    try expect(launch.runs(0) && launch.mode == .live(fps: 30), "covered launch: no first frame (\(launch.mode))")
    launch.tick()
    launch.firstFrame(0, visible: false)
    try expect(!launch.runs(0) && launch.mode == .paused && launch.draws == [1], "covered launch: \(launch.mode), draws \(launch.draws)")
    launch.notice(0, visible: true)
    launch.tick()
    try expect(launch.runs(0) && launch.draws == [2], "covered launch, desktop shown: not drawing (\(launch.mode))")

    var desk = SightDesk(1)
    desk.tick()
    desk.firstFrame(0, visible: true)
    desk.notice(0, visible: false)
    try expect(desk.mode == .paused && !desk.runs(0), "covered desk: \(desk.mode)")
    desk.attach()
    try expect(desk.mode == .live(fps: 30) && desk.runs(1) && !desk.runs(0), "attached display: \(desk.mode), runs \(desk.runs(1))")
    desk.tick()
    desk.firstFrame(1, visible: true)
    try expect(desk.runs(1) && desk.draws == [1, 1], "attached display stopped: draws \(desk.draws)")
}
