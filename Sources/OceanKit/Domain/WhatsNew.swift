import CoreGraphics
import Foundation

/// The rules behind 3.1's what's-new card (design d1, option C) that don't need a screen: when a waiting card may come
/// up, where it goes, what its preview does as the machine's state changes, and which part of a meadow its still shows.
/// The app's `WhatsNewCard` does the AppKit side; these are kept here so the checks can drive them.
public enum WhatsNew {
    // MARK: When

    /// What the app knows when a waiting card looks again.
    public struct Moment: Equatable, Sendable {
        /// Not locked, the session on the console, no screensaver, and the chosen display awake: read live.
        public var seeable: Bool
        /// Displays attached.
        public var screens: Int
        /// No showing due now: answered, out of showings, or not yet back (`Showings.due`), or a card is up.
        public var shown: Bool
        public var habitat: HabitatKind
        public var tried: Bool
        /// The welcome (from Help, or the tour) is up.
        public var welcomeUp: Bool
        /// A renderer to draw the Meadow with.
        public var canDraw: Bool

        public init(seeable: Bool, screens: Int, shown: Bool, habitat: HabitatKind, tried: Bool, welcomeUp: Bool,
                    canDraw: Bool) {
            self.seeable = seeable
            self.screens = screens
            self.shown = shown
            self.habitat = habitat
            self.tried = tried
            self.welcomeUp = welcomeUp
            self.canDraw = canDraw
        }

        /// The welcome's (and the Sharks Web welcome's) look at launch: like the card, it waits for a screen that can
        /// be seen (not locked, asleep or under the screensaver) rather than come up where nobody sees it.
        public static func welcome(seeable: Bool, screens: Int, canDraw: Bool, welcomeUp: Bool) -> Moment {
            Moment(seeable: seeable, screens: screens, shown: false, habitat: .ocean, tried: false, welcomeUp: welcomeUp,
                   canDraw: canDraw)
        }
    }

    public enum Verdict: Equatable, Sendable {
        /// Bring it up now.
        case show
        /// Not now: look again later.
        case wait
        /// Never this launch: it has been shown, the Meadow found, or nothing can draw it (a later launch tries).
        case drop
    }

    public static func verdict(_ m: Moment) -> Verdict {
        if m.shown || m.tried || m.habitat == .meadow || !m.canDraw { return .drop }
        if m.welcomeUp || !m.seeable || m.screens == 0 { return .wait }
        return .show
    }

    /// What the app does on a look.
    public enum Step: Equatable, Sendable {
        case keepWaiting
        case open
        case stop
    }

    /// The waiting card, looked at from about a second after launch. Clear at the first look, it opens at once; after
    /// a wait (a locked or sleeping screen after a night-time update) it opens only once the screen has stayed clear
    /// for a full second (`clearFor`), timed from its first clear look, so a burst of wake notifications or a wake that
    /// relocks at once doesn't spend it. Every look reads the live state, so the look that opens it is the latest word.
    public struct Waiter: Equatable, Sendable {
        /// How long the screen stays clear before a card that waited opens.
        public static let clearFor: Double = 1
        private var first = true
        /// When the screen was first seen clear since the last wait, on the presenter's clock.
        private var clearSince: Double?

        public init() {}

        public mutating func look(_ v: Verdict, at now: Double) -> Step {
            defer { first = false }
            switch v {
            case .drop:
                return .stop
            case .wait:
                clearSince = nil
                return .keepWaiting
            case .show:
                if first { return .open }
                let since: Double = clearSince ?? now
                clearSince = since
                return now - since >= Waiter.clearFor ? .open : .keepWaiting
            }
        }

        /// Seconds until the screen has been clear for `clearFor`; nil when it isn't clear.
        public func confirmIn(at now: Double) -> Double? {
            clearSince.map { (since: Double) -> Double in max(0, since + Waiter.clearFor - now) }
        }

        /// The card couldn't be put on a usable display after all: it waits again, unmarked.
        public mutating func openFailed() {
            first = false
            clearSince = nil
        }
    }

    /// One launch's waiting card (or welcome), from its first look to its opening or its end. The app looks when
    /// something changes (the lock, the screensaver, the displays) and on its own only when `nextLook` asks: a second
    /// after a clear look, to confirm it, else a slow `backstop`. `moment` reads the live state, `open` builds the card and orders it forward (true only once it is on a usable
    /// display, still seeable), and `mark` saves the once-only flag. The flag is saved only after an opening that
    /// reached the screen; a failed one waits again, unmarked.
    public final class Presenter {
        private var waiter = Waiter()
        public private(set) var finished = false
        /// The last look was clear but not yet for a full second: look again when it will have been (seconds).
        private var confirming: Double?
        private let moment: () -> Moment
        private let open: () -> Bool
        private let mark: () -> Void
        /// Seconds on a steady clock (the checks fake it).
        private let clock: () -> Double

        public init(moment: @escaping () -> Moment, open: @escaping () -> Bool, mark: @escaping () -> Void,
                    clock: @escaping () -> Double = { ProcessInfo.processInfo.systemUptime }) {
            self.moment = moment
            self.open = open
            self.mark = mark
            self.clock = clock
        }

        /// `.open`: it is up and marked. `.stop`: nothing more this launch. Either way the app stops looking.
        public func look() -> Step {
            guard !finished else { return .stop }
            let v: Verdict = verdict(moment())
            let now: Double = clock()
            confirming = nil
            switch waiter.look(v, at: now) {
            case .keepWaiting:
                // Never sooner than a twentieth of a second: a timer that fires a hair early looks once more.
                confirming = v == .show ? waiter.confirmIn(at: now).map { (s: Double) -> Double in max(0.05, s) } : nil
                return .keepWaiting
            case .stop:
                finished = true
                return .stop
            case .open:
                if open() {
                    mark()
                    finished = true
                    return .open
                }
                waiter.openFailed()
                return .keepWaiting
            }
        }

        /// Something else took over (the welcome from Help): no more looks.
        public func cancel() { finished = true }

        /// The longest a waiting card goes without a look of its own, so a missed notification can't strand it.
        public static let backstop: Double? = 60

        /// When the app should look again on its own, in seconds: when the screen will have been clear for a full
        /// second, to confirm it, else `backstop`; nil when finished. Any change in between looks at once, and doesn't
        /// move the confirmation.
        public var nextLook: Double? {
            if finished { return nil }
            return confirming ?? Presenter.backstop
        }
    }

    /// Why a card went (the preview logs it: `EnergyLog.cardClosed`). A click elsewhere no longer closes it.
    public enum CloseReason: String, Sendable, CaseIterable {
        /// Left untouched for `Countdown.duration` (the pointer over it pauses that).
        case timeout
        /// The small close button.
        case close
        case esc
        /// "Try the Meadow".
        case tryMeadow = "try"
        /// "Keep the …" or the "esc close" hint.
        case keep
        /// The displays changed.
        case screens
        /// The Meadow was picked elsewhere (the menu, Settings).
        case meadow
        /// The welcome opened from Help.
        case welcome

        /// The person answered it (or found the Meadow): never again. A timeout, a display change or the welcome
        /// taking over is not an answer: the card may come back (`Showings`).
        public var endsForGood: Bool {
            switch self {
            case .close, .esc, .tryMeadow, .keep, .meadow: return true
            case .timeout, .screens, .welcome: return false
            }
        }
    }

    /// Seconds of the card's countdown seen (it runs only while the card can be seen and the pointer is off it) after
    /// which its content counts as reached: faded in, the title typed. The pointer over the card counts too.
    public static let contentAfter: Double = 2

    // MARK: Its life across launches

    /// The Meadow card's showings, saved across quits and relaunches (`Handover.meadowShowingsKey`). It comes up once;
    /// if it goes without an answer (`CloseReason.endsForGood` false) it comes back after `returnAfter` of awake,
    /// unlocked time (sleep, the lock screen and the screensaver don't count), at most `maxShowings` times in all.
    public struct Showings: Codable, Equatable, Sendable {
        public static let maxShowings: Int = 3
        public static let returnAfter: Double = 3 * 3600
        /// The most one step of `accrue` may add: a step longer than that spanned a sleep, which doesn't count.
        public static let maxStep: Double = 60

        /// Showings that reached the screen.
        public var count: Int = 0
        /// Answered (try, keep, esc, the close button), the Meadow found, or the tour seen: never again.
        public var ended: Bool = false
        /// Awake, unlocked seconds since the last showing went unanswered.
        public var awake: Double = 0

        public init(count: Int = 0, ended: Bool = false, awake: Double = 0) {
            self.count = count
            self.ended = ended
            self.awake = awake
        }

        /// Never again.
        public var finished: Bool { ended || count >= Showings.maxShowings }
        /// It may come up now (the screen permitting): never shown, or unanswered and `returnAfter` has passed.
        public var due: Bool { !finished && (count == 0 || awake >= Showings.returnAfter) }

        /// It reached the screen.
        public mutating func shown() {
            count += 1
            awake = 0
        }

        /// It went: for good, or to come back later. `reached`: whether its content was in front of the person
        /// (`WhatsNew.contentAfter`). One cut short before that (a display change) didn't happen: it is owed again at
        /// once, not counted. An answer is an answer, reached or not.
        public mutating func closed(_ reason: CloseReason, reached: Bool = true) {
            if reason.endsForGood {
                ended = true
                awake = 0
            } else if !reached {
                count = max(0, count - 1)
                awake = Showings.returnAfter
            } else {
                awake = 0
            }
        }

        /// Never again (the tour was seen, the Meadow picked).
        public mutating func end() { ended = true }

        /// `seconds` passed; they count only while the screen could be seen, and at most `maxStep` at a time.
        public mutating func accrue(_ seconds: Double, seeable: Bool) {
            guard seeable, !finished, count > 0, seconds.isFinite, seconds > 0 else { return }
            awake += min(seconds, Showings.maxStep)
        }

        /// The saved state: the JSON, or a fresh one; the old once-only flag (`Handover.meadowCardKey`, set by the
        /// tour and by t9's card) means ended.
        public static func load(_ data: Data?, legacyShown: Bool) -> Showings {
            var s: Showings = data.flatMap { (d: Data) -> Showings? in try? JSONDecoder().decode(Showings.self, from: d) } ?? Showings()
            if s.count < 0 { s.count = 0 }
            if !s.awake.isFinite || s.awake < 0 { s.awake = 0 }
            if legacyShown { s.ended = true }
            return s
        }

        public func encoded() -> Data { (try? JSONEncoder().encode(self)) ?? Data() }
    }

    /// The card's time on screen: `duration` seconds untouched, paused while the pointer is over it (or the screen
    /// can't be seen). The line along its bottom edge shows `fraction`.
    public struct Countdown: Equatable, Sendable {
        public static let duration: Double = 20
        /// The most one step may take off: a longer gap is a stall (a sleep, a busy main thread), not time looked at.
        public static let maxStep: Double = 0.25

        public private(set) var remaining: Double = Countdown.duration

        public init() {}

        public mutating func advance(by seconds: Double, paused: Bool) {
            guard !paused, seconds.isFinite, seconds > 0 else { return }
            remaining = max(0, remaining - min(seconds, Countdown.maxStep))
        }

        /// 1 when it starts, 0 when it has run out.
        public var fraction: Double { remaining / Countdown.duration }
        public var expired: Bool { remaining <= 0 }
        /// `contentAfter` seconds of it looked at: the card's content has been in front of the person.
        public var contentReached: Bool { Countdown.duration - remaining >= WhatsNew.contentAfter }
    }

    /// The share of pixels drawn in an 8-bit RGBA bitmap (alpha last, `bytesPerRow` = width × 4): those whose alpha
    /// is above `threshold`, over all pixels. 0 for an empty bitmap. The preview's live check (`EnergyLog.cardDrawn`).
    public static func drawnShare(rgba: [UInt8], threshold: UInt8 = 8) -> Double {
        let pixels: Int = rgba.count / 4
        guard pixels > 0 else { return 0 }
        var drawn: Int = 0
        var i: Int = 3
        while i < rgba.count {
            if rgba[i] > threshold { drawn += 1 }
            i += 4
        }
        return Double(drawn) / Double(pixels)
    }

    // MARK: Where

    /// The card's width in the design; narrower only where the screen is.
    public static let width: CGFloat = 460
    static let margin: CGFloat = 8

    /// The card's width on a screen with this visible frame: the design's, or as much as fits with a margin each side.
    public static func width(visible: CGRect) -> CGFloat {
        let room: CGFloat = visible.width - 2 * margin
        return max(1, min(width, room))
    }

    /// Where the card goes, in screen coordinates (bottom-left origin): its frame, and the arrow's x in the card when
    /// it points at the icon. Under the icon, the arrow toward the card's right; with no usable icon, the top right of
    /// the visible frame. Kept inside `visible` either way (`size.width` should come from `width(visible:)`).
    public static func placement(size: CGSize, icon: CGRect?, visible: CGRect) -> (frame: CGRect, arrowX: CGFloat?) {
        let lo: CGFloat = visible.minX + margin
        let hi: CGFloat = max(lo, visible.maxX - margin - size.width)
        guard let icon else {
            let x: CGFloat = max(lo, visible.maxX - size.width - 12)
            let y: CGFloat = max(visible.minY, visible.maxY - 10 - size.height)
            return (CGRect(x: x, y: y, width: size.width, height: size.height), nil)
        }
        let preferred: CGFloat = icon.midX - size.width * 0.8
        let x: CGFloat = min(max(preferred, lo), hi)
        let top: CGFloat = min(icon.minY - 2, visible.maxY)
        let y: CGFloat = max(visible.minY, top - size.height)
        let frame = CGRect(x: x, y: y, width: size.width, height: size.height)
        let arrow: CGFloat = min(max(icon.midX - x, 24), max(24, size.width - 24))
        return (frame, arrow)
    }

    // MARK: The preview

    public enum Preview: Equatable, Sendable {
        /// The Meadow moving.
        case live
        /// One held frame: Low Power Mode (unless the person keeps it animating), or the Mac too hot.
        case still
        /// Nothing drawn: the screen can't be seen (locked, asleep, screensaver, another user's session).
        case stopped
    }

    /// The card's preview for the machine's state: the previews' rule (`PowerPolicy.preview`), Reduce Motion and Low
    /// Power as the desktop has them.
    public static func preview(_ i: PowerInputs) -> Preview {
        switch PowerPolicy.preview(i) {
        case .paused: return .stopped
        case .still: return .still
        case .live: return .live
        }
    }

    // MARK: The still's framing

    /// The part of the meadow the card's still shows, in the world's points (top-left origin), and what it holds.
    public struct Frame: Equatable, Sendable {
        public var crop: CGRect
        /// The butterfly it is framed on.
        public var butterfly: Int
        public var kind: ButterflyKind
        /// Whole blooms in it.
        public var flowersInside: Int
        /// Other butterflies the crop's edge cuts through.
        public var cut: Int
        /// Blooms the crop's edge cuts through.
        public var cutBlooms: Int
        /// How much of the butterfly's box blooms cover (0 clear).
        public var covered: Double
        /// Higher reads better (`frame`).
        public var score: Double
    }

    /// How far a butterfly reaches from its centre across and down the screen as drawn now: the painter's half-span
    /// across the wings (as open as their stroke shows them) and half-length along the body (longer with tails, `ButterflyPainter.drawButterfly`), turned
    /// to its heading, and a cell for the outline.
    public static func extent(_ b: Butterfly, in world: MeadowWorld) -> (x: Double, y: Double) {
        let open: Double = openness(b)
        let S: Double = world.breeze.unit
        let k: Double = world.depthScale(b.z) * b.size
        let span: Double = b.sp.span * 13 * S * k
        let hs: Double = span / 2 * open
        let tail: Double = b.sp.tailY > -9 ? 1.5 : 1.1
        let hb: Double = span * b.sp.aspect / 2 * tail
        let c: Double = abs(cos(b.heading)), s: Double = abs(sin(b.heading))
        let pad: Double = Double(world.cell.width)
        return (s * hs + c * hb + pad, c * hs + s * hb + pad)
    }

    /// How open its wings look from above, 0.1…1: each wing reaches out as far as its stroke shows it (`setPose`'s
    /// wl and wr). Half closed or less, it reads as a sliver.
    public static func openness(_ b: Butterfly) -> Double {
        max(0.1, cos(b.stroke - b.bank), cos(b.stroke + b.bank))
    }

    /// How well a kind reads at the card's size: the bold wings first, the pale white last.
    static func readable(_ k: ButterflyKind) -> Double {
        switch k {
        case .monarch: return 60
        case .morpho: return 50
        case .swallowtail: return 35
        case .white: return 0
        }
    }

    /// A crop of `size` inside a laid-out meadow: on one whole butterfly, wings open and clear of the blooms, beside a whole bloom,
    /// cutting as few other butterflies and blooms as it can; a big, bold butterfly wins. nil when no butterfly fits
    /// whole beside a bloom.
    public static func frame(_ world: MeadowWorld, size: CGSize) -> Frame? {
        let W = Double(size.width), H = Double(size.height)
        let area = world.terrain.bounds
        let m = 4.0
        typealias Box = (id: Int, x: Double, y: Double, ex: Double, ey: Double)
        func overlap(_ a: Box, _ b: Box) -> Double {
            let w: Double = min(a.x + a.ex, b.x + b.ex) - max(a.x - a.ex, b.x - b.ex)
            let h: Double = min(a.y + a.ey, b.y + b.ey) - max(a.y - a.ey, b.y - b.ey)
            return w > 0 && h > 0 ? w * h / (4 * a.ex * a.ey) : 0
        }
        let blooms: [Box] = world.flowers.all.compactMap { f in
            guard !f.fading, f.age > 0.5 else { return nil }
            let r: Double = f.radius * 1.12
            return (f.id, f.x + f.ox, f.y + f.oy, r, r)
        }
        let flying: [Butterfly] = world.flies.filter { !$0.leaving && !$0.entering }
        let flies: [Box] = flying.map { b in
            let e = extent(b, in: world)
            return (b.id, b.x, b.y, e.x, e.y)
        }
        func inside(_ o: Box, _ c: CGRect) -> Bool {
            let x0: Double = Double(c.minX), x1: Double = Double(c.maxX), y0: Double = Double(c.minY), y1: Double = Double(c.maxY)
            let across: Bool = o.x - o.ex >= x0 && o.x + o.ex <= x1
            let down: Bool = o.y - o.ey >= y0 && o.y + o.ey <= y1
            return across && down
        }
        func cutBy(_ o: Box, _ c: CGRect) -> Bool {
            let x0: Double = Double(c.minX), x1: Double = Double(c.maxX), y0: Double = Double(c.minY), y1: Double = Double(c.maxY)
            let across: Bool = o.x + o.ex > x0 && o.x - o.ex < x1
            let down: Bool = o.y + o.ey > y0 && o.y - o.ey < y1
            return across && down && !inside(o, c)
        }
        var best: (score: Double, frame: Frame)?
        for (i, b) in flies.enumerated() {
            let kind: ButterflyKind = flying[i].kind
            // Wings open, and clear of the blooms (flying over one, it reads as neither), unless it has landed on one
            // in bold colours: then the two read as one, the meadow's own moment. A white on a bloom never reads.
            let covered: Double = blooms.reduce(0) { n, f in n + overlap(b, f) }
            let onBloom: Bool = flying[i].state == .nectar && kind != .white
            guard openness(flying[i]) >= 0.6, covered <= 0.2 || onBloom else { continue }
            // Centres that keep this butterfly whole and the crop inside the meadow.
            let x0: Double = max(b.x + b.ex + m - W / 2, Double(area.minX) + W / 2)
            let x1: Double = min(b.x - b.ex - m + W / 2, Double(area.maxX) - W / 2)
            let y0: Double = max(b.y + b.ey + m - H / 2, Double(area.minY) + H / 2)
            let y1: Double = min(b.y - b.ey - m + H / 2, Double(area.maxY) - H / 2)
            guard x0 <= x1, y0 <= y1 else { continue }
            for f in blooms {
                // And most of a bloom (its centre well in, at most its outer petals cut): the centres both allow,
                // nearest the point between them.
                let fex: Double = 0.6 * f.ex, fey: Double = 0.6 * f.ey
                let fx0: Double = max(x0, f.x + fex - W / 2), fx1: Double = min(x1, f.x - fex + W / 2)
                let fy0: Double = max(y0, f.y + fey - H / 2), fy1: Double = min(y1, f.y - fey + H / 2)
                guard fx0 <= fx1, fy0 <= fy1 else { continue }
                let cx: Double = min(max((b.x + f.x) / 2, fx0), fx1)
                let cy: Double = min(max((b.y + f.y) / 2, fy0), fy1)
                let crop = CGRect(x: cx - W / 2, y: cy - H / 2, width: W, height: H)
                let whole: Int = blooms.reduce(0) { n, g in n + (inside(g, crop) ? 1 : 0) }
                let cutBlooms: Int = blooms.reduce(0) { n, g in n + (cutBy(g, crop) ? 1 : 0) }
                let cut: Int = flies.reduce(0) { n, o in n + (o.id != b.id && cutBy(o, crop) ? 1 : 0) }
                let big: Double = min(b.ex, b.ey)
                let penalty: Double = 100 * Double(cut) + 25 * Double(cutBlooms) + (onBloom ? 0 : 60 * covered)
                let score: Double = big + readable(kind) + 4 * Double(min(whole, 3)) - penalty
                if best == nil || score > best!.score {
                    best = (score, Frame(crop: crop, butterfly: b.id, kind: kind, flowersInside: whole, cut: cut,
                                         cutBlooms: cutBlooms, covered: covered, score: score))
                }
            }
        }
        return best?.frame
    }

    /// The meadow the card's still is cut from: a few previews' worth, so there's a butterfly to frame, and narrow
    /// enough to keep the preview's own cell (`GridSpec.cell(forWidth:)` reaches 9 pt at 1,054 pt), so the still
    /// looks as the live preview does.
    public static func stillArea(_ preview: CGSize) -> CGSize {
        let w: CGFloat = min((preview.width * 2.4).rounded(), 1040)
        return CGSize(width: max(w, preview.width), height: (preview.height * 4).rounded())
    }

    /// The seeds tried for the still; the best frame among them wins.
    public static let stillSeeds: [UInt64] = Array(1...96)

    /// A meadow at `settings` laid out over `area` with `cell`, settled (the still's frame, as `StillRenderer` makes it).
    public static func stillWorld(_ settings: Settings, seed: UInt64, area: CGSize, cell: CGSize) -> MeadowWorld {
        var s = settings
        s.habitat = .meadow
        let sim = MeadowSim(settings: s, seed: seed)
        sim.layout(terrain: .single(width: area.width, height: area.height), cell: cell, settings: s)
        sim.settle()
        return sim.world
    }

    /// The seed and crop for the card's still: the best-reading frame over `stillSeeds`.
    public static func stillFrame(_ settings: Settings, preview: CGSize, cell: CGSize) -> (seed: UInt64, frame: Frame)? {
        let area = stillArea(preview)
        var best: (seed: UInt64, frame: Frame)?
        for seed in stillSeeds {
            let world = stillWorld(settings, seed: seed, area: area, cell: cell)
            guard let f = frame(world, size: preview) else { continue }
            if best == nil || f.score > best!.frame.score { best = (seed, f) }
        }
        return best
    }
}
