import Foundation
// TEMPORARY during l2: constants not yet moved to where they are used.
extension MeadowTuning {
    static let downwash = 1.0
    static let nod = 1.0
    static let density = 0.85
    static let leaves = 0.9
    static let clickLimit = 12
    static let sizeLow = 0.75
    static let sizeHigh = 1.4
    static let wingbeat = 0.5
    static let lurch = 2.0
    static let zigzag = 1.29
    static let glide = 0.1
    static let turning = 1.23
    static let bob = 1.0
    static let height = 0.5
    static let ease = 1.0
    static let visits = 0.35
    static let stay = 0.25
    static let bask = 0.2
    static let hunger = 1.0
    static let warmth = 1.0
    static let sense = 12.0
    static let touchGo = 0.25
    static let boldness = 1.0
    static let airClose = 60.0
    static let airFlush = 120.0
    static let relay = 0.6
    static let spaceByHeight = true
    static let holdTime = 3.0
    static let answerGap = 5.0
    static let green = 0.69
    static let grass = 1.0
    static let sparkle = 1.0
    /// The cell, the unit and the pace (html:655, 308).
    public enum Unit {
        /// `S = cw / 13`: sketch points per point at the app's cell width.
        public static let referenceCell = 13.0
        /// The port's guard: the cell width the meadow uses is held to this (the sketch's are 8–13 pt, html:655,
        /// as the app's `GridSpec.cell(forWidth:)`); one that isn't a positive number is 13. So S stays a usable
        /// scale: a subnormal width can't underflow it to 0.
        public static let cellRange = 2.0...100.0
        /// The sketch's Slow motion (`timeScale`, 0.05…1.5, html:308): the pace a step's real time is divided by. The
        /// app's speed setting (0.5…1.5) lies inside it; one that isn't a positive number is 1.
        public static let paceRange = 0.05...1.5
        /// The port's guard: places are held to ±1e7 pt before the wind's arithmetic (a desk is under 1e5 pt), so
        /// no product overflows.
        public static let coordinateLimit = 1e7

        /// The cell width the meadow uses for `w`.
        public static func cellWidth(_ w: Double) -> Double {
            guard w.isFinite && w > 0 else { return referenceCell }
            return min(cellRange.upperBound, max(cellRange.lowerBound, w))
        }

        /// The pace the meadow uses for a speed setting `v`.
        public static func pace(_ v: Double) -> Double {
            guard v.isFinite && v > 0 else { return 1 }
            return min(paceRange.upperBound, max(paceRange.lowerBound, v))
        }
    }

    /// The breeze: a slowly turning wind with gust bands rolling downwind (`updateWind`, `gustAt`, `windAt`,
    /// html:724–753).
    public enum Wind {
        /// Direction, rad: `0.35 + 1.1 · n1(t · 0.013, 91)` (html:725).
        public static let directionMean = 0.35
        public static let directionSwing = 1.1
        public static let directionRate = 0.013
        public static let directionNoise = 91.0
        /// Base speed, pt/s: `26 · S · breeze · (0.75 + 0.35 · n1(t · 0.05, 17))` (html:727).
        public static let baseSpeed = 26.0
        public static let baseMean = 0.75
        public static let baseSwing = 0.35
        public static let baseRate = 0.05
        public static let baseNoise = 17.0
        /// Gust bands: 300 · S pt along the wind by 520 · S across it, rolling downwind at 0.42 bands/s (html:733–734).
        public static let bandAlong = 300.0
        public static let bandAcross = 520.0
        public static let bandRoll = 0.42
        /// Two value-noise octaves, 0.62 · vnoise(a, b, 5) + 0.38 · vnoise(2.3a + 3.3, 1.9b, 9) (html:735).
        public static let octave1 = 0.62
        public static let octave1Noise = 5.0
        public static let octave2 = 0.38
        public static let octave2Noise = 9.0
        public static let octave2Along = 2.3
        public static let octave2Shift = 3.3
        public static let octave2Across = 1.9
        /// Gust strength `smooth(0.42, 0.82, g)` (html:736).
        public static let gustFrom = 0.42
        public static let gustTo = 0.82
        /// Speed at a point: `base · (0.2 + 1.7 · gust)` (html:741). At breeze 1.7 and S = 1 it peaks at
        /// 26 · 1.7 · 1.1 · 1.9 ≈ 92 pt/s.
        public static let lull = 0.2
        public static let gustGain = 1.7
    }

    /// The air the pointer stirs and the wings' downwash: two fields on one coarse grid (`pfInit`, `updateWind`,
    /// `stir`, `wash`, `stirStep`; html:722–730, 755–764, 1625–1633, 1987–1996).
    public enum Stir {
        /// Grid spacing `PG = 48 · S` pt (html:723).
        public static let grid = 48.0
        /// Both fields decay as `exp(−1.6 · dt)` each step: a half-life of ln 2 / 1.6 ≈ 0.43 s (html:728).
        public static let decay = 1.6
        /// A stir writes within 3 grid cells, weight `(1 − d)² · 0.16`, clamped to ±260 pt/s (html:756–762).
        public static let radius = 3.0
        public static let gain = 0.16
        public static let limit = 260.0
        /// Each step stirs along the way the pointer went since the last step, at its speed as you moved it
        /// (`d / (dt / timeScale)`, each axis clamped to ±1500 pt/s), with an impulse of 60 · dt × that speed,
        /// split into one stir per 48 · S pt of the way (html:1987–1996). Only the pointer's latest position counts:
        /// at 30 Hz input every other step's way is empty and the next one twice as long, as in the sketch. The port
        /// stirs one way the sketch drops: the way the pointer went between the last step and leaving
        /// (`Breeze.pointerLeft`).
        public static let speedLimit = 1500.0
        public static let impulseRate = 60.0
        /// The port's guard: a way is split into at most this many stirs (a real step's way is a few grid
        /// spacings; only a broken jump comes near it).
        public static let maxStirs = 100_000.0
        /// Downwash (`wash`, html:1625–1633): outward from the butterfly, weight `1 − d / radius`, clamped to ±200.
        public static let washLimit = 200.0
        /// Under a butterfly with z < 0.35 on each downstroke: `520 · S · downwash · (1 − z / 0.35) · sinθ · dt`
        /// within 1.2 spans (html:1770).
        public static let washBelow = 0.35
        public static let washFlight = 520.0
        public static let washFlightRadius = 1.2
        /// A swallowtail fluttering on a flower: `300 · S · downwash · sinθ · dt` within 1.0 span (html:1900).
        public static let washFlutter = 300.0
        public static let washFlutterRadius = 1.0
        /// The port's guard: a wash reaches at most this many grid spacings.
        public static let washReach = 1e4
        /// The port's guard: the grid never holds more than this many samples (a huge or broken viewport widens the
        /// spacing instead of allocating without bound). Real desks stay far below it (six 6K screens: ~30 000).
        public static let maxSamples = 1 << 20
    }

    /// Flowers seen from above (`KIND`, `makeFlower`, `plant`, `stepFlowers`; html:769–976).
    public enum Flowers {
        /// Bloom radius `R = r · S · flowerSize · U(0.82, 1.18)` (html:784).
        public static let sizeLow = 0.82
        public static let sizeHigh = 1.18
        /// Patches: `max(1, round(area / (190000 · S²) · density))` (html:820); the port counts per screen.
        public static let patchArea = 190_000.0
        /// Each patch centre is the best of 10 candidates for distance from the others, 20 · S from the edges
        /// (html:822–828).
        public static let patchCandidates = 10
        public static let patchMargin = 20.0
        /// A patch's blooms lie within `r · S · flowerSize · (1.6 + 0.5 · n)` of its centre, up to 14 tries each
        /// (html:832–835).
        public static let patchSpread = 1.6
        public static let patchSpreadPerBloom = 0.5
        public static let bloomTries = 14
        /// Blooms may lie up to 10 pt past the screen's edge (html:839). The port: past a real edge only, never in a
        /// gap between screens and never across an edge two screens share.
        public static let edgeSlack = 10.0
        /// No overlap: centres at least `(R1 + R2) · 1.05` apart (html:842).
        public static let spacing = 1.05
        /// The port's guard on a huge viewport: at most this many patches per screen.
        public static let maxPatches = 4000
        /// The head on its stem is a damped spring: ζ 0.12 at the kind's f0, forced by
        /// `wind · |wind| · 0.0035 · (1 + 0.6 · R / (30 · S))`, its offset capped at 0.45 R (html:965–974).
        public static let zeta = 0.12
        public static let drag = 0.0035
        public static let dragBySize = 0.6
        public static let dragSize = 30.0
        public static let swingLimit = 0.45
        /// Growth: `age += dt / 2.2`, drawn at `easeOutBack(age)` with overshoot 1.4 (html:963, 1282).
        public static let growTime = 2.2
        public static let growOvershoot = 1.4
        /// Fed: lit back up while a butterfly feeds on it, eased at 1.6/s (html:961).
        public static let liftRate = 1.6
        /// Visited: the disc dims for 20–40 s after a visit (html:1543), by `smooth(0, 0.35, left / of)` (html:986):
        /// fully for the first 65 % of the time, easing back over the last 35 %.
        public static let dimLow = 20.0
        public static let dimHigh = 40.0
        public static let dimEase = 0.35
        /// A flower's reach (how far its drawing goes): `max(1.15 R, longest leaf) + 2 cells` (html:802).
        public static let reachHead = 1.15
        public static let reachCells = 2.0
    }


    /// Mustard's florets (html:805–809): `RI(6, 9)` small four-petalled flowers in a loose spiral raceme, at
    /// `R · (0.18 + 0.78 · √((i + 0.5) / m))`, the golden angle 2.39996 apart from the bloom's turn, each
    /// `R · U(0.26, 0.34) · (1 − 0.25 · i / m)` across, the first still a bud.
    public enum Florets {
        public static let count = 6...9
        public static let inner = 0.18
        public static let spread = 0.78
        public static let turn = 2.39996
        public static let sizeLow = 0.26
        public static let sizeHigh = 0.34
        public static let shrink = 0.25
    }

    /// Clicks on the meadow (`clickAt`, `touchFlower`, `limitClicked`, `fadeFlower`; html:886–954).
    public enum Clicks {
        /// A click hits a bloom within `max(R · grow, 0.35 R) + 0.5 · cell` of its swaying head (html:895).
        public static let hitBloom = 0.35
        public static let hitCells = 0.5
        /// A touch nods the head away from the click: `0.25 · R · 2π · f0 · nod`, less by `1 − offset / 0.45 R`
        /// (down to 0.2) when it is already swung (html:930). A click within 0.15 R of the head nods it a random way.
        public static let touchNod = 0.25
        public static let touchCentre = 0.15
        public static let touchLeast = 0.2
        /// The puff: 8 pollen sparks, 3 if touched again within 0.5 s; at 15–45 · S pt/s from within 0.3 R, pushed
        /// 20 · S pt/s away from the click, living 0.7–1.4 s (html:932–936).
        ///
        /// The sketch's test is `simT − (f.touchT || −9) < 0.5` (html:932): its `||` treats a touch at simulation time
        /// 0 as never touched, so touches at time 0 all puff 8. The port's deviation: `touchedAt` starts at −9 and a
        /// touch at time 0 counts, so a second touch within 0.5 s of one at time 0 puffs 3 (and draws 5 fewer sparks'
        /// worth from the input stream than the sketch would there). Only a touch in the first step differs.
        public static let puff = 8
        public static let puffAgain = 3
        public static let puffWithin = 0.5
        public static let neverTouched = -9.0
        public static let puffSpeedLow = 15.0
        public static let puffSpeedHigh = 45.0
        public static let puffFrom = 0.3
        public static let puffPush = 20.0
        public static let puffLifeLow = 0.7
        public static let puffLifeHigh = 1.4
        /// A new bloom: 16 sparks at 20–70 · S pt/s, living 1.2–2.2 s (html:908–911).
        public static let bloomSparks = 16
        public static let bloomSpeedLow = 20.0
        public static let bloomSpeedHigh = 70.0
        public static let bloomLifeLow = 1.2
        public static let bloomLifeHigh = 2.2
        /// The sparks wait in a buffer of this many for the world's dust (`Flowers.takeSparks`, which the world calls
        /// every step). The port's: a spark past it is dropped (its random numbers are still drawn, so the input stream
        /// keeps the sketch's order). Between two takes it holds 16 new blooms' sparks (16 each) or 32 touches' (8
        /// each); 30 new blooms in one step ask for 480 and keep 256.
        public static let sparkBuffer = 256
        /// Over the limit, the oldest clicked flower closes and fades over `FADE_S` = 2 s (html:886).
        public static let fadeTime = 2.0
        /// The port's cap on flowers fading at once (the sketch has none): past it the most faded one goes at once,
        /// so clicks faster than the meadow steps, or relayouts in a row, can't pile up fading flowers. A person
        /// clicking ten times a second keeps about 20 fading, so the look never meets it.
        public static let fadingMost = 32
        /// A landing nods the flower `0.12 · R · size · 2π · f0 · nod` along the butterfly's way; a take-off kicks it
        /// half as much back (html:1532–1536, 1546, 1579).
        public static let landingNod = 0.12
    }

    /// Relayout (the sketch's `resize`, html:3076–3082).
    public enum Relayout {
        /// The sketch replants (`replant(false)`) when the window changes by more than 80 pt either way
        /// (html:3081), and keeps only clicked flowers still on it (html:870). The port's rules (the sketch's
        /// re-check, finding 4, and m1's review, finding 2):
        /// - it replants when a screen moves or changes size by more than this, when screens come or go, and when
        ///   the cell size changes (S changes every size, so the replant's sizing transition runs);
        /// - at any size of change, a flower the change leaves off the screens closes and fades over 2 s rather
        ///   than vanishing: a clicked one whose centre is off the screens, a planted one that stood on a screen
        ///   and no longer does (the 10 pt planting slack is for new planting only), and one that may no longer
        ///   stand where it is (in a gap, or past a shared edge);
        /// - a replant keeps every fading flower until its fade ends.
        public static let replantBeyond = 80.0
    }
}
