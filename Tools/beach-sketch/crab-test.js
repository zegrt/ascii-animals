'use strict';
/* ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════
   Clips, scenes, logs and measures for crab-body.html (loaded only with ?test=1; the live page never loads it).
   Served over http beside the page, with a server that takes POST /frame (PNG frames), /enc (an x264 encode the
   frames are piped into) and /save (a file).

     await crabTest.run({ secs: 120, log: 'crab2m-life-seed7', passes: crabTest.PASSES() })   (?seed=7&warm=136)
     await crabTest.run({ secs: 53, passes: crabTest.PASSES(), enc: 'crab2m-life-seed12-30s', encFrom: 23, encSecs: 30 })
     await crabTest.scene('dig')        (also chill, pointer; feed and tumble: crabTest.findWater(name), then on a
                                          fresh load crabTest.sceneAt(name, w))
     crabTest.obstacleFind(), then on a fresh load await crabTest.obstacle(w, { enc: 'crab2m-obstacle' })
     crabTest.postBench(8), crabTest.markCheck(120, 2), crabTest.cellKinds(60), crabTest.timing(900)
     crabTest.hangOut(855, 150)                    (beach2k: sitting still on the dry strip, facing the sea)
     await crabTest.digStills('dug')              (beach2m stage 1: dug in, the pit, prints on wet sand)
     await crabTest.clawStills('claws')           (beach2n: at rest, alert, walking; ?dpr=2)
     crabTest.digDrop(4, 60, 'SIT')               (beach2n: the largest drop in drawn body cells while it digs in)
     crabTest.waterTimes(), then on a fresh load await crabTest.waterStills('w', times)
                                                  (beach2o: the claw-still poses over lit water; ?dpr=2)
     await crabTest.gesture('catch')              (beach2q: the gestures, each a seeded scene; also escape, sea,
                                                   beside, full; crabTest.GESTURES lists them)
     await crabTest.pointer('gentle')            (beach2s: the pointer in the drives; also still, move, flick)

   Every run is deterministic for its seed: the sim reads the water back synchronously (sense.wait), so each frame
   sees the last frame's water whatever the GPU's timing.
   ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════ */
(function () {
const L = window.crabLife, S = L.S, Q = new URLSearchParams(location.search);
S.hook.sense.wait = true;
const T = window.crabTest = {};
const smooth = (a, b, x) => { const t = Math.max(0, Math.min(1, (x - a) / (b - a))); return t * t * (3 - 2 * t); };

// Paired checks independent of GPU timing. Give two crabs the same next wave after only
// one was soaked. Also check that quiet frames alone never produce a startle.
T.driveChecks = function () {
  const make = () => new CrabMind(7, 2, 3, 2.75, [1, 3, 1, 2.69], 60, 1 / 60);
  const body = { x: 2, y: 2.3, h: -Math.PI / 2, push: 0 };
  const dry = make(), wet = make(), quiet = make();
  wet.wet = 0.002; wet.update(body); wet.wet = 0;
  for (let i = 0; i < 7200; i++) quiet.update(body);
  if (quiet.startles || quiet.scares) throw Error('Reaction without a stimulus');
  for (const m of [dry, wet]) {
    m.rest(); m.hunger = 0.8; m.arrive = 1.15; m.update(body);
  }
  if (wet.appetite >= dry.appetite || wet.state !== CrabMind.S.STEPBACK || dry.state !== CrabMind.S.REST)
    throw Error('Contact did not change the next retreat');
  const hungry = make(), full = make();
  hungry.hunger = 1; full.hunger = 0;
  for (const m of [hungry, full]) { m.prey.set([2.4, 2.3, 1]); for (let i = 0; i < 45; i++) m.update(body); }
  if (hungry.state !== CrabMind.S.STALK || full.state !== CrabMind.S.WATCH) throw Error('Hunger did not change pursuit');
  // Same off-axis stance through starts, changes of direction and stops, even after losing interest.
  const walker = make(); walker.t = 1; walker.x = body.x; walker.y = body.y;
  walker.cmd.heading = -0.85; walker.set(CrabMind.S.STEPBACK);
  for (let i = 0; i < 8; i++) {
    const a = i * Math.PI / 4;
    walker.goTo(body.x + 0.2 * Math.cos(a), body.y + 0.2 * Math.sin(a), 0.25, false);
    walker.plan(body);
    if (walker.cmd.heading !== -0.85) throw Error('Travel steered the shell');
    walker.moving = false; walker.plan(body);
    if (walker.cmd.heading !== -0.85) throw Error('A stop reset the shell');
  }
  walker.focus = CrabMind.E.PTR; walker.lookA = 0.7; walker.fix = 1; walker.plan(body);
  const turned = walker.cmd.heading;
  if (turned <= -0.85) throw Error('Sustained attention did not turn the shell');
  walker.focus = -1; walker.plan(body);
  if (walker.cmd.heading !== turned) throw Error('Losing interest reset the shell');
  const search = make();
  search.x = 2; search.y = search.reach; search.lastPatch = 1.8; search.appetite = 0.8;
  search.set(CrabMind.S.FORAGE); search.patch();
  const goal = search.gx, speed = search.spd;
  if (goal <= search.x) throw Error('Backtracked to searched sand');
  search.edge = 1.6;
  for (let i = 0; i < 240; i++) search.step();
  if (search.gx !== goal) throw Error('Changed feeding patch mid-stride');
  search.appetite = 0.4; search.patch();
  if (search.spd >= speed) throw Error('Cautious approach did not slow');
  search.surf = 1; search.step();
  if (search.moving || search.state !== CrabMind.S.REST) throw Error('Kept approaching a risky patch');
  // The same sand drive can pick a genuinely new target. A brief look or
  // switching the leading feet should never pivot the shell.
  const scout = make();
  scout.t = 1; scout.appetite = 0.6; scout.x = 2; scout.y = scout.reach + 0.16; scout.focus = CrabMind.E.SAND;
  scout.set(CrabMind.S.FORAGE); scout.cmd.heading = body.h;
  for (const side of [-1, 1]) {
    scout.lastPatch = scout.x - side * 0.2;
    const start = scout.cmd.heading;
    scout.patch(); scout.plan(body);
    if (scout.cmd.heading !== start) throw Error('Turned before looking at sand');
    scout.fix = 0.5; scout.plan(body);
    const aimed = scout.cmd.heading;
    // The nearer side now points at the patch. The shell turns opposite the gaze.
    if (Math.abs(aimed - body.h) > Math.PI / 2 || (aimed - body.h) * side >= 0 ||
        Math.abs(Math.cos(aimed - scout.patchA)) > 1e-6) throw Error('Patch was not aligned to the nearer side');
    scout.moving = false; scout.plan(body);
    if (scout.cmd.heading !== aimed) throw Error('Lost the patch stance when braking');
  }
  // Straight ahead and behind both need a quarter turn. Exercise the actual
  // spring and legs, not just the requested heading.
  for (const sign of [-1, 1]) {
    const crab = new L.crab.constructor(2, 2, body.h), m = make();
    m.set(CrabMind.S.FORAGE); m.focus = CrabMind.E.SAND;
    m.appetite = 0.6; m.patchA = m.lookA = sign * Math.PI / 2; m.cmd.heading = body.h;
    m.goTo(2, 2 + sign * 0.32, 0.2, false);
    let peak = 0, arc = 0;
    for (let i = 0; i < 360; i++) {
      const h = crab.h;
      m.t = m.fix = (i + 1) / 60; m.x = crab.x; m.y = crab.y;
      m.plan(crab); crab.update(m.cmd, m);
      const turn = Math.abs(Math.atan2(Math.sin(crab.h - h), Math.cos(crab.h - h)));
      arc += turn; peak = Math.max(peak, turn * 60);
      if (i < 23 && (arc > 1e-6 || crab.y !== 2)) throw Error('Moved on a brief look');
    }
    if (Math.abs(arc - Math.PI / 2) > 0.03 || peak > 1.2 || Math.hypot(crab.x - m.gx, crab.y - m.gy) > 0.025)
      throw Error('Quarter turn or sideways arrival failed ' + [arc, peak, crab.x, crab.y]);
  }
  // Same seed and appetite, with only the nearby wet margin mirrored.
  const goals = [];
  for (const side of [-1, 1]) {
    const m = make(), water = new Float32Array(8 * 8 * 4);
    water[4 * (2 * 8 + (side < 0 ? 1 : 6))] = 0.002;
    m.x = 2; m.y = 2.6; m.appetite = 0.7;
    m.sense(water, 8, 1.6, 2.2, 0.1, 0.1, m.x, m.y);
    m.patch();
    if ((m.gx - m.x) * side <= 0) throw Error('Ignored the nearby wet margin');
    goals.push([m.gx, m.gy]);
  }
  if (Math.abs(goals[0][0] + goals[1][0] - 4) > 1e-6 || goals[0][1] !== goals[1][1])
    throw Error('Mirrored water gave different approach distances');
  const hit = make(); body.push = 3; hit.update(body);
  if (hit.state !== CrabMind.S.TUMBLE || hit.caution !== 1) throw Error('Lost grip without a tumble');
  return { dry: dry.name, wet: wet.name, hungry: hungry.name, full: full.name, hit: hit.name, quiet: quiet.startles };
};

// Exercise the actual leg acceleration and drift in the path with no water or gaze changes.
// Include straight ahead and behind at each shell angle. Every destination must be reachable.
T.travelChecks = function () {
  let reached = 0, longest = 0;
  for (const fps of [15, 30, 60]) for (const h of [0, -Math.PI / 2, 0.72]) for (let i = 0; i < 24; i++) {
    const a = h + i * Math.PI / 12, body = new L.crab.constructor(2, 2, h);
    const m = new CrabMind(7, 2, 3, 2.75, [1, 3, 1, 2.69], fps, 1 / 60);
    m.set(CrabMind.S.STEPBACK);
    m.goTo(2 + 0.32 * Math.cos(a), 2 + 0.32 * Math.sin(a), m.top(), true);
    let shuffle = 0;
    for (let j = 0; j < 600 && m.moving; j++) {
      const x = body.x, y = body.y;
      m.t += m.dt; m.x = x; m.y = y; m.plan(body); body.update(m.cmd, m);
      const dx = body.x - x, dy = body.y - y, ds = Math.hypot(dx, dy);
      if (Math.cos(body.h - h) < 0.999999) throw Error('Travel rotated the shell');
      if (Math.abs(dx * Math.cos(h) + dy * Math.sin(h)) > ds * Math.SQRT1_2) {
        shuffle += ds; longest = Math.max(longest, shuffle);
        if (ds / m.dt > 0.060001 || shuffle > 0.030001) throw Error('Long or fast forward/back step');
      } else shuffle = 0;
    }
    if (m.moving || !(Math.hypot(m.gx - body.x, m.gy - body.y) < 0.025)) throw Error('Unreached goal ' + i + ' at ' + fps);
    reached++;
  }
  return { reached, longest };
};

// ─── The scripted pointer: passes across the beach, placed from where the crab is when each starts ──────────────
// far and slow: along the shore 55 cm seaward of the crab at 0.12 m/s; near and fast: 7 cm in front of it at 1 m/s.
T.PASSES = () => [{ t: 28, kind: 'far' }, { t: 74, kind: 'near' }];
const pass = { on: false, x0: 0, y0: 0, x1: 0, y1: 0, t0: 0, dur: 0 };
function passStart(p, t) {
  const c = L.crab, dir = c.x < 2.5 ? 1 : -1;
  if (p.kind === 'far') Object.assign(pass, { x0: c.x - dir * 0.55, y0: c.y - 0.55, x1: c.x + dir * 0.55, y1: c.y - 0.5, dur: 9 });
  else if (p.kind === 'near') Object.assign(pass, { x0: c.x - dir * 0.6, y0: c.y - 0.09, x1: c.x + dir * 0.6, y1: c.y - 0.05, dur: 1.2 });
  else Object.assign(pass, p.path);
  pass.t0 = t; pass.on = true; pass.kind = p.kind;
}
function cursorStep(t, passes) {            // t: seconds into the run
  if (passes) for (const p of passes) if (!p.done && t >= p.t) { p.done = true; passStart(p, S.clipT); }
  if (!pass.on) { if (!KP.keys) L.PTR.on = false; return; }   // (a keyframed pointer, beach2s, runs itself)
  const u = (S.clipT - pass.t0) / pass.dur;
  if (u > 1 + (pass.hold || 0) / pass.dur) { pass.on = false; L.PTR.on = false; return; }
  const e = pass.kind === 'far' ? Math.min(1, u) : smooth(0, 1, Math.min(1, u));
  L.pointerAt(pass.x0 + (pass.x1 - pass.x0) * e, pass.y0 + (pass.y1 - pass.y0) * e, true);
}
T.cursorPath = (path) => { L.PTR.scripted = true; passStart({ kind: 'path', path }, L.S.clipT); };

// ─── Drawing the pointer into the frame (the system cursor in the app) ──────────────────────────────────────────
const comp = document.createElement('canvas');
function arrow(ctx, x, y, s) {
  ctx.save(); ctx.translate(x, y); ctx.scale(s, s);
  ctx.beginPath(); ctx.moveTo(0, 0); ctx.lineTo(0, 17); ctx.lineTo(4.2, 13.2); ctx.lineTo(7, 19.5); ctx.lineTo(9.6, 18.4); ctx.lineTo(6.9, 12.3); ctx.lineTo(12.2, 12.2); ctx.closePath();
  ctx.fillStyle = '#fff'; ctx.strokeStyle = '#000'; ctx.lineWidth = 1.2; ctx.lineJoin = 'round'; ctx.fill(); ctx.stroke(); ctx.restore();
}
function composite() {
  const cv = S.canvas; comp.width = cv.width; comp.height = cv.height;
  const ctx = comp.getContext('2d'); ctx.drawImage(cv, 0, 0);
  if (T.marker) { const k = cv.width / S.SCR.w, x = (T.marker[0] - S.VIEW.x) * S.PT_PER_M * k, y = (T.marker[1] - S.VIEW.y) * S.PT_PER_M * k;
    ctx.beginPath(); ctx.arc(x, y, (L.LEG_POST * S.PT_PER_M + 7) * k, 0, 2 * Math.PI); ctx.strokeStyle = 'rgba(255,80,200,0.85)'; ctx.lineWidth = 1.5 * k; ctx.stroke(); }
  if (L.PTR.on) { const k = cv.width / S.SCR.w; arrow(ctx, (L.PTR.x - S.VIEW.x) * S.PT_PER_M * k, (L.PTR.y - S.VIEW.y) * S.PT_PER_M * k, k); }
  return comp;
}
const post = async (cv, q) => { const b = await new Promise(r => cv.toBlob(r, 'image/png')); await fetch('/frame?' + q, { method: 'POST', body: b }); return b.size; };
const save = (name, text) => fetch('/save?name=' + encodeURIComponent(name), { method: 'POST', body: text });

function rhythm(track) {
  // Quarter-second samples. Ignore drift below 4 cm/s and require 6 cm of travel to reverse.
  let dir = 0, extreme = track[0][1], reversals = 0, still = 0, revisits = 0;
  const pauses = [], headings = new Set(), cells = new Set();
  for (let i = 1; i < track.length; i++) {
    const [, x, y] = track[i], dx = x - track[i - 1][1], dy = y - track[i - 1][2];
    if (Math.abs(x - extreme) >= 0.06 && (x - extreme) * dir <= 0) {
      if (dir) reversals++;
      dir = Math.sign(x - extreme);
    }
    if ((x - extreme) * dir > 0) extreme = x;
    if (Math.hypot(dx, dy) < 0.01) { still += 0.25; continue; }
    if (still >= 0.5) {
      pauses.push(still);
      // Has it returned to a previous location after moving at least 20 cm away?
      const [, px, py] = track[i - 1];
      let away = false;
      for (let j = i - 2; j >= 0; j--) {
        const d = Math.hypot(px - track[j][1], py - track[j][2]);
        if (d > 0.2) away = true;
        if (away && d < 0.06) { revisits++; break; }
      }
    }
    still = 0;
    headings.add((Math.round(Math.atan2(dy, dx) * 12 / Math.PI) + 24) % 24);
    cells.add(Math.floor(x * 10) + ',' + Math.floor(y * 10));
  }
  pauses.sort((a, b) => a - b);
  const mid = pauses.length >> 1;
  const medianPause = pauses.length ? (pauses[mid] + pauses[(pauses.length - 1) >> 1]) / 2 : 0;
  return { reversals, medianPause, headings: headings.size, cells: cells.size, revisits, pauses: pauses.length };
}

// ─── A run: n seconds of life, optionally encoded, with a log ───────────────────────────────────────────────────
// Logged: every state change with its time and place, startles and scares per minute, the drawn speed (p50, p99,
// max over sim frames, and over the frames drawn at the page's fps), nerves.
// encFrom, encSecs: record only that part of the run (an excerpt of the same unscripted run).
T.run = async function ({ secs, enc, log, passes, every = 1, tick = null, encFrom = 0, encSecs = 1e9 }) {
  S.paused = true; L.PTR.scripted = true;
  const M = L.mind, C = L.crab, fps = L.FPS, n = Math.round(60 / fps), F = Math.round(secs * 60);
  const states = [], speeds = [], drawnFps = [], t0 = S.clipT;
  let px = C.x + C.dx + C.lx, py = C.y + C.dy + C.ly;
  M.onState = (st, t) => states.push([+(S.clipT - t0).toFixed(2), M.name, +M.x.toFixed(3), +M.y.toFixed(3), +M.nerve.toFixed(2)]);
  const s0 = M.startles, c0 = M.scares, b0 = M.braces, m0 = M.meals, time = {}, cat = {}, hunger = [], balls = [], track = [];
  // Directed departures: first stride in each bout after a pause. Backing away faces the
  // stimulus, not the direction of travel. Measure the previous fixation, not the new command.
  const E = CrabMind.E, ST = CrabMind.S, looks = [], causes = [], contacts = [];
  let stopped = 60, near = 0, bottom = 0, prevFocus = -1, prevFix = 0, prevWet = false;
  // A stop begins at the former heading switch. Count new steering commands separately
  // from the spring finishing a turn that began while moving. Use actual shell angles for speed.
  const opening = {};
  const turns = { stops: 0, redirects: 0, stopResets: 0, peakDegPerSec: 0 };
  const degrees = d => Math.abs(Math.atan2(Math.sin(d), Math.cos(d))) * 180 / Math.PI;
  let walking = false, held = false, patchChanged = false;
  // Integrate the body's own velocity after acceleration, sway in the path and the step surge.
  // Keep external push separate. Angles are from either sideways axis (0 to 90 degrees).
  const travel = { side: 0, diagonal: 0, axial: 0, longestAxial: 0, peakAxial: 0, drift: 0, tumble: 0 };
  // Unsigned angle from the shore (0 parallel to 90 perpendicular). Weight the
  // shell by visible time and the path by leg distance, excluding water push.
  const shell = [], path = [];
  function spread(samples) {
    const total = samples.reduce((sum, v) => sum + v[1], 0);
    samples.sort((a, b) => a[0] - b[0]);
    function percentile(p) {
      let left = p * total;
      for (const [angle, weight] of samples) if ((left -= weight) <= 0) return +angle.toFixed(1);
      return null;
    }
    const flat = samples.reduce((sum, [angle, w]) => angle <= 10 ? sum + w : sum, 0);
    return { p10: percentile(0.1), median: percentile(0.5), p90: percentile(0.9), flat: total ? +(flat / total).toFixed(3) : null };
  }
  let axial = 0, slipAngle = 0;
  const wash = { count: 0, maxTurn: 0, drift: 0, peakAtPlant: 0 };
  let wetStill = 0, wetStillFlow = 0, inWater = 0, inWaterPosts = 0;
  if (enc) await fetch(`/enc?name=${enc}&fps=${60 / every}`, { method: 'POST' });
  for (let f = 0; f < F; f++) {
    if (tick) tick(S.clipT - t0);
    cursorStep(S.clipT - t0, passes);
    const gx = M.gx, gy = M.gy;
    const before = M.startles, h = C.h, surge = C.surge, requested = M.cmd.heading;
    S.stepFrame(); speeds.push(C.drawn);
    if (!Number.isFinite(C.x + C.y + C.h + C.drawn + M.lookA)) throw Error('Invalid pose at frame ' + f);
    turns.peakDegPerSec = Math.max(turns.peakDegPerSec, degrees(C.h - h) * 60);
    if (M.state === ST.FORAGE && !opening.patch) opening.patch = [M.gx, M.gy, M.t];
    if (opening.patch && opening.turn === undefined && degrees(M.cmd.heading - requested) > 0.01 && !M.cmd.tumble)
      opening.turn = [M.t, Math.atan2(Math.sin(M.cmd.heading - h), Math.cos(M.cmd.heading - h)) * 180 / Math.PI, M.focus];
    const speed = Math.hypot(C.vx, C.vy) * surge, ds = speed / 60;
    if (C.y <= M.edge0) {
      shell.push([degrees(Math.asin(Math.cos(C.h))), 1]);
      if (ds > 0 && !M.cmd.tumble) path.push([degrees(Math.atan2(Math.abs(C.vy), Math.abs(C.vx))), ds]);
    }
    travel.drift += Math.hypot(C.pvx, C.pvy) / 60;
    const fore = Math.abs(C.vx * Math.cos(C.h) + C.vy * Math.sin(C.h)) * surge;
    if (M.cmd.tumble) {
      if (M.cmd.slip === 0) { wash.count++; slipAngle = 0; }
      slipAngle += degrees(C.h - h);
      wash.maxTurn = Math.max(wash.maxTurn, slipAngle);
      wash.drift += Math.hypot(C.pvx, C.pvy) / 60;
      travel.tumble += ds;
    }
    else if (fore > speed * Math.SQRT1_2) {
      travel.axial += ds; axial += ds;
      travel.longestAxial = Math.max(travel.longestAxial, axial);
      travel.peakAxial = Math.max(travel.peakAxial, speed);
    } else if (fore > speed * Math.sin(Math.PI / 12)) travel.diagonal += ds;
    else travel.side += ds;
    if (M.cmd.tumble || fore <= speed * Math.SQRT1_2) axial = 0;
    if (M.cmd.braced) wash.peakAtPlant = Math.max(wash.peakAtPlant, Math.hypot(C.pvx, C.pvy));
    const stride = Math.hypot(M.cmd.vx, M.cmd.vy) > 0.05;
    if (walking && !stride) { turns.stops++; held = true; }
    // Keep the original same-drive count, and distinguish a new sand target
    // selected during a pause from a reset with the same attention target.
    if (stride || M.focus !== prevFocus) held = false;
    if (held && M.focus === E.SAND && (gx !== M.gx || gy !== M.gy)) patchChanged = true;
    if (!held || (walking && !stride)) patchChanged = false;
    if (degrees(M.cmd.heading - requested) > 0.01 && !M.cmd.tumble) {
      turns.redirects++;
      turns.largestRequest = Math.max(turns.largestRequest || 0, degrees(M.cmd.heading - h));
      if (held) {
        turns.stopResets++;
        if (patchChanged) turns.newPatchTurns = (turns.newPatchTurns || 0) + 1;
      }
    }
    walking = stride;
    if (M.startles > before) causes.push([+(f / 60).toFixed(2), Object.keys(E)[M.cause]]);
    if (M.cur.on && Math.hypot(C.x - M.cur.x, C.y - M.cur.y) <= 0.3) near++;
    if (C.y >= M.edge0 - 0.2 && C.y <= M.edge0) bottom++;
    if (M.wasWet && !prevWet) contacts.push([+(f / 60).toFixed(2), +M.caution.toFixed(3)]);
    prevWet = M.wasWet;
    if (Math.hypot(M.cmd.vx, M.cmd.vy) < 0.02) stopped++;
    else {
      if (stopped >= 6) {
        const st = M.state;
        const target = st === ST.FORAGE ? E.SAND : st === ST.CURIOUS ? E.PTR :
          st === ST.STALK || st === ST.POUNCE ? E.FLEA + M.tgt :
          st === ST.FLEE || st === ST.STEPBACK ? (M.cause === E.PTR ? E.PTR : E.WAVE) : -1;
        looks.push([+(f / 60).toFixed(2), M.name, target < 0 ? null :
          prevFocus === target ? +Math.min(stopped / 60, prevFix).toFixed(3) : 0]);
      }
      stopped = 0;
    }
    prevFocus = M.focus; prevFix = M.fix;
    const nm = M.name; time[nm] = (time[nm] || 0) + 1 / 60;
    const k = CrabMind.category(M); cat[k] = (cat[k] || 0) + 1 / 60;
    if (f % 60 === 0) hunger.push(+M.hunger.toFixed(2));
    if (f % 15 === 0) track.push([+(S.clipT - t0).toFixed(2), +(C.x + C.dx + C.lx).toFixed(3), +(C.y + C.dy + C.ly).toFixed(3), +C.dug.toFixed(2)]);
    if (M.cmd.ball) balls.push(+(S.clipT - t0).toFixed(2));
    // Standing still in water (not dug in): the water must flow round its legs (posts on, in the box).
    if (M.wet > 0.0008 && C.dug < 0.5) { inWater++; const B = S.hook.legB; let on = 0; for (let n = 0; n < 8; n++) if (B[n * 4 + 1] > 0.05) on++; if (on >= 4) inWaterPosts++; }
    if (M.wet > 0.0008 && C.speed < 0.01 && C.dug < 0.5) { wetStill++; const B = S.hook.legB; let on = 0; for (let n = 0; n < 8; n++) if (B[n * 4 + 1] > 0.05) on++; if (on >= 4 && S.hook.legBox[2] > S.hook.legBox[0]) wetStillFlow++; }
    if ((f + 1) % n === 0) {
      const x = C.x + C.dx + C.lx, y = C.y + C.dy + C.ly; drawnFps.push(Math.hypot(x - px, y - py) * fps); px = x; py = y;
    }
    if (enc && f % every === 0 && f >= encFrom * 60 && f < (encFrom + encSecs) * 60) { S.render(); await post(composite(), `enc=${enc}`); }
  }
  if (enc) await fetch(`/enc?name=${enc}&end=1`, { method: 'POST' });
  const q = (a, p) => { const s = a.slice().sort((x, y) => x - y); return +s[Math.min(s.length - 1, Math.floor(p * s.length))].toFixed(3); };
  const out = { seed: L.SEED, fps, secs, states, opening, shell: spread(shell), path: spread(path), rhythm: rhythm(track), turns, travel, wash, looks, causes, contacts,
    nearPointer: +(near / F).toFixed(3), bottomStrip: +(bottom / F).toFixed(3), startles: M.startles - s0, scares: M.scares - c0,
    startlesPerMin: +((M.startles - s0) / secs * 60).toFixed(1), scaresPerMin: +((M.scares - c0) / secs * 60).toFixed(2),
    drawnSpeed: { p50: q(speeds, 0.5), p99: q(speeds, 0.99), max: q(speeds, 1) }, drawnSpeedPerFrame: { p99: q(drawnFps, 0.99), max: q(drawnFps, 1) },
    cellsPerFrameMax: +(q(drawnFps, 1) / fps / (S.CELL_W / S.PT_PER_M)).toFixed(2),
    // Time per state (s), and the shares the brief asks for (CrabMind.category): hang out (resting in view, not full),
    // chill (resting, grooming or strolling while full), feed (feeding and its steps back from the water), dug in
    // (sitting, hiding or braced), home (going home or away off screen), busy (strolls and grooming while hungry),
    // reactions (startles, freezes, flight, threat, tumbles).
    timeIn: Object.fromEntries(Object.entries(time).map(([k, v]) => [k, +v.toFixed(1)])),
    share: Object.fromEntries(['hang out', 'chill', 'feed', 'dug in', 'home', 'busy', 'reaction', 'hunt', 'watch', 'curious'].map(k => [k, +((cat[k] || 0) / secs).toFixed(3)])),
    inView: +(1 - (time['away'] || 0) / secs).toFixed(3),
    meals: M.meals - m0, braces: M.braces - b0, sandBalls: balls.length, hungerEverySecond: hunger,
    stillInWater: { frames: wetStill, withPosts: wetStillFlow }, inWater: { frames: inWater, withPosts: inWaterPosts }, track };
  if (log) await save(`clips/${log}.log.json`, JSON.stringify(out, null, 1));
  M.onState = null;
  return out;
};

// ─── Scenes: the rare reactions, each set up the same way every time ────────────────────────────────────────────
// Each starts from a fresh load (the seed's own sim), runs the sim to a moment, puts the crab somewhere in a state,
// and records a few seconds.
function stepTo(t) { S.paused = true; while (S.clipT < t - 1e-6) S.stepFrame(); }
function put(x, y, h, state, nerve) {
  const M = L.mind; L.crab.place(x, y, h); L.crab.dug = state === CrabMind.S.DUGIN ? 1 : 0; M.x = x; M.y = y; M.set(state); M.nerve = nerve; M.moving = false;
  M.cmd.heading = h; M.facing = -1; M.fix = 0; M.focus = -1;
  M.refr.fill(-99); M.t = Math.max(M.t, 0);
}
// beach2k: the crab sitting still in its hang-out state, x pt from the screen's left and up pt from its bottom (the
// same place on screen whatever the camera), facing the sea. Its rest goes on (eyes turning, settling lower, a wipe,
// leg shuffles), but nothing sets it off and it never picks another task: no walking. Clips only.
T.hangOut = function (xPt = 855, upPt = 150) {
  const M = L.mind, REST = CrabMind.S.REST;
  const x = S.VIEW.x + xPt / S.PT_PER_M, y = S.VIEW.y + (S.SCR.h - upPt) / S.PT_PER_M;
  put(x, y, -Math.PI / 2, REST, 0.2);
  M.event = () => false; M.shore = M.attend = M.step = () => {};
  return { x: +x.toFixed(3), y: +y.toFixed(3), mUpBeach: +(y - S.Y_SHORE).toFixed(3), state: M.name };
};
// When the water first reaches (x, y) (deeper than 2 mm, running up faster than vmin) within 30 s after time t.
function waterAt(x, y, t, depth = 0.002, vmin = 0.05) {
  stepTo(t);
  for (let f = 0; f < 60 * 30; f++) { S.stepFrame(); const p = S.probe(x, y); if (p.h > depth && p.v > vmin) return { t: S.clipT, h: p.h, v: p.v }; }
  return null;
}
T.waterAt = waterAt;
// beach2m stage 2: the life for the new frame, each scene 10 to 20 s. Each puts the crab somewhere in a state and lets
// its mind run (a scene's tick only starts a thing at a moment: the dig, the pointer); the rest is its own doing.
const DUG = CrabMind.DUG, ST = CrabMind.S, UPH = -Math.PI / 2;
T.SCENES = {
  // Digging in and heaving out: hanging out on the strip, it digs in to sit a while (eyes up), then heaves out.
  'dig': { secs: 14, go() { stepTo(20); put(2.35, L.HOME.edge - 0.14, UPH, ST.REST, 0.15); L.mind.timer = 99; },
    tick(t) { const M = L.mind; if (t >= 1.5 && !this.done) { this.done = true; M.digIn(DUG.SIT); M.timer = 6; } } },
  // Feeding through two waves: hungry, it waits on the strip for a drain, runs down to pick behind the water, and
  // gets back (or digs in and braces) as each run-up comes. Set from the moment a run-up reaches its feeding spot.
  'feed': { secs: 18, async setup() {
      const w = waterAt(2.45, 2.25, 14, 0.003, 0.1); if (!w) return null;
      while (S.probe(2.45, 2.25).h > 0.0005 || S.probe(2.45, 2.42).h > 0.0005) S.stepFrame();   // drained
      return { t: S.clipT, came: w.t }; },
    go(w) { stepTo(w.t); put(2.45, L.HOME.edge - 0.13, UPH, ST.REST, 0.1); const M = L.mind; M.hunger = 1; M.full = 0; M.food = 0; M.task = ST.FORAGE; M.timer = 0.6; M.reach = 2.3; } },
  // Caught and tumbled: picking low down as a thick, fast run-up comes (2 cm deep at 0.4 m/s, several times its
  // grip): spun round and slid down, then it rights itself and runs up.
  'tumble': { secs: 10, async setup() { return waterAt(2.9, 1.95, 20, 0.02, 0.4); },
    go(w) { stepTo(w.t - 0.25); put(2.9, 1.95, UPH, ST.FORAGE, 0.3); const M = L.mind; M.hunger = 1; M.food = 0; M.task = ST.FORAGE; M.pickOn = 1; M.timer = 30; } },
  // beach2o: walking and feeding, a run-up reaching it. Hungry on the strip at 24 s (after the first big run-up has
  // drained), it forages down the wet sand (reach 2.2) for about 10 s; the big run-up at about 35.5 s washes over it
  // and it steps back through the water, then forages again. No dig in. Seed 7 (the page's default), 15 s.
  'wave': { secs: 15, at: 24, go() { stepTo(this.at); put(2.45, L.HOME.edge - 0.13, UPH, ST.REST, 0.1); const M = L.mind;
    M.hunger = 1; M.full = 0; M.food = 0; M.task = ST.FORAGE; M.timer = 0.3; M.reach = 2.2; } },
  // Chilling after a feed: one pick short of full on the wet sand; it eats, goes up onto the strip and chills.
  'chill': { secs: 20, at: 52, go() { stepTo(this.at); put(2.3, 2.38, UPH, ST.FORAGE, 0.1); const M = L.mind; M.hunger = 0.9; M.task = ST.FORAGE; M.timer = 30; },
    tick(t) { if (t >= 1.2 && !this.done) { this.done = true; L.mind.fed(); } } },   // the last pick: full
  // The pointer: hanging out, a slow pass across the beach in front of it (the eyes follow), then the pointer rushes
  // in at about 1 m/s to just short of it and stays.
  'pointer': { secs: 16, go() { stepTo(30); put(2.2, L.HOME.edge - 0.14, UPH, ST.REST, 0.2); L.mind.timer = 99; },
    tick(t) { const c = L.crab;
      if (t >= 0.5 && !this.a) { this.a = true; T.cursorPath({ x0: c.x - 0.7, y0: c.y - 0.45, x1: c.x + 0.7, y1: c.y - 0.4, dur: 6 }); }
      if (t >= 8 && !this.b) { this.b = true; T.cursorPath({ x0: c.x + 0.6, y0: c.y - 0.3, x1: c.x + 0.09, y1: c.y - 0.06, dur: 0.6, hold: 6 }); } } },
};
// ─── beach2q: the gestures (the page's 4d), each a seeded scene: a click drops a sand flea, the pointer held still ──
// The pointer is drawn into the frame as the system cursor: it glides in, clicks (the flea drops where it is), and
// glides off. Everything after the click is the crab's and the flea's own doing; a scene only sets the start (where
// the crab is, how hungry, how calm) and, for the burrow, how long the flea waits (named where it does).
function clickAt(x, y, from, dur = 1.3) {      // the pointer glides to (x, y) from `from` (dx, dy) over dur s, clicks, glides off
  L.PTR.scripted = true;
  T.cursorPath({ x0: x + from[0], y0: y + from[1], x1: x, y1: y, dur, hold: 0.25 });
  return { x, y, from, t: S.clipT + dur };
}
function clickTick(c, t0) {                    // called each frame: the drop at the click, then off the way it came
  if (!c.dropped && S.clipT >= c.t) { c.dropped = true; c.k = L.dropFlea(c.x, c.y); c.at = S.clipT - t0; }
  if (c.dropped && !c.off && S.clipT >= c.t + 0.25) { c.off = true; T.cursorPath({ x0: c.x, y0: c.y, x1: c.x + c.from[0] * 1.4, y1: c.y + c.from[1] * 1.4, dur: 1.8 }); }
}
// (The water it felt where it was before is forgotten, and no big scare is due for 10 s: each starts calm.)
// A scene may roll the crab's dice from another seed (the water stays the seed's): the outcome it shows (a miss).
function reseed(k) { if (!k) return; let a = (k * 7919 + 17) >>> 0; L.mind.next = () => { a = (a + 0x6D2B79F5) >>> 0; let t = a; t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return (t ^ (t >>> 14)) >>> 1; }; }
const crabAt = (x, y, st, hunger, nerve) => { put(x, y, UPH, st, nerve); const M = L.mind; M.hunger = hunger; M.full = hunger < 0.35 ? 1 : 0; M.food = 0; M.timer = 20; M.task = -1;
  const u = M.update; M.update = () => {}; M.cmd.vx = M.cmd.vy = 0; for (let k = 0; k < 3; k++) S.stepFrame(); M.update = u;   // (a fresh read where it is now)
  M.arriveN = 0; };
T.GESTURES = {
  // A flea on the dry strip, the crab hungry: it spots it, stalks, pounces, eats.
  catch: { secs: 16, at: 26, go() { stepTo(this.at); crabAt(2.3, L.HOME.edge - 0.17, ST.REST, 0.9, 0.1); this.c = clickAt(2.8, L.HOME.edge - 0.3, [0.45, -0.35]); } },
  // One that gets away: the crab misses, the flea hops off; left alone it burrows (here after 5 s, not 30 to 60,
  // so it fits in the clip).
  escape: { secs: 18, at: 26, go() { const q = new URLSearchParams(location.search), ex = +(q.get('ex') || 2.75), eh = +(q.get('eh') || 0.5);
    stepTo(this.at); crabAt(2.3, L.HOME.edge - 0.17, ST.REST, eh, 0.1); reseed(+(q.get('dice') || this.dice)); this.c = clickAt(ex, L.HOME.edge - 0.36, [0.45, -0.35]); }, dice: 18,
    after(k) { const f = L.fleas.f[k]; f.aloneAt = 5; } },
  // One in the sea: the ring of glow, tumbled with the swash until it strands, then it hops again.
  sea: { secs: 16, at: 34.2, go() { stepTo(this.at); crabAt(2.2, L.HOME.edge - 0.17, ST.REST, 0.2, 0.1); this.c = clickAt(2.9, 2.0, [0.4, -0.3]); } },
  // Dropped right beside it: a flinch first, then (hungry) after it.
  beside: { secs: 14, at: 26, go() { stepTo(this.at); crabAt(2.4, L.HOME.edge - 0.17, ST.REST, 0.9, 0.1); this.c = clickAt(2.4 + 0.16, L.HOME.edge - 0.24, [0.45, -0.35]); } },
  // A full crab: it watches it, eyes and body turned to it, and only sometimes goes after it.
  full: { secs: 16, at: 26, go() { stepTo(this.at); crabAt(2.3, L.HOME.edge - 0.17, ST.REST, 0.1, 0.1); this.c = clickAt(2.78, L.HOME.edge - 0.3, [0.45, -0.35]); } },
};
// ─── beach2s stop 1: the pointer in the drives (the page's 4e) ──────────────────────────────────────────────────
// Each a seeded scene: the crab hanging out on the strip, calm, never having met the pointer; the pointer scripted as
// keyframes [t (s from the start), x, y (m from the crab's start), linear?] (eased into each key unless the key says
// linear) and drawn as the system cursor. Everything the crab does is its drives' doing. A scene's tick may add keys
// when the crab has done something (`after`: when it has sat still by the pointer that long).
const KP = { keys: null, x: 0, y: 0, t0: 0 };
function keysStep() {
  const K = KP.keys, t = S.clipT - KP.t0;
  if (!K || t < K[0][0]) { L.PTR.on = false; return; }
  let i = 0; while (i < K.length - 1 && t >= K[i + 1][0]) i++;
  const a = K[i], b = K[Math.min(i + 1, K.length - 1)], u = b === a ? 0 : (t - a[0]) / (b[0] - a[0]), e = b[3] ? u : smooth(0, 1, u);
  L.pointerAt(KP.x + a[1] + (b[1] - a[1]) * e, KP.y + a[2] + (b[2] - a[2]) * e, true);
}
T.POINTER = {
  // Gentle, then still: the pointer comes in and drifts slowly over the sand, never quite still, then comes to rest.
  gentle: { secs: 20, keys: [[0.3, 0.85, -0.45], [3.3, 0.6, -0.12], [6.5, 0.38, -0.02, 1], [9.5, 0.12, -0.1, 1], [11, 0.05, -0.08]] },
  // Still: it glides in and stays.
  still: { secs: 18, keys: [[0.3, 0.85, -0.4], [3.3, 0.55, 0.02]] },
  // Still, a move, then still again: once the crab has sat by it 5 s, the pointer moves 12 cm (0.25 s) and stops.
  move: { secs: 21, keys: [[0.3, 0.85, -0.4], [3.3, 0.55, 0.02]], after: 5, then: [[0, 0, 0], [0.25, -0.05, -0.11]] },
  // A fast flick: once the crab has sat by it 2 s, the pointer swipes 50 cm past it in 0.3 s.
  flick: { secs: 12, keys: [[0.3, 0.85, -0.4], [3.3, 0.55, 0.02]], after: 2, then: [[0, 0, 0], [0.3, -0.5, 0.02]] },
};
T.pointer = async function (name, enc = null) {
  const g = T.POINTER[name], at = +(Q.get('at') || 30);   // (?seed=12: no run-up reaches the strip from 30 to 52 s)
  stepTo(at); crabAt(+(Q.get("cx") || 2.2), L.HOME.edge - +(Q.get("up") || 0.13), ST.REST, 0.2, 0.1); L.mind.timer = 30;
  const M = L.mind, t0 = S.clipT, drv = [];
  Object.assign(KP, { keys: g.keys.slice(), x: M.x, y: M.y, t0 }); L.PTR.scripted = true;
  let sat = 0, added = null, now = 0; const evs = [], EN = Object.keys(CrabMind.E);
  const ev = M.event, fr = M.fright;   // (logged only: which event or fright set something off, and when)
  M.event = function (e) { const r = ev.call(this, e); if (r) evs.push([+now.toFixed(2), EN[e]]); return r; };
  M.fright = function (p) { evs.push([+now.toFixed(2), 'fright', +p.toFixed(3)]); return fr.call(this, p); };
  const tick = t => { now = t;
    const C = L.crab, d = Math.hypot(C.x - L.PTR.x, C.y - L.PTR.y);
    sat = M.name === 'curious' && !M.moving ? sat + 1 / 60 : 0;
    if (g.after && added === null && sat > g.after) { added = t; const P = [L.PTR.x - KP.x, L.PTR.y - KP.y]; for (const k of g.then) KP.keys.push([t + k[0] + 1e-3, P[0] + k[1], P[1] + k[2], k[3]]); }
    keysStep();
    if (Math.round(t * 60) % 15 === 0) drv.push([+t.toFixed(2), M.name, L.PTR.on ? +d.toFixed(3) : null, +M.fear.toFixed(3), +M.curious.toFixed(3), +M.fam.toFixed(3), +M.gap.toFixed(3), +M.nerve.toFixed(2)]);
  };
  const o = await T.run({ secs: g.secs, enc, log: null, tick });
  KP.keys = null; L.PTR.on = false; M.event = ev; M.fright = fr; o.events = evs;
  o.pointerMovedAt = added; o.drives = { cols: ['t', 'state', 'distance m', 'fear', 'curious', 'familiar', 'balance m', 'nerve'], every: drv };
  if (enc) await save(`clips/${enc}.log.json`, JSON.stringify(o, null, 1));
  return o;
};
T.gesture = async function (name, enc = null) {
  const g = T.GESTURES[name]; g.go(); const t0 = S.clipT; g.dist = [];
  const tick = t => { if (g.c) { clickTick(g.c, t0); if (g.c.dropped && g.after && !g.afterDone) { g.afterDone = true; g.after(g.c.k); } } if (g.tick) g.tick(t); };
  const fleaLog = [];
  const o = await T.run({ secs: g.secs, enc, log: enc, tick: t => { tick(t); if ((Math.round(t * 60) % 15) === 0) { const f = L.fleas.f[g.c ? g.c.k ?? 0 : 0]; fleaLog.push([+t.toFixed(2), f.st, +f.x.toFixed(3), +f.y.toFixed(3)]); } } });
  o.click = g.c ? g.c.at : null; o.fleaLog = fleaLog;
  return o;
};
T.scene = async function (name, enc = 'crab2m-' + name) {
  const sc = T.SCENES[name];
  let w = null;
  if (sc.setup) { w = await sc.setup(); if (!w) return { name, error: 'no water' }; await save(`look/${name}.json`, JSON.stringify(w)); return { name, needsReload: true, w }; }
  sc.go(w);
  return T.run({ secs: sc.secs, enc, log: enc, tick: sc.tick ? t => sc.tick(t) : null });
};
// The water scenes need the water's time from one load and the clip from a fresh one (the sim only goes forward):
// crabTest.findWater(name) then, after a reload, crabTest.sceneAt(name, w).
T.findWater = async name => T.SCENES[name].setup();
T.sceneAt = async (name, w, enc = 'crab2m-' + name) => { const sc = T.SCENES[name]; sc.go(w); return T.run({ secs: sc.secs, enc, log: enc, tick: sc.tick ? t => sc.tick(t) : null }); };

// ─── Looking: crops round the crab at times from now ────────────────────────────────────────────────────────────
T.strip = async function (times, name, cols = 4, w = 470, h = 420) {
  S.paused = true;
  const k = S.canvas.width / S.SCR.w, cw = Math.round(w * k), chh = Math.round(h * k), lab = Math.round(18 * k), crops = [];
  const t0 = S.clipT;
  for (const t of times) {
    while (S.clipT - t0 < t - 1e-6) S.stepFrame();
    S.render(); const cv = composite(), C = L.crab;
    const x = Math.round((C.x - S.VIEW.x) * S.PT_PER_M * k - cw / 2), y = Math.round((C.y - S.VIEW.y) * S.PT_PER_M * k - chh / 2);
    const c = document.createElement('canvas'); c.width = cw; c.height = chh; c.getContext('2d').drawImage(cv, x, y, cw, chh, 0, 0, cw, chh);
    crops.push([t, c, L.mind.name]);
  }
  const s = document.createElement('canvas'), rows = Math.ceil(times.length / cols); s.width = cols * cw; s.height = rows * (chh + lab);
  const g = s.getContext('2d'); g.fillStyle = '#000'; g.fillRect(0, 0, s.width, s.height);
  crops.forEach(([t, c, st], i) => { const x = (i % cols) * cw, y = Math.floor(i / cols) * (chh + lab); g.fillStyle = '#888'; g.font = `${Math.round(12 * k)}px ui-monospace, monospace`; g.textBaseline = 'top'; g.fillText(t.toFixed(2) + ' s  ' + st, x + 4, y + 2); g.drawImage(c, x, y + lab); });
  return post(s, `dir=look&name=${name}.png`);
};
T.still = async name => { S.render(); return post(composite(), `dir=look&name=${name}.png`); };
// ─── beach2m stage 1: the crab dug in, the pit it heaves out of, prints on wet sand (stills) ────────────────────
// A puppet: the mind's choices replaced by a script, for stills only. fn(cmd, t) fills the command every frame.
T.puppet = function (fn) {
  const M = L.mind, cmd = M.cmd;
  M.update = function () { this.t += this.dt; cmd.freeze = 0; cmd.skid = 0; cmd.shuffle = -1; cmd.ball = 0; fn(cmd, this.t); };
};
const hold = (cmd, h) => { cmd.vx = cmd.vy = 0; cmd.heading = h; cmd.acc = 1.2; cmd.turnK = 55; cmd.stand = 0.42; cmd.eyes[0] = cmd.eyes[1] = 1; };
const walkTo = (cmd, x, y, h, v) => {
  const c = L.crab, dx = x - c.x, dy = y - c.y, d = Math.hypot(dx, dy);
  hold(cmd, h); if (d > 0.01) { const s = Math.min(v, d * 3); cmd.vx = dx / d * s; cmd.vy = dy / d * s; }
};
// Steps the sim n seconds and returns true at the end; frames is the frame count stepped.
const run = s => { const n = Math.round(s * 60); for (let k = 0; k < n; k++) S.stepFrame(); };
// The moments, each a full frame (look/<name>-<moment>.png) and where to crop it: x, y (metres) round the marks.
T.digStills = async function (name = 'dug', at = { x: 2.43, y: 2.5 }, walk = { x0: 2.0, x1: 2.4, y: 2.27 }) {
  S.paused = true;
  const M = L.mind, UPH = -Math.PI / 2, out = { view: S.VIEW, pt: S.PT_PER_M, k: S.canvas.width / S.SCR.w, shot: {} };
  const shot = async (m, x, y, extra) => { S.render(); await T.still(`${name}-${m}`);
    out.shot[m] = Object.assign({ t: +S.clipT.toFixed(2), x, y, crab: [+L.crab.x.toFixed(3), +L.crab.y.toFixed(3)], dug: +L.crab.dug.toFixed(2),
      marks: liveMarks(), water: S.probe(x, y).h }, extra || {}); };
  // 1. Dug in: on the strip, facing the sea; it settles a moment, digs in (about 1.2 s), and sits 3 s, eyes up.
  put(at.x, at.y, UPH, 0, 0.2);
  let phase = 0;
  T.puppet((cmd, t) => { hold(cmd, UPH); cmd.dug = phase >= 1 && phase < 2 ? 1 : 0; cmd.look[0] = 0.25 * Math.sin(t * 0.9); cmd.look[1] = 0.25 * Math.sin(t * 0.7 + 1);
    if (phase === 2) walkTo(cmd, at.x + 0.4, at.y + 0.02, UPH, 0.3); });
  run(1.5); phase = 1; run(1.4);
  await shot('digging', at.x, at.y);
  run(3); await shot('dug', at.x, at.y);
  // 2. The heave: out in a third of a second, then it scuttles sideways along the strip, a body and a half.
  phase = 2; run(0.35); await shot('heave', at.x, at.y);
  run(1.5); await shot('out', at.x, at.y);
  run(10); await shot('out-10s', at.x, at.y);
  // 3. Prints: it waits up on the strip by the column it will feed in while a run-up comes and drains (its window
  // sees the water, so it knows the sand there is wet), then runs down onto the wet sand and picks its way across.
  phase = 3; put((walk.x0 + walk.x1) / 2, walk.y + 0.16, UPH, 0, 0.2);   // its window (40 cm wide) spans the path
  T.puppet((cmd) => hold(cmd, UPH));
  let f = 0, came = -1;
  while (f++ < 60 * 40) { S.stepFrame(); const p = S.probe(walk.x0 + 0.15, walk.y); if (came < 0 && p.h > 0.003) came = S.clipT; if (came > 0 && S.clipT - came > 1.5 && p.h < 0.0003 && S.probe(walk.x0 + 0.45, walk.y).h < 0.0003) break; }
  out.runUp = { came: +came.toFixed(2), drained: +S.clipT.toFixed(2) };
  let leg = 0;
  T.puppet((cmd) => { if (leg === 0) { walkTo(cmd, walk.x0, walk.y, UPH, 0.3); if (Math.abs(L.crab.y - walk.y) < 0.02) leg = 1; }
    else if (leg === 1) { walkTo(cmd, walk.x1, walk.y + 0.03, UPH, 0.2); if (L.crab.x > walk.x1 - 0.02) leg = 2; }
    else walkTo(cmd, walk.x1 + 0.45, walk.y + 0.05, UPH, 0.2); });   // on past the sand it saw wet, so its legs clear the trail
  run(1); await shot('down', walk.x0, walk.y);
  while (leg < 2) run(0.1); run(2.2); await shot('prints', (walk.x0 + walk.x1) / 2, walk.y);
  // 4. Fading: everything it marked is gone within about 30 s.
  const t0 = S.clipT; let gone = -1;
  while (S.clipT - t0 < 40) { run(0.5); if (!liveMarks().n) { gone = +S.clipT.toFixed(1); break; } }
  out.allGoneAfterHeave = gone; out.marksAt40s = liveMarks();
  return out;
};
// ─── beach2n: the claws apart from the body (stills), and digging in without a pop (a measure) ─────────────────
// The crab on the dry strip, facing the sea, in three poses: at rest (claws tucked), alert (the threat stance, claws
// held out) and walking sideways (two moments of the step). Each a full frame (look/<name>-<pose>.png); returns where
// the crab is on the canvas (px), for the crops.
T.clawStills = async function (name = 'claws', at = { x: 2.4, y: null }) {
  S.paused = true;
  const UPH = -Math.PI / 2, y = at.y == null ? L.HOME.edge - 0.16 : at.y, k = S.canvas.width / S.SCR.w, out = {};
  const shot = async pose => { S.render(); await T.still(`${name}-${pose}`); const C = L.crab;
    out[pose] = [Math.round((C.x + C.dx + C.lx - S.VIEW.x) * S.PT_PER_M * k), Math.round((C.y + C.dy + C.ly - S.VIEW.y) * S.PT_PER_M * k)]; };
  put(at.x, y, UPH, 0, 0.2);
  let pose = 'rest';
  T.puppet((cmd) => { hold(cmd, UPH); cmd.threat = pose === 'alert' ? 1 : 0; cmd.carry = pose === 'alert' ? 1 : 0.06;
    if (pose === 'walk') { cmd.vx = 0.2; cmd.acc = 1.2; } });
  run(2.5); await shot('rest');
  pose = 'alert'; run(1.6); await shot('alert');
  pose = 'rest'; run(1.5); pose = 'walk'; run(1.2); await shot('walk'); run(0.13); await shot('walk2');
  return { k, at: out };
};
// beach2o: the same three poses over lit water, one run-up each. First load: crabTest.waterTimes() gives when three
// run-ups in a row reach the spot (the crab off at home); a fresh load: crabTest.waterStills(name, times). Each pose is
// set up on the spot ahead of its run-up and shot `lag` seconds after the water reaches it (the bright front just past).
T.waterTimes = function (x = 2.45, y = 2.25, t = 14, n = 3) {
  const out = [];
  for (let k = 0; k < n; k++) {
    const w = waterAt(x, y, t, 0.003, 0.1); if (!w) break; out.push(+w.t.toFixed(4));
    while (S.probe(x, y).h > 0.0005) S.stepFrame();   // drained
    t = S.clipT;
  }
  return out;
};
T.waterStills = async function (name, times, x = 2.45, y = 2.25, lag = 0.12) {
  S.paused = true;
  const UPH = -Math.PI / 2, k = S.canvas.width / S.SCR.w, out = {}, poses = ['rest', 'alert', 'walk'];
  let pose = 'rest';
  T.puppet((cmd) => { hold(cmd, UPH); cmd.threat = pose === 'alert' ? 1 : 0; cmd.carry = pose === 'alert' ? 1 : 0.06;
    if (pose === 'walk') { cmd.vx = 0.2; cmd.acc = 1.2; } });
  for (let i = 0; i < poses.length && i < times.length; i++) {
    const w = times[i]; pose = 'rest';
    stepTo(w - 3.2); put(poses[i] === 'walk' ? x - 0.26 : x, y, UPH, 0, 0.2);
    stepTo(w - 1.6); pose = poses[i]; stepTo(w + lag);
    S.render(); await T.still(`${name}-${poses[i]}`); const C = L.crab;
    out[poses[i]] = [Math.round((C.x + C.dx + C.lx - S.VIEW.x) * S.PT_PER_M * k), Math.round((C.y + C.dy + C.ly - S.VIEW.y) * S.PT_PER_M * k)];
  }
  return { k, at: out };
};
// The body's drawn cells each frame while it digs in, from the dig scene's moment (DUG.SIT at 1.5 s): tiles, bare
// glyphs and legs (the eyes are left out: they stay up). The largest drop between two drawn frames, at 60 fps, and
// at each frame which cells went. secs: how long to follow it after the dig starts; why: SIT (the scene's), or BRACE
// (the quicker dig against a run-up).
T.digDrop = function (secs = 4, fps = 60, why = 'SIT') {
  const sc = T.SCENES.dig; sc.go(); let done = false;
  const M = L.mind, C = L.crab, n = Math.round(60 / fps), K = L.KIND, F = Math.round((1.5 + secs) * 60);
  const count = () => { let b = 0, g = 0; for (let i = 0; i < K.length; i++) { const v = K[i]; if (v === 1 || v === 2) b++; else if (v === 3) g++; } return [b, g]; };
  const rows = []; let prev = null, t0 = S.clipT, worst = { drop: 0 }, worstBody = { drop: 0 }, start = -1, sunk = -1;
  for (let f = 0; f < F; f++) {
    const t = S.clipT - t0; if (t >= 1.5 && !done) { done = true; M.digIn(DUG[why]); M.timer = 6; } S.stepFrame();
    if ((f + 1) % n) continue;
    S.render(); const [b, g] = count(), all = b + g;
    if (start < 0 && C.dug > 0.005) start = t;
    if (sunk < 0 && C.dug >= 0.999) sunk = t;
    if (start >= 0 && (rows.length < 400)) rows.push([+t.toFixed(3), +C.dug.toFixed(3), b, g]);
    if (prev && start >= 0 && M.cmd.dug > 0.5) {         // going in (and sitting): the heave out is beach2m's
      const d = prev[0] + prev[1] - all, db = prev[0] - b;
      if (d > worst.drop) worst = { drop: d, t: +t.toFixed(3), dug: +C.dug.toFixed(3), from: prev[0] + prev[1], to: all };
      if (db > worstBody.drop) worstBody = { drop: db, t: +t.toFixed(3), dug: +C.dug.toFixed(3), from: prev[0], to: b };
    }
    prev = [b, g];
  }
  const first = rows.length ? rows[0] : null;
  return { fps, digStart: +(start).toFixed(2), sunkAt: sunk < 0 ? null : +(sunk - start).toFixed(2), state: M.name,
    cellsAtStart: first ? first[2] + first[3] : 0, cellsAtEnd: rows.length ? rows[rows.length - 1][2] + rows[rows.length - 1][3] : 0,
    largestDrop: worst, largestBodyDrop: worstBody, rows };
};
// Live marks now: how many cells, and the strongest.
function liveMarks() {
  const t = L.crab.t, MKT = L.MKT; let n = 0, top = 0;
  for (let i = 0; i < MKT.length; i++) if (MKT[i] > -1e8) { const a = L.markAlpha(i, t); if (a > 0.01) { n++; top = Math.max(top, a); } }
  return { n, top: +top.toFixed(2) };
}

// ─── beach2m stage 2: the moving-obstacle test (one foot in the flow, no crab) ──────────────────────────────────
// The crab sent home (off screen, nothing reaches it); one post of a foot's size (L.LEG_POST) scripted through the
// water instead of its legs: dragged along through a run-up's film, held still in the backwash, then dragged through
// the sea beyond the break. Drawn with a marker (a thin ring) so it can be seen in the clip.
// First load: crabTest.obstacleFind() gives the time a run-up reaches the path; a fresh load: crabTest.obstacle(w).
const OB = { y: 1.97, x0: 1.95, x1: 2.75, ySea: 1.36, on: true, x: 0, y1: 0 };
T.obstacleFind = () => waterAt(2.25, OB.y, 12, 0.003, 0.1);
function obstaclePath(t) {           // t: seconds from the clip's start → foot (x, y)
  if (t < 7) return [OB.x0 + (OB.x1 - OB.x0) * smooth(0, 7, t) , OB.y];
  if (t < 10) return [OB.x1, OB.y];
  if (t < 11.5) return [OB.x1, OB.y + (OB.ySea - OB.y) * smooth(10, 11.5, t)];
  return [OB.x1 - (t - 11.5) * 0.14, OB.ySea];
}
function hideCrab() {
  const M = L.mind; L.crab.place(L.HOME.x, L.HOME.y, -Math.PI / 2); M.x = L.HOME.x; M.y = L.HOME.y; M.set(CrabMind.S.AWAY, 1e6); M.moving = false;
}
T.marker = null;   // [x, y] metres: a ring drawn into the frame
T.obstacle = async function (w, { enc = null, foot = true, secs = 16, lead = 1.5, log = null, k = null } = {}) {
  S.paused = true; hideCrab(); if (k) S.hook.legK = k;
  stepTo(w.t - lead);
  const t0 = S.clipT, r = L.LEG_POST, A = S.hook.legA, B = S.hook.legB, X = S.hook.legBox, DXg = 0.00625;
  let px = null, py = null;
  L.posts = (hook, dt) => {
    const [x, y] = obstaclePath(S.clipT - t0);
    const vx = px === null ? 0 : (x - px) / dt, vy = py === null ? 0 : (y - py) / dt; px = x; py = y;
    A.fill(0); B.fill(0);
    if (foot) { A[0] = A[2] = x; A[1] = y; A[3] = y; B[0] = r; B[1] = 1; B[2] = vx; B[3] = vy; X[0] = x - 0.03; X[1] = y - 0.03; X[2] = x + 0.03; X[3] = y + 0.03; }
    else { X[0] = X[1] = 1; X[2] = X[3] = 0; }
    T.marker = [x, y, vx, vy];
  };
  const F = Math.round(secs * 60), rel = [], amb = [], checks = [];
  if (enc) await fetch(`/enc?name=${enc}&fps=60`, { method: 'POST' });
  for (let f = 0; f < F; f++) {
    S.stepFrame();
    const [x, y, vx, vy] = T.marker, p = S.probe(x, y);
    if (p.h > 0.002) {
      // A leak: water going through the post. At its centre the flow should move with the foot; beside it (5 r off
      // to the side of its motion, or seaward when still) the water's own flow, for scale.
      rel.push(Math.hypot(p.u - vx, p.v - vy));
      const q = S.probe(x, y - 5 * r); amb.push(Math.hypot(q.u - vx, q.v - vy));
    }
    if (f % 30 === 0) {
      const st = S.stateAll(); let vol = 0, nan = 0, um = 0;
      for (let i = 0; i < st.length; i += 4) { const h = st[i]; if (!Number.isFinite(h) || !Number.isFinite(st[i + 1]) || !Number.isFinite(st[i + 2])) { nan++; continue; } vol += h; um = Math.max(um, Math.abs(st[i + 1]), Math.abs(st[i + 2])); }
      checks.push([+(S.clipT - t0).toFixed(2), +(vol * DXg * DXg * 1000).toFixed(4), nan, +um.toFixed(3)]);   // litres
    }
    if (enc) { S.render(); await post(composite(), `enc=${enc}`); }
  }
  if (enc) await fetch(`/enc?name=${enc}&end=1`, { method: 'POST' });
  L.posts = null; T.marker = null;
  const q = (a, p) => { if (!a.length) return null; const s = a.slice().sort((x, y) => x - y); return +s[Math.min(s.length - 1, Math.floor(p * s.length))].toFixed(4); };
  const out = { foot, t0: +t0.toFixed(2), framesInWater: rel.length, relAtPost: { p50: q(rel, 0.5), p95: q(rel, 0.95), max: q(rel, 1) },
    relBeside: { p50: q(amb, 0.5), p95: q(amb, 0.95) }, checks };
  if (log) await save(`look/${log}.json`, JSON.stringify(out));
  return out;
};
// Frame time (GPU flushed, as the swash test's bench) with n posts set in the swash zone, against none: the posts
// spread over a crab's span (20 cm) where a run-up covers them.
T.postBench = function (n = 8, frames = 600) {
  hideCrab();
  const A = S.hook.legA, B = S.hook.legB, X = S.hook.legBox, cx = 2.4, cy = 2.0;
  L.posts = () => {
    A.fill(0); B.fill(0);
    for (let k = 0; k < n; k++) { const x = cx - 0.1 + 0.2 * (k % 4) / 3, y = cy - 0.05 + 0.1 * (k >> 2); A[k * 4] = x; A[k * 4 + 1] = y; A[k * 4 + 2] = x + 0.01; A[k * 4 + 3] = y - 0.02; B[k * 4] = L.LEG_POST; B[k * 4 + 1] = 1; }
    if (n) { X[0] = cx - 0.13; X[1] = cy - 0.08; X[2] = cx + 0.13; X[3] = cy + 0.08; } else { X[0] = X[1] = 1; X[2] = X[3] = 0; }
  };
  const r = S.bench(frames); L.posts = null; return r;
};

// beach2m stage 2 checks on the marks over a run: every `every` s, the rendered brightness (mean luma per cell, 0 to
// 255) of each cell with a live mark and not under the crab, against plain sand cells on the same rows (no mark, no
// crab, no water); and the oldest live mark (s). tick: as T.run's (a scene's).
T.markCheck = function (secs, every = 0.5, tick = null) {
  S.paused = true;
  const gl = S.canvas.getContext('webgl2'), w = S.canvas.width, h = S.canvas.height, px = new Uint8Array(w * h * 4), k = w / S.SCR.w, COLS = S.COLS;
  const t0 = S.clipT, n = Math.round(every * 60), F = Math.round(secs * 60), C = L.crab;
  const cellLuma = (c, r) => {
    const x0 = Math.ceil(c * S.CELL_W * k), x1 = Math.floor((c + 1) * S.CELL_W * k), y0 = Math.ceil(r * S.CELL_H * k), y1 = Math.floor((r + 1) * S.CELL_H * k);
    let sum = 0, m = 0;
    for (let y = y0; y < y1; y++) { const row = (h - 1 - y) * w; for (let x = x0; x < x1; x++) { const o = (row + x) * 4; sum += 0.2126 * px[o] + 0.7152 * px[o + 1] + 0.0722 * px[o + 2]; m++; } }
    return sum / m;
  };
  let markMin = 1e9, plainMin = 1e9, samples = 0, markCells = 0, oldest = 0; const lowest = [];
  for (let f = 0; f < F; f++) {
    if (tick) tick(S.clipT - t0);
    S.stepFrame();
    if (f % n) continue;
    S.render(); gl.bindFramebuffer(gl.FRAMEBUFFER, null); gl.readPixels(0, 0, w, h, gl.RGBA, gl.UNSIGNED_BYTE, px); samples++;
    const MKT = L.MKT, rows = new Set();
    for (let i = 0; i < MKT.length; i++) {
      if (MKT[i] <= -1e8) continue; const a = L.markAlpha(i, C.t); if (a <= 0.01) continue;
      oldest = Math.max(oldest, C.t - MKT[i]);
      if (L.KIND[i]) continue;
      const c = i % COLS, r = (i / COLS) | 0, v = cellLuma(c, r); markCells++; rows.add(r);
      if (v < markMin) { markMin = v; lowest.push([+(S.clipT - t0).toFixed(1), c, r, +v.toFixed(1)]); }
    }
    for (const r of rows) for (let c = 0; c < COLS; c++) {
      const i = r * COLS + c; if (L.KIND[i] || (MKT[i] > -1e8 && L.markAlpha(i, C.t) > 0.01)) continue;
      const m = S.probe(S.VIEW.x + (c + 0.5) * S.CELL_W / S.PT_PER_M, S.VIEW.y + (r + 0.5) * S.CELL_H / S.PT_PER_M); if (m.h > 0.0005) continue;
      plainMin = Math.min(plainMin, cellLuma(c, r));
    }
  }
  return { secs, samples, markCells, markLumaMin: +markMin.toFixed(1), plainSandLumaMin: +plainMin.toFixed(1), oldestLiveMark: +oldest.toFixed(1), lowest: lowest.slice(-3) };
};

// ─── Measures ───────────────────────────────────────────────────────────────────────────────────────────────────
// Every crab cell of every frame is one of the sharp kinds (tile, bare glyph, leg, eye), a sand mark, or empty.
T.cellKinds = function (secs, fps = 60) {
  S.paused = true;
  const n = Math.round(60 / fps), F = Math.round(secs * fps), ov = S.hook.ov, out = { frames: 0, cells: 0, empty: 0, tile: 0, bare: 0, leg: 0, eye: 0, mark: 0, other: 0, ex: [] };
  const GI = L.GI(), eyeG = new Set([GI['●'], GI['=']]), COLS = S.COLS;
  for (let f = 0; f < F; f++) {
    for (let k = 0; k < n; k++) S.stepFrame();
    S.render(); out.frames++;
    const b = L.box; if (!b) continue;
    for (let r = b[2]; r <= b[3]; r++) for (let c = b[0]; c <= b[1]; c++) {
      const i4 = (r * COLS + c) * 4, block = ov[0][i4 + 1], pale = ov[1][i4 + 3], carve = ov[2][i4 + 3];
      const crisp = ov[1][i4 + 2] === 0 && ov[2][i4 + 2] === 0 && ov[1][i4] === ov[1][i4 + 1] && ov[2][i4] === ov[2][i4 + 1];
      let kind;
      if (L.KIND[r * COLS + c] === 0 && L.MKT[r * COLS + c] > -1e8 && !(block === 0 && pale === 0 && carve === 0) && (pale < 1 || carve < 1)) kind = 'mark';   // sand marks (beach2m): ground, faded
      else if (block === 0 && pale === 0 && carve === 0) kind = 'empty';
      else if (!crisp) kind = 'other';
      else if (block === 1 && pale === 0 && carve === 1) kind = eyeG.has(ov[2][i4]) ? 'eye' : 'tile';
      else if (block === 0 && pale === 1 && carve === 0) kind = 'bare';
      else if (Math.abs(block - 0.3) < 1e-6 && pale === 1 && carve === 0) kind = 'leg';
      else kind = 'other';
      out[kind]++; out.cells++;
      if (kind === 'other' && out.ex.length < 10) out.ex.push({ t: +S.clipT.toFixed(3), c, r, block, pale, carve });
    }
  }
  return out;
};
// Runs of the same flat leg glyph along a row (the flat middle leg that read as a run of 6 to 8 -): per frame the
// longest run of -, and of any of ¯ - _.
T.legRuns = function (secs, fps = 60) {
  S.paused = true;
  const n = Math.round(60 / fps), F = Math.round(secs * fps), GI = L.GI(), D = GI['-'], flat = new Set([GI['-'], GI['¯'], GI['_']]), COLS = S.COLS;
  const hist = {}, histFlat = {}; let f6 = 0, f7 = 0;
  for (let f = 0; f < F; f++) {
    for (let k = 0; k < n; k++) S.stepFrame();
    S.render();
    const b = L.box, K = L.KIND, G = L.GLY; if (!b) continue;
    let best = 0, bestF = 0;
    for (let r = b[2]; r <= b[3]; r++) {
      let run = 0, runF = 0;
      for (let c = b[0]; c <= b[1]; c++) {
        const i = r * COLS + c, leg = K[i] === 3;
        run = leg && G[i] === D ? run + 1 : 0; runF = leg && flat.has(G[i]) ? runF + 1 : 0;
        best = Math.max(best, run); bestF = Math.max(bestF, runF);
      }
    }
    hist[best] = (hist[best] || 0) + 1; histFlat[bestF] = (histFlat[bestF] || 0) + 1;
    if (best >= 6) f6++; if (best >= 7) f7++;
  }
  return { frames: F, dashRunHist: hist, flatRunHist: histFlat, framesWith6Dash: +(f6 / F).toFixed(3), framesWith7Dash: +(f7 / F).toFixed(3) };
};
// Jumps and blinks of the crab's cells, as the swash test counts them (from beach2c).
T.measureCrab = function (fps, secs) {
  S.paused = true;
  const gl = S.canvas.getContext('webgl2'), w = S.canvas.width, h = S.canvas.height, px = new Uint8Array(w * h * 4), sx = w / S.SCR.w;
  const n = Math.round(60 / fps), F = Math.round(secs * fps), Lm = new Map(), COLS = S.COLS;
  for (let f = 0; f < F; f++) {
    for (let k = 0; k < n; k++) S.stepFrame();
    S.render();
    gl.bindFramebuffer(gl.FRAMEBUFFER, null); gl.readPixels(0, 0, w, h, gl.RGBA, gl.UNSIGNED_BYTE, px);
    const b = L.box; if (!b) continue;
    for (let r = b[2]; r <= b[3]; r++) for (let c = b[0]; c <= b[1]; c++) {
      const id = r * COLS + c; if (!Lm.has(id)) Lm.set(id, new Float32Array(F).fill(NaN));
      const x0 = Math.ceil(c * S.CELL_W * sx) + 1, x1 = Math.floor((c + 1) * S.CELL_W * sx) - 1, y0 = Math.ceil(r * S.CELL_H * sx) + 1, y1 = Math.floor((r + 1) * S.CELL_H * sx) - 1;
      let s = 0, m = 0;
      for (let y = y0; y < y1; y++) { const row = (h - 1 - y) * w; for (let x = x0; x < x1; x++) { const o = (row + x) * 4; s += 0.2126 * px[o] + 0.7152 * px[o + 1] + 0.0722 * px[o + 2]; m++; } }
      Lm.get(id)[f] = s / m;
    }
  }
  let jumps = 0, blinks = 0;
  for (const v of Lm.values()) {
    let lo = 1e9, hi = -1e9; for (const x of v) if (!isNaN(x)) { lo = Math.min(lo, x); hi = Math.max(hi, x); }
    if (hi - lo < 12) continue;
    for (let f = 1; f < F - 1; f++) { const a = v[f] - v[f - 1], b = v[f + 1] - v[f], m = Math.max(6, 0.25 * (hi - lo)); if (!isNaN(a) && !isNaN(b) && a * b < 0 && Math.abs(a) > m && Math.abs(b) > m) blinks++; }
    for (let f = 1; f < F; f++) if (!isNaN(v[f]) && !isNaN(v[f - 1]) && Math.abs(v[f] - v[f - 1]) > 0.5 * (hi - lo)) jumps++;
  }
  return { fps, secs, jumpsPerSec: +(jumps / secs).toFixed(2), blinksPerSec: +(blinks / secs).toFixed(2), cells: Lm.size };
};
// The brightest crab cell against the brightest water cell (the wet sheen must stay under the arriving foam).
T.brightest = function () {
  const gl = S.canvas.getContext('webgl2'), w = S.canvas.width, h = S.canvas.height, px = new Uint8Array(w * h * 4);
  gl.bindFramebuffer(gl.FRAMEBUFFER, null); gl.readPixels(0, 0, w, h, gl.RGBA, gl.UNSIGNED_BYTE, px);
  const b = L.box, k = w / S.SCR.w; let crab = 0, water = 0;
  for (let y = 0; y < h; y += 2) for (let x = 0; x < w; x += 2) {
    const o = ((h - 1 - y) * w + x) * 4, Y = 0.2126 * px[o] + 0.7152 * px[o + 1] + 0.0722 * px[o + 2];
    const c = Math.floor(x / k / S.CELL_W), r = Math.floor(y / k / S.CELL_H), inCrab = b && c >= b[0] && c <= b[1] && r >= b[2] && r <= b[3];
    if (inCrab) crab = Math.max(crab, Y); else water = Math.max(water, Y);
  }
  return { crab: +crab.toFixed(0), water: +water.toFixed(0) };
};
// Time per part (ms, CPU), driven by requestAnimationFrame so the read-back's fences signal as they do live:
// the mind and body (think), the painter (paint), and the read-back (the WebGL calls only it makes: the fence, the
// buffer read, the read into the buffer, its draw). n sim frames per drawn frame (60 fps: 1, 30: 2, 15: 4).
T.timing = async function (frames = 400, n = 1) {
  const out = { think: [], paint: [], mind: [], body: [] }, th = L.think, pa = L.paint, q = S.hook.sense, gl = S.canvas.getContext('webgl2');
  const M = L.mind, C = L.crab, mu = M.update, ms = M.sense, cu = C.update; let mt = 0;
  M.sense = function (...a) { const t = performance.now(); ms.apply(M, a); mt += performance.now() - t; };
  M.update = function (...a) { const t = performance.now(); mu.apply(M, a); out.mind.push(performance.now() - t + mt); mt = 0; };
  C.update = function (...a) { const t = performance.now(); cu.apply(C, a); out.body.push(performance.now() - t); };
  L.think = (t, dt) => { const a = performance.now(); th(t, dt); out.think.push(performance.now() - a); };
  // (Only the paints in its own frames: the paused page's loop still renders between them.)
  let mine = false, full = 0, eyes = 0;
  L.paint = C => { if (!mine) return pa(C); const c = L.counts, a = performance.now(); pa(C); out.paint.push(performance.now() - a); const d = L.counts; full += d.painted - c.painted; eyes += d.partial - c.partial; };
  let rb = 0; const wrapped = {};
  for (const k of ['getBufferSubData', 'fenceSync', 'getSyncParameter', 'deleteSync', 'readPixels', 'uniform2i']) {
    const f = gl[k]; wrapped[k] = f;
    gl[k] = function (...a) { const t = performance.now(); const r = f.apply(gl, a); rb += performance.now() - t; return r; };
  }
  S.paused = true; q.wait = false;
  const px = new Uint8Array(4), frame = [];
  for (let f = 0; f < frames; f++) {
    await new Promise(r => requestAnimationFrame(r));
    mine = true; const a = performance.now(); for (let k = 0; k < n; k++) S.stepFrame(); S.render(); wrapped.readPixels.call(gl, 0, 0, 1, 1, gl.RGBA, gl.UNSIGNED_BYTE, px); frame.push(performance.now() - a); mine = false;
  }
  for (const k in wrapped) delete gl[k];
  q.wait = true; L.think = th; L.paint = pa; delete M.update; delete M.sense; delete C.update;
  const st = a => { const s = a.slice().sort((x, y) => x - y); return { mean: +(a.reduce((x, y) => x + y, 0) / a.length).toFixed(3), p50: +s[s.length >> 1].toFixed(3), p95: +s[Math.floor(0.95 * s.length)].toFixed(3), p90: +s[Math.floor(0.9 * s.length)].toFixed(3), max: +s[s.length - 1].toFixed(3) }; };
  return { state: L.mind.name, mind: st(out.mind), body: st(out.body), think: st(out.think), paint: st(out.paint), readBackPerSimFrame: +(rb / (frames * n)).toFixed(3), frame: st(frame), fullPaints: full, eyesOnlyPaints: eyes };
};
// Frame time with the GPU work flushed (as the swash test's bench), n sim frames per drawn frame. Each frame waits
// for the GPU, so the read-back is always done when it is taken: it pays its round trip every 4th sim frame, as live.
T.bench = function (frames, n = 1) {
  const q = S.hook.sense, gl = S.canvas.getContext('webgl2'), px = new Uint8Array(4), ts = []; S.paused = true;
  for (let f = 0; f < frames; f++) { const t0 = performance.now(); for (let k = 0; k < n; k++) S.stepFrame(); S.render(); gl.readPixels(0, 0, 1, 1, gl.RGBA, gl.UNSIGNED_BYTE, px); ts.push(performance.now() - t0); }
  ts.sort((a, b) => a - b);
  return { median: +ts[ts.length >> 1].toFixed(2), p90: +ts[Math.floor(ts.length * 0.9)].toFixed(2), max: +ts[ts.length - 1].toFixed(2) };
};
// Hold the crab in one kind of motion for the measures: rest (where it is), walk (back and forth along the shore),
// dash (back and forth at the top speed).
T.hold = function (kind) {
  const M = L.mind;
  if (T._held) { L.think = T._held; T._held = null; }
  if (kind === 'life') return;
  const th = T._held = L.think;
  let dir = 1, tt = 0;
  L.think = (t, dt) => {
    tt += dt;
    if (kind !== 'rest' && (tt > (kind === 'dash' ? 1.1 : 2.5))) { tt = 0; dir = -dir; }
    M.state = kind === 'dash' ? ST.FLEE : kind === 'walk' ? ST.WANDER : ST.REST; M.timer = 9; M.moving = kind !== 'rest';
    M.gx = M.x + dir; M.gy = M.y; M.spd = kind === 'dash' ? 0.55 : 0.2; M.run = kind === 'dash';
    th(t, dt);
  };
};

// ─── The old clip script (beach2b to beach2e), as a test mode: walk sideways, every heading, a dash, the threat ──
T.clipMode = function () {
  const C = L.crab, UP = -Math.PI / 2, DEG = Math.PI / 180;
  const cmd = { vx: 0, vy: 0, acc: 1.2, heading: UP, turnK: 55, stand: 0.45, threat: 0, carry: 0.06, freeze: 0, skid: 0,
    eyes: new Float64Array([1, 1]), look: new Float64Array(2), pick: new Float64Array(2), shuffle: -1, tumble: 0, groom: new Float64Array(2), dug: 0, dugFast: 0, ball: 0 };
  const dry = { wet: 0, fx: 0, fy: 0 };
  C.place(2.1, 2.3, UP); const t0 = S.clipT;
  const env = (a, b, x, r = 0.35) => smooth(a, a + r, x) * (1 - smooth(b - r, b, x));
  L.think = (tt, dt) => {
    const t = (S.clipT - t0) % 36;
    let side = 0, fwd = 0; Object.assign(cmd, { heading: UP, acc: 1.2, stand: 0.45, threat: 0, carry: 0.06, freeze: 0, skid: 0, turnK: 55 });
    cmd.eyes[0] = cmd.eyes[1] = 1; cmd.look[0] = cmd.look[1] = 0;
    if (t < 6) { side = 0.2 * env(1.2, 5.4, t, 0.5); cmd.acc = 0.9; }
    else if (t < 22) { const k = Math.floor((t - 6) / 2), u = t - 6 - k * 2; cmd.heading = UP + (k + 1) * 45 * DEG; side = (k % 2 ? -1 : 1) * 0.18 * env(1.4, 2.0, u, 0.15); cmd.acc = 1.6; }
    else if (t < 23) { }
    else if (t < 24.15) { side = -0.55; cmd.acc = 6.5; cmd.stand = 0.62; }
    else if (t < 26) { if (C.speed > 0.02) { cmd.acc = 5.5; cmd.skid = 1; cmd.stand = 0.4; } else cmd.freeze = 1; }
    else if (t < 31.2) { cmd.heading = C.h; cmd.turnK = 80; cmd.threat = t > 26.55 ? 1 : 0; cmd.carry = cmd.threat ? 1 : 0.06; }
    else if (t < 34.2) { }
    const h = C.h, fx = Math.cos(h), fy = Math.sin(h);
    cmd.vx = fx * fwd - fy * side; cmd.vy = fy * fwd + fx * side;
    C.dt = dt; C.update(cmd, dry);
  };
};
})();
