'use strict';
/* ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════
   The sand fleas (beach2q, docs/plans/2026-12-12-crab-life.md 4d): a click drops one. One small glyph, about 1.5 cm,
   pale and sandy, that reads by what it does and what the crab does to it, as the Web's fly does.
   - It hops in quick, erratic jumps (short arcs, a few cm to about 30), pausing unevenly between.
   - It flees when the crab gets close or comes on fast; a crab that stalks (stop-start) gets nearer.
   - Left alone for 30 to 60 s it burrows: a small puff of sand and it is gone.
   - In the water it lands with a ring of glow and tumbles with the swash until it strands, then hops again. Taken
     out past the break by a drain, it is gone.
   At most 3; a 4th drop replaces the oldest. Plain numbers in a fixed pool, one seeded stream: it ports.
   The host (crab-body.html) fills each flea's water (h, fx, fy, wet, ok) from the read-back before step(), draws
   it, and reads `ev` (what happened this frame: a landing, a burrow) for the glow and the sand.
   ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════ */
(function () {
const TAU = 2 * Math.PI;
const hyp = (x, y) => Math.sqrt(x * x + y * y);
// States. FALL: dropped, coming down. REST: on the sand, a pause. HOP: in the air. SWIM: tumbled by the water.
// BURROW: going into the sand. HELD: in the crab's claws. Off: none.
const F = { OFF: 0, FALL: 1, REST: 2, HOP: 3, SWIM: 4, BURROW: 5, HELD: 6 };
// What it does, as numbers (m, s). hop: a short one (most) or a long one; flee: away from the crab.
const K = {
  fall: 0.2, fallH: 0.25,                          // dropped from about 25 cm
  pause: [0.3, 3.4], hopShort: [0.03, 0.12], hopLong: [0.12, 0.3], longShare: 0.25,
  hopT: [0.1, 0.7],                                // in the air: 0.1 s + 0.7 s per m
  flee: [0.18, 0.3], alarmR: 0.16, watchR: 0.4,    // too close: off; within watchR a crab coming on fast alarms it
  alone: [30, 60], burrowT: 0.8,
  strand: 0.0025, swept: 0.003, tumbleK: 0.85, ground: [0.002, 0.012],   // stranded below this depth (m); swept up above
                                                   // it; carried at the flow × tumbleK, dragging on the sand in thin water
};
const EV = { LAND: 1, LAND_WATER: 2, BURROW: 3, GONE: 4, IN: 5 };   // IN: gone into the sand
function rng(seed) { let a = seed >>> 0; return () => { a = (a + 0x6D2B79F5) >>> 0; let t = a; t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return ((t ^ (t >>> 14)) >>> 1) / 2147483648; }; }

class Fleas {
  // bounds: [x0, x1, y0, y1] where it may hop; sea: below this y (m, up the screen) it is past the break and gone.
  constructor(seed, n, bounds, sea) {
    this.rand = rng(seed * 4481 + 3); this.bounds = bounds; this.sea = sea; this.t = 0;
    this.c = new Float64Array(5);   // the host fills it each frame: dt, the crab's x, y, vx, vy (doubles passed to a call box)
    this.f = [];
    for (let k = 0; k < n; k++) this.f.push({ st: F.OFF, x: 0, y: 0, z: 0, sx: 0, sy: 0, tx: 0, ty: 0, hz: 0, u: 0, dur: 0,
      timer: 0, alarm: 0, alone: 0, aloneAt: 0, born: 0, pin: 0, roll: 0, ev: 0, n0: 0,
      h: 0, fx: 0, fy: 0, wet: 0, ok: 0, dry: 0, up: 0 });
  }
  r(lo, hi) { return lo + (hi - lo) * this.rand(); }
  // A click: it lands at (x, y). n: the read-back's count now (its water is known once a later read comes in).
  drop(x, y, n) {
    let f = null;
    for (const q of this.f) if (q.st === F.OFF) { f = q; break; }
    if (!f) { f = this.f[0]; for (const q of this.f) if (q.born < f.born) f = q; }   // the oldest goes
    f.st = F.FALL; f.x = f.sx = f.tx = x; f.y = f.sy = f.ty = y; f.u = 0; f.dur = K.fall; f.hz = K.fallH; f.z = K.fallH;
    f.alarm = 0; f.timer = 0; f.alone = 0; f.aloneAt = this.r(K.alone[0], K.alone[1]); f.born = this.t; f.pin = 0; f.ok = 0; f.n0 = n; f.dry = 0; f.up = 0;
    return this.f.indexOf(f);
  }
  live(k) { const s = this.f[k].st; return s !== F.OFF; }
  // What the crab sees: on the sand or in the air (huntable), in the water, going under or held (not).
  huntable(k) { const s = this.f[k].st; return s === F.REST || s === F.HOP || s === F.FALL; }
  hop(f, dist, ang, fast) {
    const b = this.bounds;
    let tx = f.x + Math.cos(ang) * dist, ty = f.y + Math.sin(ang) * dist;
    tx = Math.max(b[0], Math.min(b[1], tx)); ty = Math.max(b[2], Math.min(b[3], ty));
    const d = hyp(tx - f.x, ty - f.y);
    f.st = F.HOP; f.sx = f.x; f.sy = f.y; f.tx = tx; f.ty = ty; f.u = 0;
    f.dur = (K.hopT[0] + K.hopT[1] * d) * (fast ? 0.8 : 1); f.hz = 0.015 + 0.3 * d;
  }
  // Off on its own: mostly short hops, now and then a long one; uphill when the water is near or it just stranded.
  wander(f, dx, dy, distance) {
    const long = this.rand() < K.longShare, d = long ? this.r(K.hopLong[0], K.hopLong[1]) : this.r(K.hopShort[0], K.hopShort[1]);
    // On dry sand the damp band is seaward. On a newly stranded flea the pull reverses.
    // Nearby motion bends even an ordinary exploratory hop away from the crab.
    const drift = this.rand() * TAU, away = Math.max(0, 1 - distance / K.watchR) / Math.max(distance, 0.001);
    const shore = Math.max(f.up, Math.min(1, f.h / K.swept), f.y < this.sea + 0.25 ? 1 : 0);
    const damp = Math.max(0, 1 - f.wet);
    const a = Math.atan2(Math.sin(drift) + 2 * dy * away + 1.4 * shore - 0.85 * damp,
                         Math.cos(drift) + 2 * dx * away);
    f.up *= 0.4;
    this.hop(f, d, a, false);
  }
  // Away from (x, y), quickly and far.
  flee(f, x, y) {
    const a = Math.atan2(f.y - y, f.x - x) + this.r(-0.6, 0.6);
    this.hop(f, this.r(K.flee[0], K.flee[1]), a, true); f.alarm = 0; f.alone = 0;
  }
  // The crab: pounce outcome. pin: it doesn't see the strike coming (caught); else it is off as the crab arrives.
  pinned(k, on) { this.f[k].pin = on ? 1 : 0; }
  startle(k, x, y) { const f = this.f[k]; if (f.st === F.REST || f.st === F.FALL) this.flee(f, x, y); }
  take(k) { const f = this.f[k]; f.st = F.HELD; f.z = 0; f.pin = 0; }
  eaten(k) { this.f[k].st = F.OFF; }
  // One frame (this.c: dt and the crab).
  step() {
    const c = this.c, dt = c[0], cx = c[1], cy = c[2], cvx = c[3], cvy = c[4];
    this.t += dt;
    for (const f of this.f) {
      f.ev = 0;
      if (f.st === F.OFF || f.st === F.HELD) continue;
      if (f.st === F.FALL || f.st === F.HOP) {
        f.u = Math.min(1, f.u + dt / f.dur);
        const e = f.st === F.FALL ? f.u * f.u : f.u;   // dropped: it falls; a hop: steady across, an arc up
        f.x = f.sx + (f.tx - f.sx) * e; f.y = f.sy + (f.ty - f.sy) * e;
        f.z = f.st === F.FALL ? f.hz * (1 - f.u * f.u) : f.hz * Math.sin(Math.PI * f.u);
        if (f.u < 1) continue;
        if (f.st === F.FALL && !f.ok && (f.timer += dt) < 0.3) continue;   // (its water not known yet: a moment more)
        f.z = 0;
        if (f.ok && f.h > K.swept) { f.st = F.SWIM; f.ev = EV.LAND_WATER; f.dry = 0; continue; }
        f.st = F.REST; f.timer = K.pause[0] + (K.pause[1] - K.pause[0]) * Math.pow(this.rand(), 1.6); f.ev = EV.LAND;   // mostly short, now and then long
        continue;
      }
      if (f.st === F.SWIM) {                       // tumbled with the swash until it strands
        const g = Math.min(1, Math.max(0, (f.h - K.ground[0]) / (K.ground[1] - K.ground[0]))), k = K.tumbleK * g * g * (3 - 2 * g);
        f.x += f.fx * k * dt; f.y += f.fy * k * dt; f.roll += dt * (0.3 + 0.7 * g);
        f.dry = f.ok && f.h < K.strand ? f.dry + dt : 0;
        if (f.y < this.sea || f.x < this.bounds[0] - 0.2 || f.x > this.bounds[1] + 0.2) { f.st = F.OFF; f.ev = EV.GONE; continue; }   // out past the break
        if (f.dry > 0.25) { f.st = F.REST; f.timer = this.r(0.4, 1.3); f.up = 2; f.alone = 0; }
        continue;
      }
      if (f.st === F.BURROW) {
        f.u += dt / K.burrowT;
        if (f.u >= 1) { f.st = F.OFF; f.ev = EV.IN; }
        continue;
      }
      // REST: a pause; the water may come; the crab may come.
      if (f.ok && f.h > K.swept) { f.st = F.SWIM; f.dry = 0; continue; }
      const dx = f.x - cx, dy = f.y - cy, d = hyp(dx, dy), closing = -(dx * cvx + dy * cvy) / Math.max(d, 1e-3);
      if (d < K.watchR) f.alone = 0; else f.alone += dt;
      if (!f.pin) {
        if (d < K.alarmR) f.alarm += dt / 0.4;                              // too close: off within a moment
        else if (d < K.watchR && closing > 0.15) f.alarm += dt * closing / 0.35;  // coming on: a long rush sets it off
        else f.alarm = Math.max(0, f.alarm - dt / 1.5);
        if (f.alarm >= 1) { this.flee(f, cx, cy); continue; }
      }
      if (f.alone > f.aloneAt) { f.st = F.BURROW; f.u = 0; f.ev = EV.BURROW; continue; }
      f.timer -= dt * (1 + f.alarm + Math.max(0, 1 - f.wet));
      if (f.timer <= 0 && !f.pin) this.wander(f, dx, dy, d);
    }
  }
}
Fleas.F = F; Fleas.EV = EV; Fleas.K = K;
window.Fleas = Fleas;
})();
