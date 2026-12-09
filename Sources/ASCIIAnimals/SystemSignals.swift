import AppKit
import IOKit.ps
import OceanKit

/// Turns what macOS reports into `PowerInputs`. Notifications drive it, and
/// every 30 s (and on wake / unlock) the lock, console and screensaver state
/// is re-read from the OS so a missed notification can't leave it paused.
///
/// The lock and screensaver notices are distributed notifications, which AppKit can hold back from an app that has
/// been active and isn't now (after Settings or About closes). They are taken with `.deliverImmediately` as a
/// safeguard; a real Touch ID lock and unlock got through either way (2026-12-09), so this was not the cause of the
/// stuck "Paused · Screen Locked" seen after some unlocks. That cause is still unknown: every lock, unlock, display
/// sleep and wake notice is logged with what macOS says at that moment, and so is any re-check that changes the
/// lock, sleep, screensaver, session or visibility state, so the next one shows which step failed.
final class SystemSignals {
    private(set) var inputs = PowerInputs()
    var onChange: ((PowerInputs) -> Void)?
    private var tokens: [(NotificationCenter, NSObjectProtocol)] = []
    private var relays: [Relay] = []
    private var timer: Timer?
    private var powerSource: CFRunLoopSource?

    init() {
        inputs.lowPowerMode = ProcessInfo.processInfo.isLowPowerModeEnabled
        inputs.thermal = SystemSignals.thermal(ProcessInfo.processInfo.thermalState)
        inputs.reduceMotion = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        inputs.onBattery = SystemSignals.onBattery()
        inputs = PowerPolicy.reconcile(inputs, session: SystemSignals.sessionTruth())

        let ws = NSWorkspace.shared.notificationCenter
        let nc = NotificationCenter.default
        observe(ws, NSWorkspace.screensDidSleepNotification, logAs: "displays slept") { $0.displaysAsleep = true }
        observe(ws, NSWorkspace.screensDidWakeNotification, logAs: "displays woke") { $0.displaysAsleep = false; $0 = PowerPolicy.reconcile($0, session: SystemSignals.sessionTruth()) }
        observe(ws, NSWorkspace.sessionDidResignActiveNotification, logAs: "session left") { $0.sessionActive = false }
        observe(ws, NSWorkspace.sessionDidBecomeActiveNotification, logAs: "session back") { $0 = PowerPolicy.reconcile($0, session: SystemSignals.sessionTruth()) }
        observe(ws, NSWorkspace.accessibilityDisplayOptionsDidChangeNotification) { $0.reduceMotion = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }
        observeNow(Notification.Name("com.apple.screenIsLocked"), logAs: "locked") { $0.screenLocked = true }
        observeNow(Notification.Name("com.apple.screenIsUnlocked"), logAs: "unlocked") { $0 = PowerPolicy.reconcile($0, session: SystemSignals.sessionTruth()) }
        observeNow(Notification.Name("com.apple.screensaver.didstart"), logAs: "screen saver started") { $0.screensaverRunning = true }
        observeNow(Notification.Name("com.apple.screensaver.didstop"), logAs: "screen saver stopped") { $0.screensaverRunning = false }
        observe(nc, Notification.Name.NSProcessInfoPowerStateDidChange) { $0.lowPowerMode = ProcessInfo.processInfo.isLowPowerModeEnabled }
        observe(nc, ProcessInfo.thermalStateDidChangeNotification) { $0.thermal = SystemSignals.thermal(ProcessInfo.processInfo.thermalState) }

        let context = Unmanaged.passUnretained(self).toOpaque()
        if let src = IOPSNotificationCreateRunLoopSource({ ctx in
            guard let ctx else { return }
            let me = Unmanaged<SystemSignals>.fromOpaque(ctx).takeUnretainedValue()
            DispatchQueue.main.async { me.set { $0.onBattery = SystemSignals.onBattery() } }
        }, context)?.takeRetainedValue() {
            powerSource = src
            CFRunLoopAddSource(CFRunLoopGetMain(), src, .defaultMode)
        }

        let t = Timer(timeInterval: 30, repeats: true) { [weak self] _ in
            self?.set { $0 = PowerPolicy.reconcile($0, session: SystemSignals.sessionTruth()) }
        }
        // A backstop for a missed notice, not a clock: a few seconds late changes nothing, and lets the system batch it.
        // In the common modes, so an open menu (event tracking) doesn't hold it back.
        t.tolerance = 5
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    deinit {
        for (c, t) in tokens { c.removeObserver(t) }
        for r in relays { DistributedNotificationCenter.default().removeObserver(r) }
        timer?.invalidate()
        if let powerSource { CFRunLoopRemoveSource(CFRunLoopGetMain(), powerSource, .defaultMode) }
    }

    func setWindowVisibility(_ anyVisible: Bool) { set { $0.anyWindowVisible = anyVisible } }
    func setUserPaused(_ p: Bool) { set { $0.userPaused = p } }
    func setFPS(_ fps: Int) { set { $0.fpsSetting = fps } }
    func setLowPowerAnimates(_ on: Bool) { set { $0.lowPowerAnimates = on } }

    /// `notice`: a lock, sleep or session notice, logged every time it arrives, changed or not. Anything else is logged
    /// only when it changes whether the desktop counts as hidden (see `hidden`).
    private func set(_ notice: String? = nil, _ body: (inout PowerInputs) -> Void) {
        var i = inputs
        body(&i)
        if let notice {
            Log.write("notice \(notice): \(SystemSignals.hidden(i)); macOS says \(SystemSignals.sessionTruth().text)")
        } else if SystemSignals.hidingChanged(inputs, i) {
            Log.write("changed: \(SystemSignals.hidden(inputs)) -> \(SystemSignals.hidden(i))")
        }
        guard i != inputs else { return }
        inputs = i
        onChange?(i)
    }

    private func observe(_ center: NotificationCenter, _ name: Notification.Name, logAs notice: String? = nil,
                         _ body: @escaping (inout PowerInputs) -> Void) {
        let t = center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in self?.set(notice, body) }
        tokens.append((center, t))
    }

    /// A distributed notice, delivered even while AppKit has the app's distributed notices suspended (see the type's
    /// note). The selector form is the only one that takes a suspension behavior; delivery is on the main thread.
    private func observeNow(_ name: Notification.Name, logAs notice: String, _ body: @escaping (inout PowerInputs) -> Void) {
        let r = Relay { [weak self] in self?.set(notice, body) }
        DistributedNotificationCenter.default().addObserver(r, selector: #selector(Relay.fire(_:)), name: name, object: nil,
                                                            suspensionBehavior: .deliverImmediately)
        relays.append(r)
    }

    private final class Relay: NSObject {
        let body: () -> Void
        init(_ body: @escaping () -> Void) { self.body = body }
        @objc func fire(_ n: Notification) {
            if Thread.isMainThread { body() } else { DispatchQueue.main.async(execute: body) }
        }
    }

    /// The inputs that pause the desktop while it can't be seen, for the log.
    static func hidden(_ i: PowerInputs) -> String {
        "locked \(i.screenLocked), displays asleep \(i.displaysAsleep), screen saver \(i.screensaverRunning), "
            + "session active \(i.sessionActive), desktop seen \(i.anyWindowVisible)"
    }

    static func hidingChanged(_ a: PowerInputs, _ b: PowerInputs) -> Bool {
        a.screenLocked != b.screenLocked || a.displaysAsleep != b.displaysAsleep || a.screensaverRunning != b.screensaverRunning
            || a.sessionActive != b.sessionActive || a.anyWindowVisible != b.anyWindowVisible
    }

    static func sessionTruth() -> SessionTruth {
        let d = CGSessionCopyCurrentDictionary() as? [String: Any] ?? [:]
        let locked = (d["CGSSessionScreenIsLocked"] as? Bool) ?? false
        let onConsole = (d[kCGSessionOnConsoleKey as String] as? Bool) ?? true
        let saver = NSWorkspace.shared.runningApplications.contains {
            $0.bundleIdentifier == "com.apple.ScreenSaver.Engine" || $0.bundleIdentifier == "com.apple.ScreenSaver.legacyScreenSaver"
        }
        return SessionTruth(screenLocked: locked, onConsole: onConsole, screensaverEngineRunning: saver)
    }

    static func onBattery() -> Bool {
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let type = IOPSGetProvidingPowerSourceType(info)?.takeUnretainedValue() as String? else { return false }
        return type == kIOPSBatteryPowerValue
    }

    static func thermal(_ s: ProcessInfo.ThermalState) -> PowerInputs.Thermal {
        switch s {
        case .nominal: return .nominal
        case .fair: return .fair
        case .serious: return .serious
        case .critical: return .critical
        @unknown default: return .nominal
        }
    }
}

extension SessionTruth {
    /// What macOS says, for the log.
    var text: String { "locked \(screenLocked), on console \(onConsole), screen saver \(screensaverEngineRunning)" }
}
