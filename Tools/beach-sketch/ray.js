'use strict';
// Metres and seconds. The fourth point in the fleas' water read is under the ray.
const VISITS = { gapMin: 120, gapMax: 360, stayMin: 20, stayMax: 40 };
class Ray {
  constructor(seed, left, width, top, shore) {
    this.seed = Math.imul(seed, 0x9e3779b9);
    this.left = left; this.width = width; this.top = top; this.shore = shore;
    this.active = false; this.rest();
  }
  random() {
    this.seed = (Math.imul(this.seed, 1664525) + 1013904223) >>> 0;
    return this.seed / 4294967296;
  }
  rest() {
    this.active = false;
    this.wait = VISITS.gapMin + this.random() * (VISITS.gapMax - VISITS.gapMin);
  }
  enter(q) {
    this.active = true; this.first = q.n;
    this.side = this.random() < 0.5 ? 1 : -1;
    this.speed = (this.width + 0.49) / (VISITS.stayMin + this.random() * (VISITS.stayMax - VISITS.stayMin));
    this.x = this.left + (this.side > 0 ? -0.32 : this.width + 0.32);
    this.deep = this.shore - 0.55 + 0.08 * this.random();
    this.y = this.deep; this.vy = this.flow = this.fear = this.alarm = 0;
    this.depth = 0.045; this.hunger = this.random() * 0.55;
    this.phase = this.random() * 6.283;
    this.angle = this.side > 0 ? 0 : Math.PI;
  }
  step(dt, cur, q, pose, wing) {
    if (!this.active) {
      this.wait -= dt;
      if (this.wait > 0) return;
      this.enter(q);
    }
    if (q.npRead === 4 && q.n >= this.first + 2) {
      const i = q.data.length - 4;
      this.depth = q.data[i];
      this.flow += (q.data[i + 2] - this.flow) * (1 - Math.exp(-dt * 6));
    }
    // A nearby swipe startles even when it crosses between two pointer samples.
    if (cur.on) {
      const dx = this.x - cur.x, dy = this.y - cur.y, v2 = cur.vx * cur.vx + cur.vy * cur.vy;
      const t = clamp(-(dx * cur.vx + dy * cur.vy) / (v2 + 0.001), 0, 0.06);
      const d = hyp(dx + t * cur.vx, dy + t * cur.vy);
      this.fear = Math.max(this.fear, smooth(0.45, 1.25, Math.sqrt(v2)) * (1 - smooth(0.22, 0.48, d)));
    }
    this.fear *= Math.exp(-dt / 1.8);
    // Hunger draws it in. A meal or a falling water level releases that pull.
    const thin = 1 - smooth(0.019, 0.035, this.depth);
    this.alarm = Math.max(thin, this.alarm * Math.exp(-dt / 1.6));
    const food = smooth(this.shore - 0.405, this.shore - 0.33, this.y);
    this.hunger = clamp(this.hunger + dt * (0.065 - 0.32 * food), 0, 1);
    const feed = smooth(0.45, 0.88, this.hunger) * (1 - this.alarm);
    const seek = lerp(this.deep, this.shore - 0.32, feed) - this.y;
    const escape = smooth(0.24, 0.62, this.fear);
    const swim = clamp(1.3 * seek - 0.22 * this.alarm, -0.19, 0.125);
    this.vy += (lerp(swim, -0.96, escape) - this.vy) * (1 - Math.exp(-dt * (3 + 10 * escape)));
    const vx = this.side * this.speed * (1 - 0.32 * food);
    this.x += dt * vx;
    // A conservative bed limit also covers delayed samples while a crest drains.
    const carry = this.flow * (this.flow > 0 ? 0.33 : 0.49);
    this.y += dt * Math.min(this.vy + carry, 4 * (this.shore - 0.31 - this.y));
    if (this.x < this.left - 0.33 || this.x > this.left + this.width + 0.33 || this.y < this.top - 0.33) {
      this.rest(); pose.fill(0); wing.fill(0); return;
    }
    q.np = 4; q.pts[6] = this.x; q.pts[7] = this.y;
    this.angle += angleDiff(this.angle, Math.atan2(this.vy, vx)) * (1 - Math.exp(-dt * (3 + 8 * escape)));
    this.phase += dt * (3.4 + food + 7 * escape);
    pose[0] = this.x; pose[1] = this.y; pose[2] = Math.cos(this.angle); pose[3] = Math.sin(this.angle);
    wing[0] = Math.sin(this.phase); wing[1] = Math.cos(this.phase);
    wing[2] = 1 + 4 * escape;
  }
}
