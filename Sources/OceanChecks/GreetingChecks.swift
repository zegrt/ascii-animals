import Foundation
import OceanKit

/// The greetings (the welcome, the Sharks Web welcome, the Meadow card) and their live previews: the rules that need
/// no screen. What needs AppKit (Esc, clicks through a closing card, timers stopping) is checked live.
func greetingChecks() {
    let clear = WhatsNew.Moment(seeable: true, screens: 1, shown: false, habitat: .ocean, tried: false, welcomeUp: false,
                                canDraw: true)

    /// A launch's card driven look by look, a second apart: `moments` the state at each look; `opens` whether each
    /// opening reaches a usable display. Each look's step, and how many times it opened and was marked.
    func run(_ moments: [WhatsNew.Moment], opens: [Bool] = []) -> (steps: [WhatsNew.Step], opened: Int, marked: Int) {
        var i = 0, opened = 0, marked = 0, tries = 0
        var shown = false
        var t: Double = 0
        let p = WhatsNew.Presenter(moment: {
            var m = moments[min(i, moments.count - 1)]
            m.shown = m.shown || shown
            return m
        }, open: {
            let ok: Bool = tries < opens.count ? opens[tries] : true
            tries += 1
            if ok { opened += 1 }
            return ok
        }, mark: {
            marked += 1
            shown = true
        }, clock: { t })
        var steps: [WhatsNew.Step] = []
        while i < moments.count + 2 {
            let st: WhatsNew.Step = p.look()
            steps.append(st)
            i += 1
            t += 1
            if st != .keepWaiting { break }
        }
        return (steps, opened, marked)
    }

    // A waiting card opens on a clear second, is marked only once it reached a screen, waits for a display and never
    // comes over or after the welcome.
    func greetingCardWaitsAndMarksOnce() throws {
        let r = run([clear])
        try expect(r.steps == [.open] && r.opened == 1 && r.marked == 1, "first look clear: opened and marked once \(r)")
        var locked = clear
        locked.seeable = false
        let relock = run([locked, locked, clear, locked, clear, clear])
        try expect(relock.steps == [.keepWaiting, .keepWaiting, .keepWaiting, .keepWaiting, .keepWaiting, .open],
                   "locked at launch: opens only after a full clear second: \(relock.steps)")
        try expect(relock.opened == 1 && relock.marked == 1, "once: \(relock)")
        let never = run([locked, clear, locked, clear, locked])
        try expect(never.opened == 0 && never.marked == 0, "a screen that keeps relocking: never opened, never marked \(never)")
        let failed = run([clear, clear, clear, clear], opens: [false, true])
        try expect(failed.steps == [.keepWaiting, .keepWaiting, .open], "an opening that didn't reach a display waits again: \(failed.steps)")
        try expect(failed.opened == 1 && failed.marked == 1, "marked once, for the one that reached the screen: \(failed)")
        let none = run([clear, clear, clear], opens: [false, false, false, false])
        try expect(none.marked == 0, "never reached the screen: never marked \(none)")
        var noScreens = clear
        noScreens.screens = 0
        try expect(WhatsNew.verdict(noScreens) == .wait, "no displays: wait")
        let attached = run([noScreens, noScreens, clear, clear])
        try expect(attached.opened == 1 && attached.steps.last == .open, "a display attached: opens \(attached.steps)")
        var noRenderer = clear
        noRenderer.canDraw = false
        try expect(WhatsNew.verdict(noRenderer) == .drop, "nothing to draw with: a later launch")
        var welcome = clear
        welcome.welcomeUp = true
        var after = clear
        after.shown = true
        let yields = run([welcome, welcome, after])
        try expect(yields.steps == [.keepWaiting, .keepWaiting, .stop] && yields.opened == 0,
                   "never over or after the welcome: \(yields.steps)")
        var meadow = clear
        meadow.habitat = .meadow
        meadow.tried = true
        try expect(run([meadow]).steps == [.stop], "the Meadow picked meanwhile: nothing to tell")
        let p = WhatsNew.Presenter(moment: { clear }, open: { true }, mark: {})
        p.cancel()
        try expect(p.look() == .stop, "cancelled (the welcome opened): no more looks")
    }
    check("greetingCardWaitsAndMarksOnce", greetingCardWaitsAndMarksOnce)

    func whatsNewPreviewFollowsTheMachine() throws {
        let calm = PowerInputs()
        try expect(WhatsNew.preview(calm) == .live, "live")
        var low = calm
        low.lowPowerMode = true
        try expect(WhatsNew.preview(low) == .still, "Low Power Mode: a still")
        low.lowPowerAnimates = true
        try expect(WhatsNew.preview(low) == .live, "Low Power Mode, kept animating in Settings: live")
        var hot = calm
        hot.thermal = .critical
        try expect(WhatsNew.preview(hot) == .still, "too hot: a still")
        let hidden: [(String, (inout PowerInputs) -> Void)] = [
            ("locked", { $0.screenLocked = true }), ("displays asleep", { $0.displaysAsleep = true }),
            ("screensaver", { $0.screensaverRunning = true }), ("another session", { $0.sessionActive = false }),
        ]
        for (what, change) in hidden {
            var i = calm
            change(&i)
            try expect(WhatsNew.preview(i) == .stopped, "\(what): stops drawing")
            i.lowPowerMode = true
            try expect(WhatsNew.preview(i) == .stopped, "\(what) in Low Power Mode: stops drawing")
        }
        var paused = calm
        paused.userPaused = true
        paused.anyWindowVisible = false
        try expect(WhatsNew.preview(paused) == .live, "a paused or covered desktop doesn't stop a card being read")
    }
    check("whatsNewPreviewFollowsTheMachine", whatsNewPreviewFollowsTheMachine)


    // The card's showing counts once its content has been in front of the person for `contentAfter` seconds of its
    // countdown, and not before: cut short or quit sooner, it is still owed.
    func greetingCardContentReached() throws {
        /// A card up for `seconds` (30 ticks a second, the pointer off it), then gone for `reason` (nil: the app quit),
        /// from `start`: what is saved. The showing is counted when its content is reached, as the app does.
        func showing(_ seconds: Double, then reason: WhatsNew.CloseReason?, from start: WhatsNew.Showings = WhatsNew.Showings()) -> WhatsNew.Showings {
            var s: WhatsNew.Showings = start
            var c = WhatsNew.Countdown()
            var counted = false
            for _ in 0..<Int((seconds * 30).rounded()) {
                c.advance(by: 1.0 / 30, paused: false)
                if c.contentReached, !counted { counted = true; s.shown() }
            }
            if let reason, counted || reason.endsForGood { s.closed(reason, reached: counted) }
            return s
        }
        var paused = WhatsNew.Countdown()
        paused.advance(by: 10, paused: true)
        try expect(!paused.contentReached, "the pointer over it or the screen locked: the countdown waits, nothing seen yet")
        let cut: WhatsNew.Showings = showing(0.5, then: .screens)
        try expect(cut.due && cut.count == 0, "a display change 0.5 s in, before its content: still owed (count \(cut.count))")
        let read: WhatsNew.Showings = showing(5, then: .screens)
        try expect(!read.due && read.count == 1, "a display change after 5 s seen: the showing counts (count \(read.count))")
        let thirdDue = WhatsNew.Showings(count: 2, ended: false, awake: WhatsNew.Showings.returnAfter)
        let quitFirst: WhatsNew.Showings = showing(0.5, then: nil)
        try expect(quitFirst.count == 0 && quitFirst.due, "quit 0.5 s into the first showing: the relaunch still owes it")
        let quitThird: WhatsNew.Showings = showing(0.5, then: nil, from: thirdDue)
        try expect(quitThird.count == 2 && quitThird.due && !quitThird.finished, "quit 0.5 s into the third: not gone for good")
        let readFirst: WhatsNew.Showings = showing(5, then: nil)
        try expect(readFirst.count == 1 && !readFirst.due, "quit after 5 s seen: the showing counts (count \(readFirst.count))")
        let readThird: WhatsNew.Showings = showing(5, then: nil, from: thirdDue)
        try expect(readThird.count == 3 && readThird.finished, "the third read, then quit: never again (count \(readThird.count))")
        let closed: WhatsNew.Showings = showing(0.5, then: .close)
        try expect(closed.finished, "closed 0.5 s in: an answer, at once")
        let timedOut: WhatsNew.Showings = showing(20, then: .timeout)
        try expect(timedOut.count == 1 && !timedOut.due && !timedOut.finished, "20 s untouched: counted, back in 3 h")
    }
    check("greetingCardContentReached", greetingCardContentReached)

    // A greeting that never reached the person stays owed.
    func greetingCutShortStaysOwed() throws {
        var s = WhatsNew.Showings()
        s.shown()
        s.closed(.screens, reached: false)
        try expect(s.due && s.count == 0, "a display change before its content: still owed, at once (count \(s.count), due \(s.due))")
        s.shown()
        s.closed(.screens, reached: true)
        try expect(!s.due && s.count == 1, "a display change after its content: the showing counts (count \(s.count), due \(s.due))")
        var twice = WhatsNew.Showings(count: 1, ended: false, awake: WhatsNew.Showings.returnAfter)
        twice.shown()
        twice.closed(.screens, reached: false)
        try expect(twice.due && twice.count == 1, "a second showing cut short: owed again (count \(twice.count), due \(twice.due))")
        var esc = WhatsNew.Showings()
        esc.shown()
        esc.closed(.esc, reached: false)
        try expect(esc.finished, "Esc before its content: an answer, never again")
        // The welcome (and the Sharks Web welcome) waits for a seeable screen, like the card.
        let locked: WhatsNew.Moment = .welcome(seeable: false, screens: 1, canDraw: true, welcomeUp: false)
        try expect(WhatsNew.verdict(locked) == .wait, "welcome on a locked or sleeping screen: waits (\(WhatsNew.verdict(locked)))")
        let seen: WhatsNew.Moment = .welcome(seeable: true, screens: 1, canDraw: true, welcomeUp: false)
        try expect(WhatsNew.verdict(seen) == .show, "welcome on a screen that can be seen: shows (\(WhatsNew.verdict(seen)))")
    }
    check("greetingCutShortStaysOwed", greetingCutShortStaysOwed)

    // Nothing ticks for a card nobody can see: no 1 s poll while it waits.
    func greetingWaitingCardHasNoPoll() throws {
        var locked: WhatsNew.Moment = clear
        locked.seeable = false
        var now: WhatsNew.Moment = locked
        var t: Double = 0
        let p = WhatsNew.Presenter(moment: { now }, open: { true }, mark: {}, clock: { t })
        let first: WhatsNew.Step = p.look()
        let backstop: Double? = WhatsNew.Presenter.backstop
        try expect(first == .keepWaiting && p.nextLook == backstop && (backstop ?? 0) >= 60,
                   "locked: waits for a change, no 1 s look (\(first), next \(String(describing: p.nextLook)))")
        t = 40
        now = clear
        let second: WhatsNew.Step = p.look()
        try expect(second == .keepWaiting && p.nextLook == 1, "unlocked: one look a second later (\(second), next \(String(describing: p.nextLook)))")
        // A second wake notification at the same moment is not a clear second.
        let third: WhatsNew.Step = p.look()
        try expect(third == .keepWaiting && p.nextLook == 1, "a second clear look at the same moment: still waiting (\(third))")
        t = 41
        let fourth: WhatsNew.Step = p.look()
        try expect(fourth == .open && p.nextLook == nil, "clear for the second: opens, no more looks (\(fourth))")
    }
    check("greetingWaitingCardHasNoPoll", greetingWaitingCardHasNoPoll)

    // Only a full second of clear screen opens a greeting that waited; a lock cancels the pending confirmation.
    func greetingWaitsAFullClearSecond() throws {
        var locked: WhatsNew.Moment = clear
        locked.seeable = false
        var now: WhatsNew.Moment = locked
        var t: Double = 0
        var opened: Int = 0
        let p = WhatsNew.Presenter(moment: { now }, open: { opened += 1; return true }, mark: {}, clock: { t })
        _ = p.look()
        t = 100
        now = clear
        let wake: WhatsNew.Step = p.look()
        let burst: WhatsNew.Step = p.look()
        try expect(wake == .keepWaiting && burst == .keepWaiting && opened == 0,
                   "two clear events at the same moment: still waiting (\(wake), \(burst), opened \(opened))")
        t = 100.4
        let early: WhatsNew.Step = p.look()
        let left: Double = p.nextLook ?? -1
        try expect(early == .keepWaiting && abs(left - 0.6) < 1e-9,
                   "a third event 0.4 s in: still waiting, the confirmation still due at the full second (next \(left))")
        t = 100.5
        now = locked
        let relock: WhatsNew.Step = p.look()
        try expect(relock == .keepWaiting && p.nextLook == WhatsNew.Presenter.backstop,
                   "a lock 0.5 s in cancels the pending confirmation (next \(String(describing: p.nextLook)))")
        t = 101
        now = clear
        let again: WhatsNew.Step = p.look()
        t = 101.5
        let half: WhatsNew.Step = p.look()
        try expect(again == .keepWaiting && half == .keepWaiting && opened == 0,
                   "clear again: half a second is not enough (\(again), \(half), opened \(opened))")
        t = 102
        let full: WhatsNew.Step = p.look()
        try expect(full == .open && opened == 1, "a full clear second: opens, once (\(full), opened \(opened))")
    }
    check("greetingWaitsAFullClearSecond", greetingWaitsAFullClearSecond)

    // The tour finishes in every power state without asking for an effect the habitat can't show.
    func greetingTourShowsNoInvisibleStep() throws {
        var lowPower = PowerInputs()
        lowPower.lowPowerMode = true
        var reduce = PowerInputs()
        reduce.reduceMotion = true
        var both: PowerInputs = reduce
        both.lowPowerMode = true
        var battery = PowerInputs()
        battery.onBattery = true
        var hot = PowerInputs()
        hot.thermal = .critical
        let states: [(String, PowerInputs)] = [("plugged in", PowerInputs()), ("on battery", battery),
                                               ("Low Power Mode", lowPower), ("Reduce Motion", reduce),
                                               ("Reduce Motion and Low Power", both), ("too hot", hot)]
        for (name, i) in states {
            var walked: [Tour.Step] = [.habitat]
            while let n = Tour.next(after: walked[walked.count - 1], i) { walked.append(n) }
            let mode: RunMode = Tour.mode(i)
            let moves: Bool = mode != .still
            let invisible: [Tour.Step] = walked.filter { (s: Tour.Step) -> Bool in s.asksForEffect && !moves }
            let raw: [Int] = walked.map { (s: Tour.Step) -> Int in s.rawValue }
            try expect(walked.last == .dive && invisible.isEmpty,
                       "\(name): the tour \(raw) under \(mode) asks for no effect it can't show and ends at the dive")
        }
        try expect(Tour.mode(lowPower) == .live(fps: 15) && Tour.steps(lowPower) == Tour.Step.allCases,
                   "Low Power Mode alone: the tour stays live at 15 fps, every step (\(Tour.mode(lowPower)))")
        let reduced: [Tour.Step] = Tour.steps(reduce)
        try expect(Tour.mode(reduce) == .still && !reduced.contains(.pointer) && !reduced.contains(.splash),
                   "Reduce Motion: a still, no pointer or splash step (\(reduced.map { (s: Tour.Step) -> Int in s.rawValue }))")
        try expect(Tour.mode(PowerInputs()) == .live(fps: 30) && Tour.steps(PowerInputs()) == Tour.Step.allCases,
                   "plugged in: live at 30, every step")
    }
    check("greetingTourShowsNoInvisibleStep", greetingTourShowsNoInvisibleStep)

    // Previews respect the person: Low Power and Reduce Motion as the desktop has them, at the desktop's rate.
    func greetingPreviewsFollowThePowerPolicy() throws {
        var rm = PowerInputs()
        rm.reduceMotion = true
        try expect(PowerPolicy.preview(rm) == .still, "Reduce Motion: the previews hold a still (\(PowerPolicy.preview(rm)))")
        try expect(WhatsNew.preview(rm) == .still, "Reduce Motion: the card holds a still (\(WhatsNew.preview(rm)))")
        var battery = PowerInputs()
        battery.onBattery = true
        try expect(PowerPolicy.preview(battery) == .live(fps: 15), "on battery: live at 15 fps (\(PowerPolicy.preview(battery)))")
        var sixty = PowerInputs()
        sixty.fpsSetting = 60
        try expect(PowerPolicy.preview(sixty) == .live(fps: 60), "60 fps chosen: 60 (\(PowerPolicy.preview(sixty)))")
        var low = PowerInputs()
        low.lowPowerMode = true
        try expect(PowerPolicy.preview(low) == .still, "Low Power Mode: a still (\(PowerPolicy.preview(low)))")
        var paused = PowerInputs()
        paused.userPaused = true
        paused.anyWindowVisible = false
        try expect(PowerPolicy.preview(paused) == .live(fps: 30), "a paused or covered desktop doesn't stop a preview being looked at")
        var locked = PowerInputs()
        locked.screenLocked = true
        try expect(PowerPolicy.preview(locked) == .paused, "locked: nothing drawn")
    }
    check("greetingPreviewsFollowThePowerPolicy", greetingPreviewsFollowThePowerPolicy)

    // The welcome's menu step, word for word (the director's): its snapshot is left out (the arrow bobs with the
    // clock), so its copy is pinned here, with the icon in the menu bar and hidden, in every habitat.
    func greetingMenuStepWords() throws {
        let menu: Tour.Step = .menu
        for h in HabitatKind.allCases {
            let shown: [String] = [menu.title(iconHidden: false, habitat: h), menu.subtitle(iconHidden: false, habitat: h)]
            try expect(shown == ["Settings live up here.", "Click the fish in the menu bar for habitats, looks and pause."],
                       "\(h), the icon shown: \(shown)")
            let hidden: [String] = [menu.title(iconHidden: true, habitat: h), menu.subtitle(iconHidden: true, habitat: h)]
            try expect(hidden == ["Settings are one launch away.",
                                  "The menu bar icon is hidden. Open ASCII Animals again any time to get Settings."],
                       "\(h), the icon hidden: \(hidden)")
            try expect(menu.doneLine(habitat: h) == "That's the one.", "\(h), done: \(menu.doneLine(habitat: h))")
        }
    }
    check("greetingMenuStepWords", greetingMenuStepWords)
}
