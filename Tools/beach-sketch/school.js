'use strict';
// One crossing for the look test. World coordinates in metres, headings in radians.
// Like Ocean's World.stepFish, steer from nearby visible neighbours. At this
// size we can visit every pair and keep the entire previous step intact.
function makeSchool(left, top) {
  const n = 26, fish = new Float32Array(4 * n), box = new Float32Array(4);
  const beat = new Float32Array(n);
  const vx = new Float64Array(n), vy = new Float64Array(n), size = new Float64Array(n);
  for (let i = 0; i < n; i++) {
    const a = i * 2.4, r = Math.sqrt((i + 0.5) / n);
    fish[4*i] = left - 0.31 + 0.45 * r * Math.cos(a);
    fish[4*i+1] = top + 0.22 + 0.17 * r * Math.sin(a);
    size[i] = 0.065 + 0.015 * Math.sin(7.7 * i);
    vx[i] = 0.38;
    vy[i] = 0.04 * Math.sin(a);
  }
  function step(t, dt) {
    for (let i = 0; i < n; i++) {
      const k = i * 4, x = fish[k], y = fish[k+1];
      const blind = -0.85 * Math.sqrt(vx[i]**2 + vy[i]**2);
      let sx = 0, sy = 0, cx = 0, cy = 0, ax = 0, ay = 0, count = 0;
      for (let j = 0; j < n; j++) {
        const dx = fish[4*j] - x, dy = fish[4*j+1] - y, d2 = dx*dx + dy*dy;
        if (d2 > 0.23**2 || d2 < 1e-9) continue;
        const d = Math.sqrt(d2);
        if (dx*vx[i] + dy*vy[i] < blind * d) continue;
        const push = Math.max(0, 0.108 / d - 1);
        sx -= dx * push; sy -= dy * push;
        cx += dx; cy += dy;
        ax += vx[j]; ay += vy[j]; count++;
      }
      // A change of heading starts at the leading edge, then travels back
      // through alignment. Short bursts and coasts vary between neighbours.
      const phase = 4.3*t + 2.4*i, lead = count < 4 ? 1 : 0.32;
      const turn = 1.17*Math.sin(1.85*t + 1.4 + 0.75*Math.sin(1.6*t) + 2.2*(x-left)) + 0.34*Math.sin(4*t);
      beat[i] = 0.61 + 0.39*Math.sin(phase);
      const pace = 0.425 + 0.085*Math.sin(2.8*t) + 0.10*Math.sin(phase);
      let fx = 30*sx + 3*(pace*Math.cos(turn*0.55) - vx[i]);
      let fy = 30*sy + lead*5*(pace*Math.sin(turn) - vy[i]) + 0.46*Math.cos(phase);
      fy += 14*(Math.max(0, top + 0.15 - y) - Math.max(0, y - top - 0.37));
      if (count) {
        fx += 4*(ax/count - vx[i]) + 3*cx/count;
        fy += 4*(ay/count - vy[i]) + 3*cy/count;
      }
      fish[k+2] = vx[i] + dt*fx;
      fish[k+3] = vy[i] + dt*fy;
    }
    let x0 = Infinity, x1 = -Infinity, y0 = Infinity, y1 = -Infinity;
    for (let i = 0; i < n; i++) {
      const k = 4*i;
      vx[i] = fish[k+2]; vy[i] = fish[k+3];
      const x = fish[k] += vx[i]*dt, y = fish[k+1] += vy[i]*dt;
      const scale = 0.5 * size[i] / Math.max(0.001, Math.sqrt(vx[i]**2 + vy[i]**2));
      fish[k+2] *= scale; fish[k+3] *= scale; // half-length along the heading
      x0 = Math.min(x0,x); x1 = Math.max(x1,x); y0 = Math.min(y0,y); y1 = Math.max(y1,y);
    }
    box[0] = x0-0.07; box[1] = y0-0.07; box[2] = x1+0.07; box[3] = y1+0.07;
  }
  return { n, fish, beat, box, step };
}
