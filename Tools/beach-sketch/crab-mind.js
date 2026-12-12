'use strict';
/* ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════
   The crab's mind (beach2f, step 1 of docs/plans/2026-12-12-crab-life.md): what it senses, how nervous it is, what
   it does about it. Named states with timers in the family's pattern (Weaver.swift, Jumper.swift), the page's
   "What sets off what" as one table, and small critter life in every state but freeze.

   Portable: plain numbers and fixed arrays, no allocation once made, nothing only a browser can do. One seeded
   stream drives every choice, so a seed repeats a run. The body (crab-body.html) reads `cmd` every frame; the host
   fills `cur` (the pointer) and hands over the water window it read back (see sense()).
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
const S = { REST: 0, FORAGE: 1, HOME: 2, STARTLE: 3, FREEZE: 4, STEPBACK: 5, FLEE: 6, WATCH: 7, HIDE: 8, PEEK: 9, THREAT: 10, TUMBLE: 11 };
const NAMES = ['rest', 'forage', 'home', 'startle', 'freeze', 'step back', 'flee', 'watch', 'hide', 'peek', 'threat', 'tumble'];
const TABLE = [
  //  dur lo, hi   nd    life  prio stand
  [   3,    9,  -0.6,  31,   0,  0.42],   // rest: at the mouth or where it stopped, eyes turning
  [  10,   24,  -0.5,  27,   0,  0.45],   // forage: down to the wet band, picking, edging after the drain
  [   0,    0,   0,    25,   0,  0.45],   // home: back to the mouth in bouts
  [0.25,  0.6,  0.5,    1,   1,  0.45],   // startle: a short freeze, the eyes flick, then carry on
  [ 0.5,  1.3,  0.6,    0,   3,  0.40],   // freeze: only the eyes move
  [   0,    0,   0,     9,   1,  0.48],   // step back: uphill of the water (or away from the pointer)
  [   0,    0,   0,     0,   4,  0.62],   // flee: run, home or uphill
  [ 1.5,    4,  0.8,    5,   2,  0.36],   // watch from the mouth
  [   3,   10,  1.2,    0,   2,  0.30],   // hide: in the burrow
  [ 1.5,    4,  0.5,    1,   2,  0.30],   // peek: the eyes come up out of the hole
  [ 1.2,  2.4,   0,     1,   3,  0.50],   // threat: up on the back legs, claws raised, facing it
  [ 0.8,  1.3,   0,     0,   5,  0.30],   // tumble: spun round and slid down the slope, legs splayed
];
// What sets off what (the page's table): the usual response, and when nervous or caught late.
const E = { WAVE: 0, WATER: 1, FLASH: 2, FAR: 3, NEAR: 4, BETWEEN: 5, ALARM: 6, SCARE: 7 };
const REACT = [
  [S.STEPBACK, S.FREEZE],   // a run-up coming: step back uphill | freeze, then dash uphill
  [S.STEPBACK, S.TUMBLE],   // water reaches it: scuttle up out of it | pushed or tumbled, then right itself and run
  [S.STARTLE,  S.FREEZE],   // a sparkle or glow flash close by: small startle | freeze
  [-1,         S.STARTLE],  // the pointer far or slow: the eyes follow it | small startle
  [S.FREEZE,   S.FREEZE],   // the pointer near and fast: freeze | freeze, then run home (the burrow cycle)
  [S.THREAT,   S.THREAT],   // the pointer between it and its burrow, close: threat stance, then back off sideways
  [S.STARTLE,  S.STARTLE],  // nothing it can name (noise): a small startle
  [S.FREEZE,   S.FREEZE],   // now and then something scares it home: freeze, then the burrow cycle
];
// After a freeze: 0 carry on, 1 run home (the burrow cycle), 2 dash uphill.
const AFTER_RESUME = 0, AFTER_HOME = 1, AFTER_UPHILL = 2;

function rng(seed) { let a = seed >>> 0; return () => { a = (a + 0x6D2B79F5) >>> 0; let t = a; t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return (t ^ (t >>> 14)) >>> 1; }; }   // 31 bits: a small integer, never boxed
const R31 = 2147483648;

class CrabMind {
  // burrow: the hole (m); bounds: where it may go [x0, x1, y0, y1]; fps: the app's drawn rate (60, 30, 15);
  // dt: the fixed step it is updated at (s).
  constructor(seed, bx, by, bounds, fps, dt) {
    this.next = rng(seed * 7919 + 17);
    this.bx = bx; this.by = by; this.my = by - 0.045; this.bounds = bounds; this.fps = fps; this.dt = dt;   // the hole, and the mouth in front of it
    this.state = S.REST; this.timer = 2; this.t = 0; this.since = 0;
    this.nerve = 0.2; this.habit = 0; this.after = AFTER_RESUME; this.resume = S.REST; this.resumeT = 2; this.out = false;
    this.gx = bx; this.gy = by; this.spd = 0; this.moving = false; this.run = false; this.attn = UP;
    this.bout = 0; this.boutV = 0.18; this.pausing = 0;
    this.reach = 2.3;                                  // how far up the last run-ups came (m), for the food band
    this.refr = new Float64Array(8).fill(-99);         // when each event last set something off
    this.eyeT = new Float64Array(2); this.eyeL = new Float64Array(2); this.flickT = new Float64Array(2);
    this.pickT = 0; this.pickS = 0; this.pickOn = 0; this.wipe = 0; this.lifeT = 2; this.jit = 0; this.turnT = 3;
    this.startles = 0; this.scares = 0; this.onState = null; this.attnH = UP; this.x = bx; this.y = by;
    // The senses, reduced from the water window each frame (sense()), and the pointer (filled by the host).
    this.wet = 0; this.fx = 0; this.fy = 0; this.arrive = 99; this.edge = -1; this.light = 0; this.lightWas = 0;
    this.cur = { on: false, x: 0, y: 0, vx: 0, vy: 0 };
    // What the body reads every frame.
    this.cmd = { vx: 0, vy: 0, acc: 1.2, heading: UP, turnK: 55, stand: 0.42, threat: 0, carry: 0.06, freeze: 0, skid: 0,
      eyes: new Float64Array([1, 1]), look: new Float64Array(2), pick: new Float64Array(2), sink: 0, peek: 0, shuffle: -1, tumble: 0 };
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
    this.gx = clamp(x, b[0], b[1]); this.gy = clamp(y, b[2], b[3]); this.spd = spd; this.run = run; this.moving = true; this.bout = 0;
  }
  top() { return this.fps <= 15 ? TOP15 : TOP; }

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
        if (d2 < 0.032 && win[o + 3] > light) light = win[o + 3];                                    // within 18 cm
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
    this.arrive = this.wet > 0.0008 ? 0 : arrive; this.edge = edge > -1 ? cy + edge : -1;
    this.lightWas = this.light; this.light = light;
  }

  // An event from the table: what it does now depends on how nervous it is, and whether it was caught late.
  event(e, late) {
    const T = TABLE[this.state], nerv = late || this.rand() < 0.7 * smooth(0.5, 1, this.nerve);
    const st = REACT[e][nerv ? 1 : 0];
    if (st < 0 || TABLE[st][4] < T[4] || (st === this.state && st !== S.STEPBACK)) return false;
    if ((e === E.NEAR || e === E.SCARE) && !this.hidden() && hyp(this.x - this.bx, this.y - this.my) < 0.1) {
      this.refr[e] = this.t; this.scares++; this.nerve = Math.min(1, this.nerve + 0.35); this.set(S.HIDE); return true;   // at the mouth: straight in
    }
    if (this.state === S.HIDE || this.state === S.PEEK) {     // in the burrow: a scare sends the eyes back down
      if (e === E.NEAR || e === E.SCARE || e === E.FLASH) {
        this.refr[e] = this.t;
        if (this.state === S.PEEK) this.set(S.HIDE); else this.timer = Math.max(this.timer, this.r(2, 4));
        return true;
      }
      return false;
    }
    this.refr[e] = this.t;
    if (st === S.STARTLE) { this.startles++; this.nerve = Math.min(1, this.nerve + 0.06); if (this.state !== S.STARTLE && this.state !== S.FREEZE) { this.resume = this.state; this.resumeT = this.timer; } this.set(S.STARTLE); }
    else if (st === S.FREEZE) {
      if (this.state !== S.FREEZE && this.state !== S.STARTLE) { this.resume = this.state; this.resumeT = this.timer; }
      this.after = e === E.WAVE ? AFTER_UPHILL : e === E.NEAR || e === E.SCARE ? (nerv || this.near(0.16) ? AFTER_HOME : AFTER_RESUME) : AFTER_RESUME;
      if (this.after === AFTER_HOME) { this.scares++; this.nerve = Math.min(1, this.nerve + 0.35); }
      else this.nerve = Math.min(1, this.nerve + (e === E.WAVE ? 0.06 : 0.15));
      this.set(S.FREEZE, e === E.WAVE ? this.r(0.15, 0.35) : undefined);
    } else if (st === S.STEPBACK) {
      const up = e === E.WATER ? 0.3 : this.r(0.16, 0.3);
      if (this.state === S.STEPBACK && this.gy > this.y + 0.08) return false;
      this.set(S.STEPBACK); this.goTo(this.x + this.r(-0.06, 0.06), Math.max(this.gy, this.y + up), e === E.WATER ? SCUTTLE : this.r(0.18, 0.26), false);
    } else if (st === S.THREAT) { this.set(S.THREAT); this.moving = false; this.nerve = Math.min(1, this.nerve + 0.1); }
    else if (st === S.TUMBLE) { this.scares++; this.nerve = Math.min(1, this.nerve + 0.4); this.set(S.TUMBLE); this.moving = false; }
    return true;
  }
  near(d) { const c = this.cur; return c.on && hyp(c.x - this.x, c.y - this.y) < d; }
  hidden() { return this.state === S.HIDE || this.state === S.PEEK; }

  // One frame. body: the crab's body as it is (x, y, h, push: how hard the water pushes, over its grip).
  update(body) {
    const dt = this.dt;
    this.t += dt; this.since += dt; this.timer -= dt; this.x = body.x; this.y = body.y;
    this.nerve *= Math.exp(-dt / 45);                  // jumpy right after a scare, bold after a long calm
    const c = this.cmd, st = this.state, nerve = this.nerve, cur = this.cur;
    c.shuffle = -1;

    // ── The senses → events (each with a short refractory time, so one cause sets off one reaction) ──
    if (body.push > 2.5 || (body.push > 1.6 && nerve > 0.6)) this.event(E.WATER, true);
    else if (this.wet > 0.0012 && st !== S.FLEE && st !== S.TUMBLE && !this.hidden()) {
      if (hyp(this.x - this.bx, this.y - this.my) < 0.1) { if (st !== S.HIDE) this.set(S.HIDE, this.r(2, 4)); }   // at the mouth: duck in till it drains
      else if ((st !== S.STEPBACK || this.gy < this.y + 0.05) && this.t - this.refr[E.WATER] > 0.5) this.event(E.WATER, false);
    } else if (this.arrive < (this.pickOn ? 0.6 : 1.4) && this.t - this.refr[E.WAVE] > 1.5 && st !== S.FLEE && st !== S.STEPBACK && st !== S.TUMBLE && !this.hidden()) {
      // Felt later while it's busy picking (eyes and claws down), so then it's more often caught late.
      if (hyp(this.x - this.bx, this.y - this.my) < 0.12) { if (this.arrive < 0.5) { this.refr[E.WAVE] = this.t; this.set(S.HIDE, this.r(2, 4)); } }
      else this.event(E.WAVE, this.arrive < (this.pickOn ? 0.55 : 0.35));
    }
    if (this.light > 0.55 && this.lightWas <= 0.55 && this.t - this.refr[E.FLASH] > 1.2) this.event(E.FLASH, false);
    if (cur.on) {
      const dx = cur.x - this.x, dy = cur.y - this.y, d = hyp(dx, dy), sp = hyp(cur.vx, cur.vy);
      const closing = -(dx * cur.vx + dy * cur.vy) / Math.max(d, 1e-3), hb = this.habit;
      // Slow and near for a long time: it gets used to it.
      this.habit = d < 0.4 && sp < 0.15 ? Math.min(1, hb + dt / 25) : Math.max(0, hb - dt / 40);
      if (d < 0.22 * (1 - 0.4 * hb) && sp > 0.45 * (1 + 1.5 * hb) && this.t - this.refr[E.NEAR] > 2.5) this.event(E.NEAR, false);
      else if (d < 0.3 && this.t - this.refr[E.BETWEEN] > 4 && !this.hidden() && this.between(dx, dy)) this.event(E.BETWEEN, false);
      else if (d < 0.6 && closing > 0.12 && nerve > 0.5 && this.t - this.refr[E.FAR] > 3) this.event(E.FAR, true);
    } else this.habit = Math.max(0, this.habit - dt / 40);
    // Noise: small startles at nothing, now and then a real scare home (about once every minute or two, with
    // the pointer and the water included).
    if (TABLE[this.state][3] & 16 || this.state === S.REST) {
      if (this.next() < dt * (5 + 5 * nerve) / 60 * R31 && this.t - this.refr[E.ALARM] > 3) this.event(E.ALARM, false);
      else if (this.next() < dt * 1.0 / 60 * R31 && this.t - this.refr[E.SCARE] > 40 && this.t > 20) this.event(E.SCARE, true);
    }

    // ── State timers and what comes next ──
    this.step(body);
    this.plan(body);
    this.life();
  }

  // Is the pointer between it and its burrow (and close to the line home)?
  between(dx, dy) {
    const hx = this.bx - this.x, hy = this.by - this.y, L = hyp(hx, hy);
    if (L < 0.2) return false;
    const t = (dx * hx + dy * hy) / (L * L), off = Math.abs(dx * hy - dy * hx) / L;
    return t > 0.05 && t < 0.9 && off < 0.12;
  }

  step(body) {
    const dt = this.dt;
    const st = this.state, c = this.cmd, done = this.timer <= 0;
    const arrived = !this.moving || hyp(this.gx - this.x, this.gy - this.y) < 0.02;
    switch (st) {
      case S.REST:
        if (done) { if (this.nerve < 0.6 && this.rand() < 0.75) this.forage(); else this.set(S.REST); }
        break;
      case S.FORAGE:
        if (done) { this.set(S.HOME); this.goTo(this.bx, this.my, this.r(0.16, 0.24), false); break; }
        // Edge down behind a draining wave; a new patch of sand now and then.
        if (this.edge > 0 && this.edge < this.y - 0.14 && this.arrive > 5 && this.next() < dt * 0.8 * R31) this.patch(this.edge + this.r(0.06, 0.12));
        else if (arrived && this.next() < dt * 0.26 * R31) this.patch(this.y + this.r(-0.08, 0.06));   // every 4 s or so
        break;
      case S.HOME:
        if (arrived) this.set(S.REST);
        break;
      case S.STARTLE:
        if (done) this.carryOn();
        break;
      case S.FREEZE:
        if (!done) break;
        // Still right there when the freeze ends: it runs home.
        if (this.after === AFTER_RESUME && this.near(0.16)) { this.after = AFTER_HOME; this.scares++; this.nerve = Math.min(1, this.nerve + 0.35); }
        if (this.after === AFTER_HOME) { this.set(S.FLEE); this.goTo(this.bx, this.my, this.top(), this.fps > 15); }
        else if (this.after === AFTER_UPHILL) { this.set(S.FLEE); this.goTo(this.x + this.r(-0.1, 0.1), this.y + this.r(0.3, 0.45), this.top(), this.fps > 15); }
        else this.carryOn();
        this.after = AFTER_RESUME;
        break;
      case S.STEPBACK:
        if (arrived) {
          if (this.arrive < 0.8 || this.wet > 0.0008) this.goTo(this.x, this.y + 0.15, this.spd, false);   // still coming: further
          else if (this.reachUp()) this.set(S.FORAGE, this.r(4, 12));
        }
        break;
      case S.FLEE:
        if (arrived) {
          const home = hyp(this.x - this.bx, this.y - this.my) < 0.05;
          if (home) this.set(S.WATCH); else this.set(this.nerve > 0.6 ? S.HOME : S.REST, this.r(1, 3));
          if (!home && this.state === S.HOME) this.goTo(this.bx, this.my, this.r(0.18, 0.26), false);
        }
        break;
      case S.WATCH:
        if (done) { if (this.out || this.nerve < 0.3) { this.set(S.HOME); this.goTo(this.bx, this.my, 0.14, false); } else this.set(S.HIDE); this.out = false; }
        break;
      case S.HIDE:
        if (done) this.set(S.PEEK);
        break;
      case S.PEEK:
        if (done) { this.set(S.WATCH, this.r(1.5, 3)); this.out = true; }   // comes out: up at the mouth, watching, then rest
        break;
      case S.THREAT:
        if (done) {                                            // back off sideways, away from the pointer
          const cur = this.cur, ax = this.x - cur.x, ay = this.y - cur.y, a = hyp(ax, ay) || 1;
          this.set(S.STEPBACK); this.goTo(this.x + ax / a * 0.16, this.y + ay / a * 0.16, 0.2, false);
        }
        break;
      case S.TUMBLE:
        if (done) { this.set(S.FLEE); this.goTo(this.bx, this.my, this.top(), this.fps > 15); }
        break;
    }
  }
  carryOn() {                                        // back to what it was doing, with the time it had left
    const r = this.resume; this.set(r, r === S.REST || r === S.FORAGE || r === S.WATCH ? Math.max(1, this.resumeT) : undefined);
    if (r === S.FORAGE || r === S.HOME || r === S.STEPBACK) this.moving = true;
  }
  forage() {
    this.set(S.FORAGE);
    this.patch(this.reach - this.r(0.08, 0.3), this.bx + this.r(-0.35, 0.35));
  }
  patch(y, x) { this.goTo(x !== undefined ? x : this.x + this.r(-0.12, 0.12), y, this.r(WALK[0], WALK[1]), false); }
  // Learn how far up the water comes: the band it just wetted is where the food is.
  reachUp() { if (this.edge > 0) this.reach = clamp(0.7 * this.reach + 0.3 * (this.edge + 0.15), 2.05, this.by - 0.15); return true; }

  // Where it goes and how: sideways, in bouts of a few steps each its own speed, with pauses; facing what it
  // watches (the sea, or the pointer), or turned to the side it runs to.
  plan(body) {
    const dt = this.dt;
    const c = this.cmd, st = this.state, T = TABLE[st], cur = this.cur;
    c.stand = T[5]; c.freeze = st === S.FREEZE || st === S.STARTLE ? 1 : 0; c.threat = st === S.THREAT ? 1 : 0;
    c.tumble = st === S.TUMBLE ? 1 : 0; c.skid = 0; c.acc = 1.2; c.turnK = 55;
    const atHole = hyp(this.x - this.bx, this.y - this.by) < 0.025;
    c.sink = (st === S.HIDE || st === S.PEEK) && atHole ? 1 : st === S.WATCH && atHole ? 0.15 : 0; c.peek = st === S.PEEK ? 1 : 0;
    c.carry = st === S.THREAT ? 1 : 0.06;
    // What it watches: the pointer when it is close and moving, else the sea.
    let attn = UP;
    if (cur.on && hyp(cur.x - this.x, cur.y - this.y) < 0.6 && (st === S.THREAT || st === S.FREEZE || st === S.WATCH || st === S.PEEK))
      attn = Math.atan2(cur.y - this.y, cur.x - this.x);
    this.attn = attn;
    let vx = 0, vy = 0;
    if ((st === S.HIDE || st === S.WATCH) && !atHole && !this.moving) this.goTo(this.bx, this.by, 0.3, false);   // in at the mouth
    if (this.moving && !c.freeze && st !== S.TUMBLE && st !== S.PEEK && st !== S.THREAT) {
      const dx = this.gx - this.x, dy = this.gy - this.y, d = hyp(dx, dy);
      let v = this.spd;
      if (T[3] & 16) {                                   // bouts of a few steps, then a pause
        if (this.bout <= 0) {
          if (this.pausing > 0) this.pausing -= dt;
          else { this.bout = this.r(0.3, 1.1); this.boutV = clamp(this.spd * this.r(0.6, 1.3), WALK[0], WALK[1] + 0.04); }
        } else { this.bout -= dt; if (this.bout <= 0) this.pausing = this.r(0.15, 1.0) * (1 - 0.6 * this.nerve); }
        v = this.bout > 0 ? this.boutV : 0;
      }
      v = Math.min(v, this.top()) * smooth(0, 0.03 + 0.3 * v, d);     // eased into the goal
      if (d < 0.02) this.moving = false; else { vx = dx / d * v; vy = dy / d * v; }
      if (this.run && v > 0.4) { c.acc = 6.5; c.stand = 0.62; }
      else if (v > 0.3) c.acc = 3;
    }
    if (st === S.FLEE && this.fps > 15 && hyp(this.gx - this.x, this.gy - this.y) < 0.06) { c.skid = 1; c.acc = 5.5; }
    c.vx = vx; c.vy = vy;
    // Heading: sideways to where it goes, turned toward what it watches (up to 40°); at rest, small turns.
    const sp = hyp(vx, vy);
    if (sp > 0.05) {
      const m = Math.atan2(vy, vx), a = m + Math.PI / 2, b = m - Math.PI / 2;
      const side = Math.abs(angleDiff(a, attn)) < Math.abs(angleDiff(b, attn)) ? a : b;
      c.heading = side + clamp(angleDiff(side, attn), -0.7, 0.7) * (this.run ? 0.3 : 1);
    } else c.heading = attn + ((T[3] & 8) ? this.jit : 0);
    if (st === S.THREAT || st === S.FREEZE) c.turnK = 80;
  }

  // Critter life: eye stalks swivel each on its own and flick down, claws pick and wipe, legs shift their weight,
  // small turns. Freeze stops all of it but the eyes.
  life() {
    const dt = this.dt;
    const c = this.cmd, L = TABLE[this.state][3], cur = this.cur, still = hyp(c.vx, c.vy) < 0.02;
    for (let s = 0; s < 2; s++) {
      this.eyeT[s] -= dt; this.flickT[s] -= dt;
      if (this.eyeT[s] <= 0) { this.eyeL[s] = this.r(-0.7, 0.7); this.eyeT[s] = this.r(0.4, 2.4) * (1 - 0.5 * this.nerve); }
      let look = (L & 1) ? this.eyeL[s] : 0;
      if (cur.on && hyp(cur.x - this.x, cur.y - this.y) < 0.8 && hyp(cur.vx, cur.vy) > 0.03) {
        const a = angleDiff(this.attnH || UP, Math.atan2(cur.y - this.y, cur.x - this.x));   // the eyes follow it
        look = clamp(Math.sin(a) * 0.9, -0.8, 0.8);
      }
      c.look[s] = look;
      if ((L & 1) && this.flickT[s] < -this.r(2, 7)) this.flickT[s] = this.r(0.12, 0.25);           // a flick down
      c.eyes[s] = this.flickT[s] > 0 ? 0.15 : 1;
    }
    if (this.state === S.STARTLE && this.since < 0.2) { c.look[0] = c.look[1] = this.since < 0.1 ? 0.7 : -0.7; }   // the eyes flick
    // Claws: pick at the sand when stopped while foraging; wipe the mouth now and then at rest.
    this.pickT -= dt; c.pick[0] = c.pick[1] = 0;
    this.pickOn = (L & 2) && still && this.state === S.FORAGE ? 1 : 0;
    if ((L & 2) && still) {
      if (this.pickT <= 0) {
        if (this.pickOn) { this.pickS = 1 - this.pickS; this.pickT = this.r(0.35, 1.1); this.wipe = 0.3; }
        else if (this.rand() < 0.35) { this.wipe = this.r(0.6, 1.0); this.pickT = this.r(3, 8); }
        else this.pickT = this.r(1.5, 5);
      }
      if (this.wipe > 0) {
        this.wipe -= dt;
        if (this.pickOn) c.pick[this.pickS] = 1;
        else { const w = Math.sin(this.wipe * 18); c.pick[0] = 0.3 * Math.max(0, w); c.pick[1] = 0.3 * Math.max(0, -w); }
      }
    }
    // Legs shift their weight, and small turns, at rest.
    this.lifeT -= dt; this.turnT -= dt;
    if ((L & 4) && still && this.lifeT <= 0) { c.shuffle = Math.floor(this.rand() * 8); this.lifeT = this.r(1.2, 4.5); }
    if ((L & 8) && this.turnT <= 0) { this.jit = this.r(-0.4, 0.4); this.turnT = this.r(2, 6); }
    this.attnH = c.heading;
  }

  // The still frame (settle()): a resting pose, at the mouth if it is near home or in the burrow, else crouched
  // where it is.
  settle() {
    const home = this.hidden() || hyp(this.x - this.bx, this.y - this.by) < 0.3;
    this.set(S.REST); this.moving = false;
    const c = this.cmd; c.vx = c.vy = 0; c.freeze = 0; c.threat = 0; c.carry = 0.06; c.sink = 0; c.peek = 0; c.tumble = 0;
    c.stand = 0.38; c.heading = UP; c.eyes[0] = c.eyes[1] = 1; c.look[0] = c.look[1] = 0; c.pick[0] = c.pick[1] = 0;
    return home;
  }
}
CrabMind.S = S; CrabMind.NAMES = NAMES; CrabMind.TABLE = TABLE; CrabMind.TOP = TOP; CrabMind.TOP15 = TOP15;
window.CrabMind = CrabMind;
})();
