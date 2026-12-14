'use strict';
/* ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════
   The crab's mind (docs/plans/2026-12-12-crab-life.md; beach2f, redone for the new frame in beach2m, the page's 4c):
   what it senses, how nervous it is, how hungry, what it does about it. Named states with timers in the family's
   pattern (Weaver.swift, Jumper.swift), the page's "What sets off what" as one table, and small critter life in every
   state but freeze.

   The frame (4c): home is off screen, just below the bottom edge; it comes up onto the strip to hang out and goes
   down to the wet sand to feed, and sometimes goes home a while. No hole on screen: to hide it digs itself into the
   sand where it is, eyes up, and heaves out again. Feeding follows the waves: down after a drain, back up or dug in
   and braced as the next run-up comes, now and then caught and tumbled. After a good feed it is full and chills
   (hangs out, grooms, sits dug in); hunger comes back slowly, at a different pace every time.

   Portable: plain numbers and fixed arrays, no allocation once made, nothing only a browser can do. One seeded
   stream drives every choice, so a seed repeats a run. The body (crab-body.html) reads `cmd` every frame; the host
   fills `cur` (the pointer), `wetAge` (how long since the water covered the sand under it) and hands over the water
   window it read back (see sense()).

   The gestures (beach2q, the page's 4d): a click drops a sand flea (crab-flea.js; the host fills `prey`). Hungry, it
   spots one, turns, eyes up, stalks it stop-start, pounces and eats it with its claws to its mouth; it catches most,
   not all. Full, it watches it, and only sometimes goes after it. Waves still come first (every gesture state gives
   way to the table's reactions).

   Drives, not scripts (beach2s, the page's 4e; the pointer first): a few drives rise and fall with what it senses and
   what happened, and it goes where they pull. Fear: something moving near it, faster or coming at it; it falls back
   on its own. Curiosity: the pointer gentle or still on the beach; it wears off the longer it stays by it. Familiarity
   with the pointer: grows while it is near and nothing bad happens, shrinks with each fright. How close it comes is
   where curiosity and wariness balance (drives()); a jump in fear is a flinch, a hop back or a run, by how big it
   is (fright()). The states are its moves.
   ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════ */
(function () {
const TAU = 2 * Math.PI, UP = -Math.PI / 2;           // up the screen is toward the sea
const clamp = (x, a, b) => Math.max(a, Math.min(b, x));
const smooth = (a, b, x) => { const t = clamp((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t); };
const hyp = (x, y) => Math.sqrt(x * x + y * y);
const angleDiff = (a, b) => { let d = (b - a) % TAU; if (d > Math.PI) d -= TAU; if (d < -Math.PI) d += TAU; return d; };

// The one speed rule (m/s): top 0.55 (about 38 cells a second across); at 15 fps it steps back instead of dashing.
const TOP = 0.55, TOP15 = 0.22, SCUTTLE = 0.36, WALK = [0.1, 0.26], DEC = 0.25;

// The states. dur: seconds (lo, hi), stretched by nerves (× 1 + nd × nerve; negative: shorter when nervous).
// life: what critter life runs (1 eyes wander, 2 claws pick and wipe, 4 legs shuffle, 8 small turns, 16 walk in
// bouts). prio: what may interrupt it (an event of lower priority is ignored). stand: body height.
const S = { REST: 0, FORAGE: 1, HOME: 2, AWAY: 3, STARTLE: 4, FREEZE: 5, STEPBACK: 6, FLEE: 7, DUGIN: 8, THREAT: 9,
  TUMBLE: 10, WANDER: 11, GROOM: 12, STALK: 13, POUNCE: 14, EAT: 15, WATCH: 16, CURIOUS: 17 };
const NAMES = ['rest', 'forage', 'home', 'away', 'startle', 'freeze', 'step back', 'flee', 'dug in', 'threat', 'tumble',
  'wander', 'groom', 'stalk', 'pounce', 'eat', 'watch', 'curious'];
const TABLE = [
  //  dur lo, hi   nd    life  prio stand
  [  10,   24, -0.2,  31,   0,  0.42],   // rest: hanging out in view, eyes idly turning, settling lower (shorter when nervous)
  [  30,   75, -0.3,  27,   0,  0.45],   // forage: down onto the wet sand after a drain, picking, following the waves
  [   0,    0,   0,    25,   0,  0.45],   // home: down off the bottom edge in bouts
  [   4,   14,  0.6,    0,   2,  0.42],   // away: at home, off screen (longer when nervous)
  [0.25,  0.6,  0.5,    1,   1,  0.45],   // startle: a short freeze, the eyes flick, then carry on
  [ 0.5,  1.3,  0.6,    0,   3,  0.40],   // freeze: only the eyes move
  [   0,    0,   0,     9,   1,  0.48],   // step back: uphill of the water (or away from the pointer)
  [   0,    0,   0,     0,   4,  0.62],   // flee: run, home or uphill
  [   6,   16,  0.6,    1,   2,  0.30],   // dug in: in the sand where it is, eyes up; then it heaves out
  [ 1.2,  2.4,   0,     1,   3,  0.50],   // threat: up on the back legs, claws raised, facing it
  [ 0.8,  1.3,   0,     0,   5,  0.30],   // tumble: spun round and slid down the slope, legs splayed
  [   0,    0,   0,    27,   0,  0.45],   // wander: along the strip in bouts, a pick here and there
  [ 1.6,  3.2,   0,     4,   0,  0.40],   // groom: the claws wipe each eye, then the mouth
  [   8,   18, -0.2,    0,   0,  0.47],   // stalk: turned to a flea, eyes up, dash and freeze toward it
  [0.25, 0.4,    0,     0,   1,  0.58],   // pounce: a lunge at it, claws out
  [ 2.4,  4.2,   0,     5,   0,  0.40],   // eat: the claws to the mouth in turn
  [   3,    7,   0,     5,   0,  0.44],   // watch (full): eyes and body turned to the flea
  [   0,    0,   0,    15,   0,  0.44],   // curious: by the pointer, where the pulls balance; edging in, or back
];
// The stalk's stop-start approach: dash (s), freeze (s), speed (m/s), how close it comes (m, shell's middle to the flea).
const GAIT = [0.18, 0.4, 0.3, 0.9, 0.38, 0.5, 0.15];
const SIGHT = 1.0, PREY = 5;                  // how far it spots a flea (m); prey stride
// The pointer in the drives: how far it is noticed (m), how quickly nearness falls off (m), and the fright sizes
// (fear rising this far above what it has already reacted to): a flinch, a hop back, a run.
const P_SIGHT = 1.3, P_NEAR = 0.35, FLINCH = 0.12, HOP = 0.25, RUN = 0.5;
// Why it is dug in: to sit a while (chill), to hide (a scare), to brace (a run-up washing over it).
const DUG_SIT = 0, DUG_HIDE = 1, DUG_BRACE = 2;
// What it does next when nothing sets it off (choose()): feed, hang out, wander, groom, sit dug in, go home.
const WANT = { FORAGE: 0, REST: 1, WANDER: 2, GROOM: 3, SIT: 4, HOME: 5 }, NW = 6;
// What sets off what (the page's table): the usual response, and when nervous or caught late.
// (The pointer is not in the table: it moves the drives, PTR only marks it as the cause.)
const E = { WAVE: 0, WATER: 1, FLASH: 2, ALARM: 3, SCARE: 4, LAND: 5, PTR: 6 };
const REACT = [
  [S.STEPBACK, S.FREEZE],   // a run-up coming: step back uphill (or dig in and brace) | freeze, then dash uphill
  [S.STEPBACK, S.TUMBLE],   // water reaches it: scuttle up out of it | pushed or tumbled, then right itself and run
  [S.STARTLE,  S.FREEZE],   // a sparkle or glow flash close by: small startle | freeze
  [S.STARTLE,  S.STARTLE],  // nothing it can name (noise): a small startle
  [S.FREEZE,   S.FREEZE],   // now and then something scares it: freeze, then home or dug in
  [S.STARTLE,  S.FREEZE],   // a flea dropped right beside it: a flinch | freeze
];
// After a freeze: 0 carry on, 1 hide (home if the edge is close, else dig in), 2 dash uphill.
const AFTER_RESUME = 0, AFTER_HIDE = 1, AFTER_UPHILL = 2;

function rng(seed) { let a = seed >>> 0; return () => { a = (a + 0x6D2B79F5) >>> 0; let t = a; t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return (t ^ (t >>> 14)) >>> 1; }; }   // 31 bits: a small integer, never boxed
const R31 = 2147483648;

class CrabMind {
  // hx, hy: home, just below the bottom edge (m); edge: the bottom edge (y, m); bounds: where it may go on screen
  // [x0, x1, y0, y1]; fps: the app's drawn rate (60, 30, 15); dt: the fixed step it is updated at (s).
  constructor(seed, hx, hy, edge, bounds, fps, dt) {
    this.next = rng(seed * 7919 + 17);
    this.hx = hx; this.hy = hy; this.edge0 = edge; this.bounds = bounds; this.fps = fps; this.dt = dt;
    // Hunger: 0 full, 1 starving. It comes back at its own pace after each meal (hRate, per second); food: eaten this feed.
    this.hunger = 0.5 + 0.35 * this.rand(); this.hRate = 1 / 90; this.food = 0; this.meal = 1; this.full = 0; this.picks = 0;
    this.want = new Float64Array(NW); this.last = -1; this.task = S.REST; this.why = DUG_SIT; this.clean = 0.1; this.homeW = 0.1;
    this.cause = -1; this.feedLeft = 0; this.braces = 0; this.meals = 0; this.wasWet = 0; this.dryT = 0; this.heave = 0;
    this.state = S.REST; this.timer = 2; this.t = 0; this.since = 0;
    this.nerve = 0.2; this.after = AFTER_RESUME; this.resume = S.REST; this.resumeT = 2;
    // The drives (drives()), each 0 to 1: fear, curiosity, familiarity with the pointer, and how used to it it has
    // got (its curiosity wears off). felt: the fear it has already reacted to; react, peak: a fright on its way (a
    // moment's reaction time, sized by the fear it reaches). motion: how much the pointer is moving; gap: where the
    // pulls balance (m).
    this.fear = 0; this.curious = 0; this.fam = 0; this.bored = 0; this.felt = 0; this.react = 0; this.peak = 0; this.motion = 0; this.gap = 0.3;
    this.gx = hx; this.gy = hy; this.spd = 0; this.moving = false; this.run = false; this.attn = UP;
    this.bout = 0; this.boutV = 0.18; this.pausing = 0;
    this.reach = edge - 0.35;                          // how far up the last run-ups came (m): below it the sand is wet
    this.refr = new Float64Array(7).fill(-99);         // when each event last set something off
    this.eyeT = new Float64Array(2); this.eyeL = new Float64Array(2); this.flickT = new Float64Array(2);
    this.pickT = 0; this.pickS = 0; this.pickOn = 0; this.wipe = 0; this.lifeT = 2; this.jit = 0; this.turnT = 3;
    this.startles = 0; this.scares = 0; this.onState = null; this.attnH = UP; this.x = hx; this.y = hy; this.gt = 9;
    // The senses, reduced from the water window each frame (sense()), the pointer and the sand (filled by the host).
    this.wet = 0; this.fx = 0; this.fy = 0; this.arrive = 99; this.edge = -1; this.light = 0; this.lightWas = 0; this.wetAge = 999; this.arriveN = 0;
    this.cur = { on: false, x: 0, y: 0, vx: 0, vy: 0, beach: 0 };   // beach: over the sand or swash
    // The fleas, as the host sees them (beach2q): x, y, kind (0 none, 1 on the sand, 2 in the air, 3 in the water,
    // 4 neither: going under, held), seconds since it last moved, its alarm. prey: which it is after (-1 none).
    this.prey = new Float64Array(3 * PREY); this.tgt = -1; this.sure = 0; this.ignoreT = 0; this.near0 = 0.3;
    this.dash = 0; this.halt = 0; this.dashV = 0; this.lookA = 0;
    // What the body reads every frame. dug: 1 to dig in where it stands; dugFast: quickly (bracing); ball: drop a
    // sand ball this frame (it has fed a few picks' worth).
    this.cmd = { vx: 0, vy: 0, acc: 1.2, heading: UP, turnK: 55, stand: 0.42, threat: 0, carry: 0.06, freeze: 0, skid: 0,
      eyes: new Float64Array([1, 1]), look: new Float64Array(2), pick: new Float64Array(2), shuffle: -1, tumble: 0,
      groom: new Float64Array(2), dug: 0, dugFast: 0, ball: 0, strike: 0, miss: 0, take: 0, eaten: 0 };   // (flea k + 1)
  }
  get name() { return NAMES[this.state]; }
  rand() { return this.next() / R31; }
  r(lo, hi) { return lo + (hi - lo) * this.rand(); }
  set(st, dur) {
    const T = TABLE[st];
    this.state = st; this.since = 0;
    this.timer = dur !== undefined ? dur : this.r(T[0], T[1]) * Math.max(0.3, 1 + T[2] * this.nerve);
    if (this.onState) this.onState(st, this.t);
  }
  goTo(x, y, spd, run) {
    const b = this.bounds;
    // Off the bottom edge only on the way home (going home, or fleeing there).
    const home = this.state === S.HOME || (this.state === S.FLEE && y >= this.hy - 0.01);
    this.gx = clamp(x, b[0], b[1]); this.gy = clamp(y, b[2], home ? this.hy : b[3]); this.spd = spd; this.run = run; this.moving = true; this.bout = 0;
  }
  top() { return this.fps <= 15 ? TOP15 : TOP; }
  // Where it hangs out: on the strip, about a body's length above the bottom edge.
  stripY() { return this.edge0 - this.r(0.1, 0.17); }
  onScreen() { return this.y < this.edge0 + 0.02; }
  away() { return this.state === S.AWAY || (this.state === S.HOME && !this.onScreen()); }
  dugIn() { return this.state === S.DUGIN; }

  // The water around it, read back from the sim one frame late: n × n texels from (x0, y0), dx and dy apart (m);
  // each texel depth (m), flow (m/s), light (glow, or 1 for a fresh flash). Reduced to a few numbers in one pass:
  // depth and flow under the body, how soon water running up from the sea gets here, where the water's edge is
  // straight seaward, and the brightest light close by.
  sense(win, n, x0, y0, dx, dy, cx, cy) {
    let wsum = 0, fx = 0, fy = 0, arrive = 99, edge = -1, light = 0, cnt = 0;
    for (let j = 0; j < n; j++) {
      const ry = y0 + (j + 0.5) * dy - cy;
      for (let i = 0; i < n; i++) {
        const rx = x0 + (i + 0.5) * dx - cx, o = (j * n + i) * 4, h = win[o];
        const d2 = rx * rx + ry * ry;
        if (d2 < 0.0081) { wsum += h; fx += h * win[o + 1]; fy += h * win[o + 2]; cnt++; }          // under the body
        if (d2 > 0.026 && d2 < 0.064 && win[o + 3] > light) light = win[o + 3];   // 16 to 25 cm off: not its own legs' wake
        if (h < 0.0006) continue;
        if (Math.abs(rx) < 0.1 && ry < 0 && ry > edge) edge = ry;   // the water's edge straight seaward
        // Water running up toward it, felt through the sand: a front at speed v climbs about v² / 2a further up the
        // slope, slowing as it goes (a: about 0.25 m/s² in this sim, measured: run-ups at 0.3 to 0.45 m/s climb about
        // 0.4 m, pushed on by the water behind them).
        const v = win[o + 2], dist = -ry - 0.06;
        if (dist > 0 && Math.abs(rx) < 0.18 && v > 0.08 && v * v > 2 * DEC * dist) arrive = Math.min(arrive, dist / (0.75 * v));
      }
    }
    this.wet = cnt ? wsum / cnt : 0; this.fx = wsum > 1e-6 ? fx / wsum : 0; this.fy = wsum > 1e-6 ? fy / wsum : 0;
    // (A run-up counts once it has been felt three frames running: a single jet at a draining edge is not one.)
    this.arriveN = arrive < 99 ? this.arriveN + 1 : 0;
    this.arrive = this.wet > 0.0008 ? 0 : this.arriveN >= 3 ? arrive : 99; this.edge = edge > -1 ? cy + edge : -1;
    this.lightWas = this.light; this.light = light;
  }

  // An event from the table: what it does now depends on how nervous it is, and whether it was caught late.
  event(e, late) {
    const T = TABLE[this.state], nerv = late || this.rand() < 0.7 * smooth(0.5, 1, this.nerve);
    const st = REACT[e][nerv ? 1 : 0];
    if (this.away()) return false;                           // off screen at home: nothing reaches it
    if (this.dugIn()) {                                      // dug in: a scare keeps it down (the eyes duck a moment)
      if (e === E.SCARE || e === E.FLASH) {
        this.refr[e] = this.t; this.cause = e; this.timer = Math.max(this.timer, this.r(2, 5)); this.flickT[0] = this.flickT[1] = this.r(0.4, 0.9);
        if (e !== E.FLASH) this.nerve = Math.min(1, this.nerve + 0.2);
        return true;
      }
      return false;
    }
    if (st < 0 || TABLE[st][4] < T[4] || (st === this.state && st !== S.STEPBACK)) return false;
    this.refr[e] = this.t;
    if (this.state === S.FORAGE) this.feedLeft = this.timer;   // the feed goes on after, with the time it had left
    if (st === S.STARTLE) { this.startles++; this.nerve = Math.min(1, this.nerve + 0.06); if (this.state !== S.STARTLE && this.state !== S.FREEZE) { this.resume = this.state; this.resumeT = this.timer; } this.set(S.STARTLE); }
    else if (st === S.FREEZE) {
      if (this.state !== S.FREEZE && this.state !== S.STARTLE) { this.resume = this.state; this.resumeT = this.timer; }
      this.cause = e;
      this.after = e === E.WAVE ? AFTER_UPHILL : e === E.SCARE ? AFTER_HIDE : AFTER_RESUME;
      if (this.after === AFTER_HIDE) { this.scares++; this.nerve = Math.min(1, this.nerve + 0.35); }
      else this.nerve = Math.min(1, this.nerve + (e === E.WAVE ? 0.06 : 0.15));
      this.set(S.FREEZE, e === E.WAVE ? this.r(0.15, 0.35) : undefined);
    } else if (st === S.STEPBACK) {
      // A run-up coming while it feeds: now and then, if it's calm and the water is still a moment off, it digs in
      // where it is and braces instead, and lets the water wash over it.
      if (e === E.WAVE && this.state === S.FORAGE && this.nerve < 0.5 && this.arrive > 0.7 && this.rand() < 0.3) { this.digIn(DUG_BRACE); return true; }
      const up = e === E.WATER ? 0.3 : this.r(0.16, 0.3);
      if (this.state === S.STEPBACK && this.gy > this.y + 0.08) return false;
      if (this.state !== S.STEPBACK) this.task = this.state === S.FORAGE ? S.FORAGE : this.task;
      this.set(S.STEPBACK); this.goTo(this.x + this.r(-0.06, 0.06), Math.max(this.gy, this.y + up), e === E.WATER ? SCUTTLE : this.r(0.18, 0.26), false);
    } else if (st === S.THREAT) { this.set(S.THREAT); this.moving = false; this.nerve = Math.min(1, this.nerve + 0.1); }
    else if (st === S.TUMBLE) { this.scares++; this.nerve = Math.min(1, this.nerve + 0.4); this.cause = e; this.set(S.TUMBLE); this.moving = false; }
    return true;
  }

  // One frame. body: the crab's body as it is (x, y, h, push: how hard the water pushes, over its grip; dug).
  update(body) {
    const dt = this.dt;
    this.t += dt; this.since += dt; this.timer -= dt; this.x = body.x; this.y = body.y;
    this.nerve *= Math.exp(-dt / 45);                  // jumpy right after a scare, bold after a long calm
    const c = this.cmd, st = this.state, nerve = this.nerve;
    c.shuffle = -1; c.ball = 0; c.strike = c.miss = c.take = c.eaten = 0;
    // Hunger comes back slowly, at this meal's pace, wandering a little; feeding, it goes down with what it eats.
    this.hunger = clamp(this.hunger + dt * this.hRate * (0.75 + 0.5 * Math.sin(this.t * 0.013 + this.meal * 3)), 0, 1);
    this.full = this.hunger < 0.35 ? 1 : 0;
    this.clean = Math.min(1, this.clean + dt / 200 + (this.wet > 0.0008 && !this.wasWet ? 0.4 : 0)); this.wasWet = this.wet > 0.0008 ? 1 : 0;
    this.homeW = Math.min(1, this.homeW + dt / 160);

    // ── The senses → events (each with a short refractory time, so one cause sets off one reaction) ──
    const dug = st === S.DUGIN;
    if (!dug && (body.push > 2.5 || (body.push > 1.6 && nerve > 0.6))) this.event(E.WATER, true);
    else if (!dug && this.wet > 0.0012 && st !== S.FLEE && st !== S.TUMBLE) {
      if ((st !== S.STEPBACK || this.gy < this.y + 0.05) && this.t - this.refr[E.WATER] > 0.5) this.event(E.WATER, false);
    } else if (!dug && this.arrive < (this.pickOn ? 0.6 : 1.4) && this.t - this.refr[E.WAVE] > 1.5 && st !== S.FLEE && st !== S.STEPBACK && st !== S.TUMBLE) {
      // Felt later while it's busy picking (eyes and claws down), so then it's more often caught late.
      this.event(E.WAVE, this.arrive < (this.pickOn ? 0.55 : 0.35));
    }
    if (this.light > 0.9 && this.lightWas <= 0.9 && this.t - this.refr[E.FLASH] > 6 && this.rand() < 0.5) this.event(E.FLASH, false);   // a fresh flash, now and then
    this.drives(dt);
    // Noise: small startles at nothing, now and then a real scare (about once every minute or two, with the
    // pointer and the water included).
    if (TABLE[this.state][3] & 16 || this.state === S.REST) {
      if (this.next() < dt * (3 + 4 * nerve) / 60 * R31 && this.t - this.refr[E.ALARM] > 3) this.event(E.ALARM, false);
      else if (this.next() < dt * 0.8 / 60 * R31 && this.t - this.refr[E.SCARE] > 40 && this.t > 20) this.event(E.SCARE, true);
    }

    this.gestures();
    // ── State timers and what comes next ──
    this.step(body);
    this.plan(body);
    this.life();
  }

  // ── The drives (beach2s, the page's 4e): the pointer first ──
  drives(dt) {
    const cur = this.cur, on = cur.on && !this.away();
    const dx = cur.x - this.x, dy = cur.y - this.y, d = on ? hyp(dx, dy) : 9, sp = on ? hyp(cur.vx, cur.vy) : 0;
    const closing = on ? Math.max(0, -(dx * cur.vx + dy * cur.vy) / Math.max(d, 1e-3)) : 0;
    // Fear: the pointer moving near it, the more the faster it goes or the more it comes at it; less for a pointer it
    // knows, more when it is nervous. It jumps at once and falls back on its own, slower when nervous.
    this.motion = clamp((sp + closing) / 1.2, 0, 1);
    const threat = 1.5 * this.motion * Math.exp(-d / P_NEAR) * (1 - 0.6 * this.fam) * (0.8 + 0.5 * this.nerve);
    this.fear = threat > this.fear ? Math.min(1, threat) : this.fear * Math.exp(-dt / (1.5 + 4 * this.nerve));
    // A fright: fear rising past what it has already reacted to. A moment's reaction time, then a flinch, a hop back
    // or a run, by how high it got.
    this.felt = Math.min(this.felt, this.fear);
    if (this.react > 0) { this.peak = Math.max(this.peak, this.fear); if ((this.react -= dt) <= 0) this.fright(this.peak); }
    else if (this.fear > this.felt + FLINCH) { this.react = this.r(0.05, 0.12); this.peak = this.fear; }
    // Curiosity: the pointer gentle or still on the beach, within sight, the more the nearer. It wears off as it gets
    // used to it (bored, while it sits by it), and comes back after a while away from it.
    const gentle = on && cur.beach && d < P_SIGHT ? (1 - smooth(0.05, 0.4, sp)) * Math.exp(-d / 0.9) : 0, pull = gentle * (1 - this.bored);
    this.curious += (pull - this.curious) * (1 - Math.exp(-dt / (pull > this.curious ? 1.2 : 4)));
    this.bored = this.state === S.CURIOUS && !this.moving ? this.bored + dt / 150 * (1 - this.bored) : this.bored * Math.exp(-dt / 60);
    // Familiarity: grows while it is near the pointer and calm; shrinks with each fright (fright()); fades slowly.
    if (on && d < 0.6) this.fam += dt / 20 * (1 - this.fam) * (1 - d / 0.6) * Math.max(0, 1 - 5 * this.fear);
    else this.fam *= Math.exp(-dt / 600);
  }
  // A fright of size p (the fear it reached): it costs some trust and leaves it more nervous. Then, by size and by
  // what it is doing: a run (home if it's close, else away from the pointer; cut off from home, it stands up to it),
  // a hop back (the further the bigger), or a flinch. Dug in, it stays down.
  fright(p) {
    this.felt = p; this.refr[E.PTR] = this.t; this.cause = E.PTR;
    this.fam *= 1 - 0.6 * p; this.nerve = Math.min(1, this.nerve + 0.4 * p);
    const st = this.state, prio = TABLE[st][4], cur = this.cur, ax = this.x - cur.x, ay = this.y - cur.y, a = hyp(ax, ay) || 1;
    if (this.away()) return;
    if (this.dugIn()) { this.timer = Math.max(this.timer, this.r(2, 5) * (1 + p)); this.flickT[0] = this.flickT[1] = this.r(0.4, 0.9); return; }
    if (st === S.FORAGE) this.feedLeft = this.timer;
    if (p > RUN && prio < 4) {
      this.scares++;
      if (a < 0.3 && this.between(-ax, -ay)) { this.set(S.THREAT); this.moving = false; }
      else if (this.y > this.edge0 - 0.25 && ay > -0.05) { this.set(S.FLEE); this.goTo(this.hx + (this.x - this.hx) * 0.6, this.hy, this.top(), this.fps > 15); }
      else { const k = this.r(0.35, 0.5) / a; this.set(S.FLEE); this.goTo(this.x + ax * k, this.y + ay * k, this.top(), this.fps > 15); }
    } else if (p > HOP && prio <= 1) {
      this.startles++; this.task = st === S.FORAGE ? S.FORAGE : S.REST;
      const k = (0.06 + 0.6 * p) / a; this.set(S.STEPBACK); this.goTo(this.x + ax * k, this.y + ay * k, Math.min(this.top(), 0.2 + 0.7 * p), p > 0.4);
    } else if (prio < 1) { this.startles++; this.resume = st; this.resumeT = this.timer; this.set(S.STARTLE); }
  }

  // ── The gestures (beach2q) ──
  hungry() { return !this.full; }
  // The nearest flea it could spot (on the sand or in the air, within sight), or -1; its distance in this.near0.
  spot() {
    const P = this.prey; let k = -1, best = SIGHT;
    for (let j = 0; j < 3; j++) {
      const o = j * PREY; if (P[o + 2] !== 1 && P[o + 2] !== 2) continue;
      const d = hyp(P[o] - this.x, P[o + 1] - this.y); if (d < best) { best = d; k = j; }
    }
    this.near0 = best; return k;
  }
  // A flea dropped close by (the host, as it lands): a flinch first.
  landed(x, y) { if (hyp(x - this.x, y - this.y) < 0.22 && this.t - this.refr[E.LAND] > 2) this.event(E.LAND, false); }
  // What it notices this frame: a flea (hungry: it hunts; full: it watches), else the pointer, if it is curious enough.
  gestures() {
    const st = this.state;
    const free = st === S.REST || st === S.FORAGE || st === S.WANDER || st === S.GROOM || st === S.CURIOUS
      || (st === S.DUGIN && this.why === DUG_SIT) || st === S.AWAY || st === S.HOME;
    if (!free) return;
    const k = this.prey[2] || this.prey[PREY + 2] || this.prey[2 * PREY + 2] ? this.spot() : -1;
    if (k >= 0 && st !== S.AWAY && (this.t > this.ignoreT || this.near0 < 0.15)) {
      const o = k * PREY, fresh = this.prey[o + 3] < 0.6;      // it moved just now: it catches the eye
      if ((fresh || this.near0 < 0.35) && this.rand() < (fresh ? 0.08 : 0.03) * (this.hungry() ? 1.5 : 1)) {
        if (this.hungry()) return this.hunt(k);
        if (st !== S.WATCH && st !== S.DUGIN) { this.tgt = k; this.set(S.WATCH); this.moving = false; this.ignoreT = this.t + 12; return; }
      }
    }
    // Curious enough: over to the pointer (dug in, it heaves out first, once its fear has gone). It stays by it while
    // its curiosity holds (step()); where it stops is plan()'s.
    if (st === S.CURIOUS || st === S.AWAY || this.curious < 0.3) return;
    if (st === S.DUGIN) { if (this.fear < 0.05) this.heaveOut(); return; }
    if (st === S.FORAGE) this.feedLeft = this.timer;
    this.set(S.CURIOUS); this.dash = 0; this.halt = this.r(0.3, 0.8); this.moving = false;
  }
  hunt(k) {
    if (this.state === S.DUGIN) this.heave = 0.4;
    if (this.state === S.FORAGE) this.feedLeft = this.timer;
    this.tgt = k; this.set(S.STALK); this.dash = 0; this.halt = this.r(0.35, 0.7); this.moving = true;   // turns to it first
  }
  // Is the pointer between it and home (and close to the line home)?
  between(dx, dy) {
    const hx = this.hx - this.x, hy = this.hy - this.y, L = hyp(hx, hy);
    if (L < 0.2) return false;
    const t = (dx * hx + dy * hy) / (L * L), off = Math.abs(dx * hy - dy * hx) / L;
    return t > 0.05 && t < 0.9 && off < 0.12;
  }

  step(body) {
    const dt = this.dt;
    const st = this.state, done = this.timer <= 0;
    const arrived = !this.moving || hyp(this.gx - this.x, this.gy - this.y) < 0.02;
    switch (st) {
      case S.REST:
        if (done) { if (this.task === S.FORAGE && !this.full) this.backToFeed(); else this.choose(); }
        break;
      case S.FORAGE:
        if (this.food >= this.meal) { this.fed(); break; }
        if (done) { this.task = -1; this.choose(); break; }   // a poor patch: it gives up for now
        // Down behind a draining wave, after the water's edge; a new patch of sand now and then.
        if (this.edge > 0 && this.edge < this.y - 0.14 && this.arrive > 5 && this.next() < dt * 0.8 * R31) this.patch(this.edge + this.r(0.06, 0.12));
        else if (arrived && this.next() < dt * 0.26 * R31) this.patch(Math.min(this.y + this.r(-0.08, 0.06), this.reach + 0.05));   // every 4 s or so
        break;
      case S.HOME:
        if (arrived) { this.set(S.AWAY); this.homeW = 0; }
        break;
      case S.AWAY:                                         // back up onto the strip
        if (done) { this.cause = -1; this.set(S.WANDER); this.task = S.REST; this.goTo(this.hx + this.r(-0.5, 0.5), this.stripY(), this.r(WALK[0], WALK[1]), false); }
        break;
      case S.STARTLE:
        if (done) this.carryOn();
        break;
      case S.FREEZE:
        if (!done) break;
        if (this.after === AFTER_HIDE) this.hide();
        else if (this.after === AFTER_UPHILL) { this.set(S.FLEE); this.goTo(this.x + this.r(-0.1, 0.1), Math.min(this.y + this.r(0.3, 0.45), this.stripY()), this.top(), this.fps > 15); }
        else this.carryOn();
        this.after = AFTER_RESUME;
        break;
      case S.STEPBACK:
        if (arrived) {
          if (this.arrive < 0.8 || this.wet > 0.0008) this.goTo(this.x, this.y + 0.15, this.spd, false);   // still coming: further
          else { this.reachUp(); if (this.task === S.FORAGE && !this.full) this.backToFeed(); else if (this.task === S.REST) this.set(S.REST, this.r(1, 3)); else this.choose(); }
        }
        break;
      case S.FLEE:
        if (arrived) {
          if (!this.onScreen()) { this.set(S.AWAY, this.r(4, 12) * (1 + this.nerve)); this.homeW = 0; }
          else if (this.cause !== E.WAVE && this.cause !== E.WATER && this.nerve > 0.75) this.digIn(DUG_HIDE);   // scared: it digs in
          else if (this.task === S.FORAGE && !this.full && this.nerve < 0.6) this.set(S.REST, this.r(0.8, 2));   // a wave: a moment, then back down
          else this.set(S.REST, this.r(1, 2));
        }
        break;
      case S.DUGIN:
        // Braced: up again once the water has gone and the sand has drained a moment; otherwise when its time is up.
        if (this.why === DUG_BRACE) { this.dryT = this.wet > 0.0006 ? 0 : this.dryT + dt; if (this.dryT > 0.6 && this.since > 1.5) this.heaveOut(); }
        else if (done) this.heaveOut();
        break;
      case S.THREAT:
        if (done) {                                            // back off sideways, away from the pointer
          const cur = this.cur, ax = this.x - cur.x, ay = this.y - cur.y, a = hyp(ax, ay) || 1;
          this.set(S.STEPBACK); this.goTo(this.x + ax / a * 0.16, this.y + ay / a * 0.16, 0.2, false);
        }
        break;
      case S.TUMBLE:
        if (done) { this.set(S.FLEE); this.goTo(this.x + this.r(-0.15, 0.15), this.stripY(), this.top(), this.fps > 15); }
        break;
      case S.WANDER:
        if (arrived) { if (this.task === S.REST) this.set(S.REST); else this.choose(); }
        break;
      case S.GROOM:
        if (done) { this.clean = 0; this.choose(); }
        break;
      case S.STALK: {                                     // after it, stop-start, until close enough to pounce
        const o = this.tgt * PREY, kind = this.prey[o + 2];
        if (done || kind === 0 || kind === 4) { this.giveUp(); break; }
        if (kind === 3) break;                            // in the water: it waits, watching
        const d = hyp(this.prey[o] - this.x, this.prey[o + 1] - this.y);
        if (d < GAIT[6] + 0.03 && kind === 1 && this.since > 0.5) {
          this.set(S.POUNCE); this.sure = this.rand() < 0.82 - 0.5 * Math.min(1, this.prey[o + 4]) ? 1 : 0;
          this.cmd.strike = this.tgt + 1;
          this.goTo(this.prey[o] - (this.prey[o] - this.x) / d * 0.07, this.prey[o + 1] - (this.prey[o + 1] - this.y) / d * 0.07, this.top(), true);
        }
        break;
      }
      case S.POUNCE: {
        const o = this.tgt * PREY;
        if (!this.sure && this.since >= 0.08 && this.since < 0.08 + dt) this.cmd.miss = this.tgt + 1;   // it sees it coming: off
        if (done || (arrived && this.since > 0.12)) {
          if (this.sure && this.prey[o + 2] === 1) { this.cmd.take = this.tgt + 1; this.set(S.EAT); this.moving = false; }
          else if (this.rand() < 0.6 * this.hunger + 0.15) { this.set(S.STALK, this.r(4, 9)); this.dash = 0; this.halt = this.r(0.3, 0.6); }   // after it again
          else this.giveUp();
        }
        break;
      }
      case S.EAT:
        if (done) {
          this.cmd.eaten = this.tgt + 1; this.tgt = -1; this.food += this.r(0.32, 0.45);
          if (this.food >= this.meal) this.fed();
          else if (this.task === S.FORAGE) this.backToFeed();
          else this.set(S.REST, this.r(1, 3));
        }
        break;
      case S.WATCH: {
        const kind = this.prey[this.tgt * PREY + 2];
        if (kind === 0 || kind === 4) { this.tgt = -1; this.choose(); }
        else if (done) { if (kind !== 3 && this.rand() < 0.25) this.hunt(this.tgt); else { this.tgt = -1; this.choose(); } }   // only sometimes after it
        break;
      }
      case S.CURIOUS:                                     // until its curiosity runs out (bored, or the pointer gone)
        if (this.curious < 0.12) this.choose();
        break;
    }
  }
  giveUp() { this.tgt = -1; this.ignoreT = this.t + this.r(8, 15); if (this.task === S.FORAGE && !this.full) this.backToFeed(); else this.set(S.REST, this.r(1, 3)); }
  carryOn() {                                        // back to what it was doing, with the time it had left
    const r = this.resume; this.set(r, r === S.REST || r === S.FORAGE || r === S.GROOM || r === S.DUGIN ? Math.max(0.5, this.resumeT) : undefined);
    if (r === S.FORAGE || r === S.HOME || r === S.STEPBACK || r === S.WANDER) this.moving = true;
  }
  // A scare: home if the bottom edge is close, else it digs in where it is.
  hide() {
    if (this.y > this.edge0 - 0.25) { this.set(S.FLEE); this.goTo(this.hx + (this.x - this.hx) * 0.6, this.hy, this.top(), this.fps > 15); }
    else this.digIn(DUG_HIDE);
  }
  digIn(why) {
    this.why = why; this.set(S.DUGIN); this.moving = false; this.dryT = 0;
    if (why === DUG_HIDE) this.timer = this.r(3, 8) * (1 + 0.6 * this.nerve);
    if (why === DUG_BRACE) { this.braces++; this.timer = 30; }
  }
  heaveOut() {
    const why = this.why; this.heave = 0.4;
    if (why === DUG_BRACE && !this.full) { this.set(S.FORAGE, this.r(8, 20)); this.patch(this.y + this.r(-0.04, 0.04)); }   // straight back to it
    else if (why === DUG_HIDE && this.nerve > 0.5) { this.set(S.STEPBACK); this.goTo(this.x + this.r(-0.15, 0.15), Math.min(this.y + 0.2, this.stripY()), 0.24, false); }
    else this.choose();
  }
  // A good feed: full. Hunger will come back over one to three minutes this time, never the same.
  fed() {
    this.meals++; this.hunger = 0; this.food = 0; this.hRate = 1 / this.r(55, 170); this.meal = this.r(0.8, 1.3);
    this.clean = Math.min(1, this.clean + 0.35); this.task = -1;
    this.set(S.WANDER); this.task = S.REST; this.goTo(this.x + this.r(-0.25, 0.25), this.stripY(), this.r(0.14, 0.22), false);
  }
  // What next: by what it wants (by chance, weighted), never the same twice running. Full, it chills: hangs out,
  // grooms, sits dug in, and never feeds; hungry, it feeds. Hanging out is on the strip (it walks up there first).
  choose() {
    const w = this.want, h = this.hunger, full = this.full;
    w[WANT.FORAGE] = full || this.nerve > 0.6 ? 0 : 2.4 * smooth(0.4, 0.9, h);
    w[WANT.REST] = 0.9 + (full ? 0.9 : 0);
    w[WANT.WANDER] = 0.3;
    w[WANT.GROOM] = 0.15 + this.clean;
    w[WANT.SIT] = full ? 0.5 : 0.05;
    w[WANT.HOME] = this.onScreen() ? 0.15 * this.homeW + (full ? 0.1 : 0) : 0;
    let sum = 0;
    for (let k = 0; k < NW; k++) { if (k === this.last) w[k] *= 0.15; sum += w[k]; }
    let pick = this.rand() * sum, k = 0; this.task = -1;
    for (; k < NW - 1; k++) { pick -= w[k]; if (pick < 0) break; }
    this.last = k;
    const onStrip = this.y > this.reach + 0.12;
    if (k === WANT.FORAGE) { this.task = S.FORAGE; this.set(S.FORAGE); this.food = 0; this.patch(this.reach - this.r(0.05, 0.25), this.x + this.r(-0.3, 0.3)); }
    else if (k === WANT.WANDER) { this.task = -1; this.set(S.WANDER); this.goTo(this.x + (this.rand() < 0.5 ? -1 : 1) * this.r(0.2, 0.55), onStrip ? this.y + this.r(-0.05, 0.05) : this.stripY(), this.r(WALK[0], WALK[1]), false); }
    else if (k === WANT.GROOM) this.set(S.GROOM);
    else if (k === WANT.SIT && onStrip) this.digIn(DUG_SIT);
    else if (k === WANT.HOME) { this.task = -1; this.set(S.HOME); this.goTo(this.hx + this.r(-0.4, 0.4), this.hy, this.r(0.16, 0.24), false); }
    else if (onStrip) this.set(S.REST);
    else { this.set(S.WANDER); this.task = S.REST; this.goTo(this.x + this.r(-0.15, 0.15), this.stripY(), this.r(WALK[0], WALK[1]), false); }
  }
  // Back down to the feed it was at, behind the water's edge, with the time it had left.
  backToFeed() { this.set(S.FORAGE, Math.max(6, this.feedLeft)); this.patch(Math.min(this.y - this.r(0.05, 0.15), this.reach)); }
  patch(y, x) { this.goTo(x !== undefined ? x : this.x + this.r(-0.12, 0.12), y, this.r(WALK[0], WALK[1]), false); }
  // Learn how far up the water comes: below it the sand is wet, where the food is.
  reachUp() { if (this.edge > 0) this.reach = clamp(0.7 * this.reach + 0.3 * (this.edge + 0.15), this.edge0 - 0.75, this.edge0 - 0.25); }

  // Where it goes and how: sideways, in bouts of a few steps each its own speed, with pauses; facing what it
  // watches (the sea, or the pointer), or turned to the side it runs to.
  plan(body) {
    const dt = this.dt;
    const c = this.cmd, st = this.state, T = TABLE[st], cur = this.cur;
    c.stand = st === S.REST ? T[5] - 0.08 * smooth(0.5, 5, this.since) : T[5];   // hanging out, it settles lower
    c.freeze = st === S.FREEZE || st === S.STARTLE ? 1 : 0; c.threat = st === S.THREAT ? 1 : 0;
    c.tumble = st === S.TUMBLE ? 1 : 0; c.skid = 0; c.acc = 1.2; c.turnK = 55;
    c.dug = st === S.DUGIN ? 1 : 0; c.dugFast = st === S.DUGIN && this.why === DUG_BRACE ? 1 : 0;
    c.carry = st === S.THREAT || st === S.POUNCE ? 1 : 0.06;
    // What it watches: a flea it is after or watching; the pointer while it is curious about it or wary of it; else
    // the sea.
    let attn = UP;
    if (cur.on && (this.fear > 0.03 || this.curious > 0.15 || st === S.THREAT)) attn = Math.atan2(cur.y - this.y, cur.x - this.x);
    const g = st >= S.STALK, tx = !g ? 0 : st === S.CURIOUS ? cur.x : this.prey[this.tgt * PREY], ty = !g ? 0 : st === S.CURIOUS ? cur.y : this.prey[this.tgt * PREY + 1];
    if (g) { attn = Math.atan2(ty - this.y, tx - this.x); this.lookA = attn; }
    this.attn = attn;
    // After a flea: stop-start, a dash, then a freeze (only the eyes move), each its own length.
    if (st === S.STALK) {
      const G = GAIT, d = hyp(tx - this.x, ty - this.y), stop = G[6];
      if (this.dash > 0) { this.dash -= dt; if (this.dash <= 0) this.halt = this.r(G[2], G[3]); }
      else if (this.halt > 0) this.halt -= dt;
      else if (d > stop + 0.02 && this.prey[this.tgt * PREY + 2] !== 3) { this.dash = this.r(G[0], G[1]); this.dashV = this.r(G[4], G[5]); }
      const k = Math.max(0, d - stop) / Math.max(d, 1e-3);
      this.goTo(this.x + (tx - this.x) * k, this.y + (ty - this.y) * k, this.dash > 0 ? this.dashV : 0, false);
      if (this.dash <= 0) { this.moving = false; c.freeze = this.since > 0.5 ? 1 : 0; }   // (it turns to it first)
      else c.acc = 5;                                    // a dash: quick off the mark
    }
    // By the pointer: it stops where curiosity and wariness balance. Wariness is less the better it knows the pointer,
    // more while it is afraid or the pointer moves. From further off it comes in stop-start (the freezes longer the
    // warier and the less curious); too close, it sidesteps back; there, its small life.
    if (st === S.CURIOUS) {
      const ax = this.x - cur.x, ay = this.y - cur.y, d = hyp(ax, ay) || 1e-3;
      const wary = 0.004 + 0.03 * (1 - this.fam) + 0.2 * this.fear + 0.03 * this.motion;
      const gap = this.gap = clamp(Math.sqrt(wary / Math.max(this.curious, 0.05)), 0.13, 1.2), k = gap / d;
      if (d > gap + 0.015) {
        if (this.dash > 0) { this.dash -= dt; if (this.dash <= 0) this.halt = this.r(0.35, 1) * (1 + this.nerve + 3 * this.fear) * (1.4 - this.curious); }
        else if (this.halt > 0) this.halt -= dt;
        else { this.dash = this.r(0.25, 0.5); this.dashV = 0.14 + 0.24 * this.curious; }
        this.goTo(cur.x + ax * k, cur.y + ay * k, this.dash > 0 ? this.dashV : 0, false);
        if (this.dash <= 0) { this.moving = false; c.freeze = 1; } else c.acc = 3;
      } else if (d < gap - 0.04) { this.dash = 0; this.goTo(cur.x + ax * k, cur.y + ay * k, 0.08 + 0.5 * this.fear, false); }
      else { this.dash = 0; this.moving = false; }
    }
    let vx = 0, vy = 0;
    if (this.moving && !c.freeze && st !== S.TUMBLE && st !== S.THREAT && st !== S.DUGIN && st !== S.AWAY) {
      const dx = this.gx - this.x, dy = this.gy - this.y, d = hyp(dx, dy);
      let v = this.spd;
      if (T[3] & 16) {                                   // bouts of a few steps, then a pause
        if (this.bout <= 0) {
          if (this.pausing > 0) this.pausing -= dt;
          else { this.bout = this.r(0.3, 1.1); this.boutV = clamp(this.spd * this.r(0.6, 1.3), WALK[0], WALK[1] + 0.04); }
        } else { this.bout -= dt; if (this.bout <= 0) this.pausing = this.r(0.15, 1.0) * (1 - 0.6 * this.nerve); }
        v = this.bout > 0 ? this.boutV : 0;
      }
      v = Math.min(v, this.top()) * smooth(0, st >= S.STALK ? 0.03 : 0.03 + 0.3 * v, d);     // eased into the goal (a dash, a pounce: hardly)
      if (d < 0.02) this.moving = false; else { vx = dx / d * v; vy = dy / d * v; }
      if (this.run && v > 0.4) { c.acc = 6.5; c.stand = 0.62; }
      else if (v > 0.3) c.acc = Math.max(c.acc, 3);
    }
    if (st === S.FLEE && this.fps > 15 && hyp(this.gx - this.x, this.gy - this.y) < 0.06) { c.skid = 1; c.acc = 5.5; }
    if (this.heave > 0) { this.heave -= dt; c.stand = Math.max(c.stand, 0.55); }   // just heaved out: up high a moment
    c.vx = vx; c.vy = vy;
    // Heading: sideways to where it goes, turned toward what it watches (up to 40°); at rest, small turns.
    const sp = hyp(vx, vy);
    if (sp > 0.05) {
      const m = Math.atan2(vy, vx), a = m + Math.PI / 2, b = m - Math.PI / 2;
      const side = Math.abs(angleDiff(a, attn)) < Math.abs(angleDiff(b, attn)) ? a : b;
      const turn = st === S.POUNCE ? 3 : g ? 1.25 : 0.7;      // after a flea or the pointer: turned to it, more
      c.heading = side + clamp(angleDiff(side, attn), -turn, turn) * (this.run && !g ? 0.3 : 1);
    } else if (st !== S.DUGIN) c.heading = attn + ((T[3] & 8) ? this.jit : 0);
    if (st === S.THREAT || st === S.FREEZE) c.turnK = 80;
  }

  // Critter life: eye stalks swivel each on its own and flick down, claws pick and wipe, legs shift their weight,
  // small turns. Freeze stops all of it but the eyes. Feeding: each pick on fresh wet sand is food, and every few
  // picks it leaves a sand ball.
  life() {
    const dt = this.dt;
    const c = this.cmd, L = TABLE[this.state][3], cur = this.cur, still = hyp(c.vx, c.vy) < 0.02;
    for (let s = 0; s < 2; s++) {
      this.eyeT[s] -= dt; this.flickT[s] -= dt;
      if (this.eyeT[s] <= 0) { this.eyeL[s] = this.r(-0.7, 0.7); this.eyeT[s] = this.r(0.4, 2.4) * (1 - 0.5 * this.nerve) * (this.state === S.REST ? 1.5 : 1); }
      let look = (L & 1) ? this.eyeL[s] : 0;
      if (cur.on && hyp(cur.x - this.x, cur.y - this.y) < 0.8 && hyp(cur.vx, cur.vy) > 0.03) {
        const a = angleDiff(this.attnH || UP, Math.atan2(cur.y - this.y, cur.x - this.x));   // the eyes follow it
        look = clamp(Math.sin(a) * 0.9, -0.8, 0.8);
      }
      if (this.state >= S.STALK && this.state !== S.EAT && (this.state !== S.CURIOUS || this.moving || this.fear > 0.05)) look = clamp(Math.sin(angleDiff(this.attnH, this.lookA)) * 0.9, -0.8, 0.8);   // on the flea, the pointer
      c.look[s] = this.state === S.DUGIN ? 0.35 * look : look;   // dug in only the eyes show: they keep level
      if ((L & 1) && this.flickT[s] < -this.r(2, 7)) this.flickT[s] = this.r(0.12, 0.25);           // a flick down
      c.eyes[s] = this.flickT[s] > 0 ? 0.15 : 1;
    }
    if (this.state === S.STARTLE && this.since < 0.2) { c.look[0] = c.look[1] = this.since < 0.1 ? 0.7 : -0.7; }   // the eyes flick
    // Claws: pick at the sand when stopped while foraging; wipe the mouth now and then at rest.
    this.pickT -= dt; c.pick[0] = c.pick[1] = 0;
    this.pickOn = (L & 2) && still && this.state === S.FORAGE ? 1 : 0;
    if ((L & 2) && still) {
      if (this.pickT <= 0) {
        if (this.pickOn) {
          this.pickS = 1 - this.pickS; this.pickT = this.r(0.3, 0.8); this.wipe = 0.3;
          // Food: fresh wet sand (just drained) is the richest; sand that has dried has little.
          this.food += this.r(0.05, 0.12) * (1 - smooth(10, 70, this.wetAge));
          if (++this.picks % (3 + (this.rand() * 3 | 0)) === 0 && this.wetAge < 90) c.ball = 1;
        }
        else if (this.rand() < 0.35) { this.wipe = this.r(0.6, 1.0); this.pickT = this.r(3, 8); }
        else this.pickT = this.r(1.5, 5);
      }
      if (this.wipe > 0) {
        this.wipe -= dt;
        if (this.pickOn) c.pick[this.pickS] = 1;
        else { const w = Math.sin(this.wipe * 18); c.pick[0] = 0.3 * Math.max(0, w); c.pick[1] = 0.3 * Math.max(0, -w); }
      }
    }
    if (this.state === S.EAT) { const w = Math.sin(this.since * TAU * 1.7); c.pick[0] = 0.55 * Math.max(0, w); c.pick[1] = 0.55 * Math.max(0, -w); }   // claws to the mouth in turn
    // Legs shift their weight, and small turns, at rest.
    this.lifeT -= dt; this.turnT -= dt;
    if ((L & 4) && still && this.lifeT <= 0) { c.shuffle = Math.floor(this.rand() * 8); this.lifeT = this.r(1.2, 4.5); }
    if ((L & 8) && this.turnT <= 0) { this.jit = this.r(-0.4, 0.4); this.turnT = this.r(2, 6); }
    // Grooming: each eye wiped in turn (it folds down under the claw), then the mouth, the claws in turn. Hanging
    // out, now and then one eye gets a wipe.
    c.groom[0] = c.groom[1] = 0; this.gt += this.dt;
    if (this.state === S.REST && this.since > 1.5 && this.gt > 3 && this.rand() < this.dt / 7) this.gt = this.rand() < 0.5 ? 0 : 0.55;
    const g = this.state === S.GROOM ? this.since : this.state === S.REST && this.gt < 1.1 ? this.gt : -1;
    if (g >= 0) {
      const k = Math.floor(g / 0.55), stroke = Math.max(0, Math.sin(g * TAU * 2.2));
      if (k < 2) { c.groom[k] = stroke; if (stroke > 0.3) c.eyes[k] = 0.15; } else c.pick[k & 1] = 0.35 * stroke;
    }
    this.attnH = c.heading;
  }

  // The still frame (settle()): a resting pose where it is. Dug in it stays dug in; at home it stays home.
  // Returns 'away', 'dug' or 'crouch'.
  settle() {
    const st = this.state, was = this.away() ? 'away' : st === S.DUGIN ? 'dug' : 'crouch';
    if (was === 'crouch') this.set(S.REST);
    this.moving = false;
    const c = this.cmd; c.vx = c.vy = 0; c.freeze = 0; c.threat = 0; c.carry = 0.06; c.tumble = 0; c.dug = was === 'dug' ? 1 : 0;
    c.groom[0] = c.groom[1] = 0;
    c.stand = 0.38; c.heading = UP; c.eyes[0] = c.eyes[1] = 1; c.look[0] = c.look[1] = 0; c.pick[0] = c.pick[1] = 0;
    return was;
  }
}
// What the logs count: hanging out (rest while not full), chill (rest, groom or a stroll while full), feed (feeding and
// its steps back), dug in (sitting, hiding or braced), home (going or away), busy (a stroll or groom while hungry),
// reaction (the rest).
CrabMind.category = function (m) {
  const st = m.state;
  if (st === S.HOME || st === S.AWAY) return 'home';
  if (st === S.DUGIN) return 'dug in';
  if (st === S.FORAGE || (st === S.STEPBACK && m.task === S.FORAGE)) return 'feed';
  if (st === S.STALK || st === S.POUNCE || st === S.EAT) return 'hunt';
  if (st === S.CURIOUS) return 'curious';
  if (st === S.WATCH) return 'watch';
  if (st === S.REST || st === S.GROOM || st === S.WANDER) return m.full ? 'chill' : st === S.REST ? 'hang out' : 'busy';
  return 'reaction';
};
CrabMind.S = S; CrabMind.NAMES = NAMES; CrabMind.TABLE = TABLE; CrabMind.E = E; CrabMind.TOP = TOP; CrabMind.TOP15 = TOP15; CrabMind.DUG = { SIT: DUG_SIT, HIDE: DUG_HIDE, BRACE: DUG_BRACE };
window.CrabMind = CrabMind;
})();
