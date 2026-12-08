/// Facts about the machine that decide how hard the wallpaper may work.
public struct PowerInputs: Equatable, Sendable {
    public enum Thermal: Sendable { case nominal, fair, serious, critical }

    public var anyWindowVisible = true
    public var displaysAsleep = false
    public var screenLocked = false
    public var screensaverRunning = false
    public var sessionActive = true
    public var onBattery = false
    public var lowPowerMode = false
    /// User setting: keep animating (at 30 fps) in Low Power Mode instead of holding a still.
    public var lowPowerAnimates = false
    public var thermal: Thermal = .nominal
    public var reduceMotion = false
    public var userPaused = false
    public var fpsSetting = 30

    public init() {}
}

/// What the OS reports right now, read directly instead of trusting that
/// every notification arrived.
public struct SessionTruth: Equatable, Sendable {
    public var screenLocked: Bool
    public var onConsole: Bool
    public var screensaverEngineRunning: Bool

    public init(screenLocked: Bool, onConsole: Bool, screensaverEngineRunning: Bool) {
        self.screenLocked = screenLocked
        self.onConsole = onConsole
        self.screensaverEngineRunning = screensaverEngineRunning
    }
}

public enum RunMode: Equatable, Sendable {
    /// Animate at up to this many frames per second.
    case live(fps: Int)
    /// Render one settled frame, then stop.
    case still
    /// Keep whatever is on screen; do no work.
    case paused
}

/// Whether one display's wallpaper can be seen (`OceanScreen`), from its window's occlusion. Until its first frame
/// shows, a display counts as seen whatever the occlusion says, so it draws that frame. Once it shows, the occlusion
/// is read again: a display covered before its first frame then pauses like one covered later.
public struct ScreenSight: Equatable, Sendable {
    public private(set) var visible = true
    public private(set) var presented = false

    public init() {}

    /// Counts toward `PowerInputs.anyWindowVisible`; the display's link runs only while this holds.
    public var seen: Bool { visible || !presented }

    /// An occlusion notice.
    public mutating func occluded(visible v: Bool) { visible = v }

    /// The first frame showed, and the window's occlusion now is `visible`. True when that leaves the display unseen
    /// (covered before its first frame): the host must apply the mode again, or the display keeps drawing.
    public mutating func firstFrameShown(visible v: Bool) -> Bool {
        guard !presented else { return false }
        presented = true
        visible = v
        return !seen
    }
}

public enum PowerPolicy {
    /// Frame cap on battery, in Low Power Mode and under thermal pressure. Measured:
    /// most of a live wallpaper's cost is WindowServer recompositing the desktop
    /// every frame, so the frame rate is the lever that matters.
    public static let economyFPS = 15

    public static func mode(_ i: PowerInputs) -> RunMode {
        let hidden = !i.anyWindowVisible || i.displaysAsleep || i.screenLocked || i.screensaverRunning || !i.sessionActive
        if hidden || i.userPaused { return .paused }
        if i.reduceMotion || (i.lowPowerMode && !i.lowPowerAnimates) || i.thermal == .critical { return .still }
        var fps = i.fpsSetting
        if i.onBattery || i.lowPowerMode || i.thermal == .serious { fps = min(fps, PowerPolicy.economyFPS) }
        return .live(fps: fps)
    }

    /// The live previews (the what's-new card, the welcome, About): the desktop's own rule (Reduce Motion, Low Power
    /// Mode, heat, the rate on battery), except that a paused desktop or covered desktop windows don't stop a preview
    /// someone is looking at.
    public static func preview(_ i: PowerInputs) -> RunMode {
        var c = i
        c.anyWindowVisible = true
        c.userPaused = false
        return mode(c)
    }

    /// Replace the lock / session / screensaver flags with what the OS says now,
    /// so a missed "unlocked" or "screensaver stopped" notification can't leave
    /// the wallpaper paused forever.
    public static func reconcile(_ i: PowerInputs, session: SessionTruth) -> PowerInputs {
        var r = i
        r.screenLocked = session.screenLocked
        r.sessionActive = session.onConsole
        r.screensaverRunning = session.screensaverEngineRunning
        return r
    }
}

/// The welcome's tour (the full-screen first-launch welcome): how the habitat behind it runs, and which of its steps
/// it shows. Its steps ask for effects only where the habitat can show them.
public enum Tour {
    /// The tour's steps in order (their words: TourWords.swift).
    public enum Step: Int, CaseIterable, Sendable {
        case habitat, hello, pointer, splash, menu, choose, dive

        /// Asks the person to make the habitat react: "Move your pointer", "Click for a splash".
        public var asksForEffect: Bool { self == .pointer || self == .splash }
    }

    /// The habitat behind the tour: the previews' rule, except that Low Power Mode alone keeps it live (at the
    /// economy rate) while the tour is up: it is short, comes once, and asks for movement. Reduce Motion (the person
    /// asked for none) and heat still hold a still.
    public static func mode(_ i: PowerInputs) -> RunMode {
        var c = i
        c.lowPowerAnimates = true
        return PowerPolicy.preview(c)
    }

    /// The steps shown: a step that asks for an effect only while the habitat behind can show one (not a still).
    public static func steps(_ i: PowerInputs) -> [Step] {
        let moves: Bool = mode(i) != .still
        return Step.allCases.filter { (s: Step) -> Bool in moves || !s.asksForEffect }
    }

    /// The step after `s` for the machine's state now; nil after the last.
    public static func next(after s: Step, _ i: PowerInputs) -> Step? {
        let shown: [Step] = steps(i)
        return shown.first { (t: Step) -> Bool in t.rawValue > s.rawValue }
    }
}
