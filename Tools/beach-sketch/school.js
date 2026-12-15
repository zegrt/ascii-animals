'use strict';
// One crossing for the look test. World coordinates in metres, headings in radians.
// Like Ocean's World.stepFish, steer from nearby visible neighbours. At this
// size we can visit every pair and keep the entire previous step intact.
function makeSchool(left, top) {
  const n = 10, fish = new Float32Array(4 * n), box = new Float32Array(4);
  const beat = new Float32Array(2*n), cycle = new Float64Array(n);
  const vx = new Float64Array(n), vy = new Float64Array(n), size = new Float64Array(n);
  for (let i = 0; i < n; i++) {
    const a = i * 2.4, r = Math.sqrt((i + 0.5) / n);
    fish[4*i] = left - 0.24 + 0.56 * r * Math.cos(a);
    fish[4*i+1] = top + 0.27 + 0.21 * r * Math.sin(a);
    size[i] = 0.176 + 0.022 * Math.sin(7.7 * i);
    cycle[i] = a;
    vx[i] = 0.35 + 0.05*Math.cos(a);
    vy[i] = 0.04 * Math.sin(a);
  }
  function step(t, dt) {
    for (let i = 0; i < n; i++) {
      const k = i * 4, x = fish[k], y = fish[k+1];
      const blind = -0.85 * Math.sqrt(vx[i]**2 + vy[i]**2);
      let sx = 0, sy = 0, cx = 0, cy = 0, ax = 0, ay = 0, count = 0;
      for (let j = 0; j < n; j++) {
        const dx = fish[4*j] - x, dy = fish[4*j+1] - y, d2 = dx*dx + dy*dy;
        if (d2 > 0.44**2 || d2 < 1e-9) continue;
        const d = Math.sqrt(d2);
        if (dx*vx[i] + dy*vy[i] < blind * d) continue;
        const push = Math.max(0, (size[i] - 0.016 + 0.065*Math.abs(dx)/d) / d - 1);
        sx -= dx * push; sy -= dy * push;
        cx += dx; cy += dy;
        ax += vx[j]; ay += vy[j]; count++;
      }
      // A change of heading starts at the leading edge, then travels back
      // through alignment. Short bursts and coasts vary between neighbours.
      const phase = 4.3*t + 2.4*i, lead = count < 3 ? 1 : 0.32;
      const turn = 1.17*Math.sin(1.85*t + 1.4 + 0.75*Math.sin(1.6*t) + 1.45*(x-left)) + 0.34*Math.sin(4*t);

      const pace = 0.375 + 0.085*Math.sin(2.8*t) + 0.135*Math.sin(phase) + 0.043*Math.sin(1.7*t+i);
      let fx = 24*sx + 3*(pace*Math.cos(turn*0.55) - vx[i]);
      let fy = 24*sy + lead*5*(pace*Math.sin(turn) - vy[i]) + 0.63*Math.cos(phase) + 0.34*Math.sin(1.7*t+i*3.8);
      fy += 24*(Math.max(0, top + 0.175 - y) - Math.max(0, y - top - 0.45));
      if (count) {
        fx += 3*(ax/count - vx[i]) + 1.8*cx/count;
        fy += 2.6*(ay/count - vy[i]) + 1.1*cy/count;
      }
      fish[k+2] = vx[i] + dt*fx;
      fish[k+3] = vy[i] + dt*fy;
    }
    let x0 = Infinity, x1 = -Infinity, y0 = Infinity, y1 = -Infinity;
    for (let i = 0; i < n; i++) {
      const k = 4*i;
      vx[i] = fish[k+2]; vy[i] = fish[k+3];
      const x = fish[k] += vx[i]*dt, y = fish[k+1] += vy[i]*dt;
      const speed = Math.sqrt(vx[i]**2 + vy[i]**2);
      // A travelling bend reaches the tail after the narrow part of the body.
      const effort = Math.min(1, Math.max(0, (speed - 0.22) / 0.30));
      cycle[i] += dt * 2*Math.PI * (1.45 + 2.1*effort);
      beat[2*i] = (0.20 + 0.10*effort)*Math.sin(cycle[i]);
      beat[2*i+1] = (0.09 + 0.05*effort)*Math.sin(cycle[i] + 0.95);
      const scale = 0.5 * size[i] / Math.max(0.001, speed);
      fish[k+2] *= scale; fish[k+3] *= scale; // half-length along the heading
      x0 = Math.min(x0,x); x1 = Math.max(x1,x); y0 = Math.min(y0,y); y1 = Math.max(y1,y);
    }
    box[0] = x0-0.29; box[1] = y0-0.29; box[2] = x1+0.14; box[3] = y1+0.29;
  }
  return { n, fish, beat, box, step };
}
