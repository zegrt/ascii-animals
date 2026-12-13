'use strict';
/* ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════
   Clips, scenes, logs and measures for crab-body.html (loaded only with ?test=1; the live page never loads it).
   Served over http beside the page, with a server that takes POST /frame (PNG frames), /enc (an x264 encode the
   frames are piped into) and /save (a file).

     await crabTest.run({ secs: 120, enc: 'crab-life-seedA', log: 'crab-life-seedA', passes: crabTest.PASSES })
     await crabTest.scene('late-wave')            (also tumble, cursor-rush, cursor-between, burrow-cycle, dig)
     await crabTest.burrowStills('burrow')         (the burrow at viewing size: empty, the crab peeking, mid-dig)
     crabTest.cellKinds(20), crabTest.legRuns(20), crabTest.measureCrab(60, 10), crabTest.clipMode()
     crabTest.hangOut(855, 150)                    (beach2k: sitting still on the dry strip, facing the sea)
     await crabTest.digStills('dug')              (beach2m: dug in, the heave and its pit, prints on wet sand; ?warm=136)

   Every run is deterministic for its seed: the sim reads the water back synchronously (sense.wait), so each frame
   sees the last frame's water whatever the GPU's timing.
   ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════ */
(function () {
const L = window.crabLife, S = L.S, Q = new URLSearchParams(location.search);
S.hook.sense.wait = true;
const T = window.crabTest = {};
const smooth = (a, b, x) => { const t = Math.max(0, Math.min(1, (x - a) / (b - a))); return t * t * (3 - 2 * t); };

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
  if (!pass.on) { L.PTR.on = false; return; }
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
  if (L.PTR.on) { const k = cv.width / S.SCR.w; arrow(ctx, (L.PTR.x - S.VIEW.x) * S.PT_PER_M * k, (L.PTR.y - S.VIEW.y) * S.PT_PER_M * k, k); }
  return comp;
}
const post = async (cv, q) => { const b = await new Promise(r => cv.toBlob(r, 'image/png')); await fetch('/frame?' + q, { method: 'POST', body: b }); return b.size; };
const save = (name, text) => fetch('/save?name=' + encodeURIComponent(name), { method: 'POST', body: text });

// ─── A run: n seconds of life, optionally encoded, with a log ───────────────────────────────────────────────────
// Logged: every state change with its time and place, startles and scares per minute, the drawn speed (p50, p99,
// max over sim frames, and over the frames drawn at the page's fps), nerves.
T.run = async function ({ secs, enc, log, passes, every = 1, from = null }) {
  S.paused = true; L.PTR.scripted = true;
  const M = L.mind, C = L.crab, fps = L.FPS, n = Math.round(60 / fps), F = Math.round(secs * 60);
  const states = [], speeds = [], drawnFps = [], t0 = S.clipT;
  let px = C.x + C.dx + C.lx, py = C.y + C.dy + C.ly;
  M.onState = (st, t) => states.push([+(S.clipT - t0).toFixed(2), M.name, +M.x.toFixed(3), +M.y.toFixed(3), +M.nerve.toFixed(2)]);
  const s0 = M.startles, c0 = M.scares, d0 = M.ducks, time = {}, flings = [];
  if (enc) await fetch(`/enc?name=${enc}&fps=${60 / every}`, { method: 'POST' });
  for (let f = 0; f < F; f++) {
    cursorStep(S.clipT - t0, passes);
    S.stepFrame(); speeds.push(C.drawn);
    const nm = M.name; time[nm] = (time[nm] || 0) + 1 / 60;
    if (M.cmd.fling) flings.push(+(S.clipT - t0).toFixed(2));
    if ((f + 1) % n === 0) {
      const x = C.x + C.dx + C.lx, y = C.y + C.dy + C.ly; drawnFps.push(Math.hypot(x - px, y - py) * fps); px = x; py = y;
    }
    if (enc && f % every === 0) { S.render(); await post(composite(), `enc=${enc}`); }
  }
  if (enc) await fetch(`/enc?name=${enc}&end=1`, { method: 'POST' });
  const q = (a, p) => { const s = a.slice().sort((x, y) => x - y); return +s[Math.min(s.length - 1, Math.floor(p * s.length))].toFixed(3); };
  const out = { seed: L.SEED, fps, secs, states, startles: M.startles - s0, scares: M.scares - c0,
    startlesPerMin: +((M.startles - s0) / secs * 60).toFixed(1), scaresPerMin: +((M.scares - c0) / secs * 60).toFixed(2),
    drawnSpeed: { p50: q(speeds, 0.5), p99: q(speeds, 0.99), max: q(speeds, 1) }, drawnSpeedPerFrame: { p99: q(drawnFps, 0.99), max: q(drawnFps, 1) },
    cellsPerFrameMax: +(q(drawnFps, 1) / fps / (S.CELL_W / S.PT_PER_M)).toFixed(2),
    // Time per state (s), and the shares the brief asks for: hanging out in view (rest), busy (feeding, digging,
    // hauling, wandering, grooming, going home, stepping back), hidden or peeking, the rest (startles, freezes, flight,
    // watching after a scare, threat, tumble); and ducks from water at the mouth.
    timeIn: Object.fromEntries(Object.entries(time).map(([k, v]) => [k, +v.toFixed(1)])),
    share: (() => { const g = (...k) => +(k.reduce((a, n) => a + (time[n] || 0), 0) / secs).toFixed(3);
      return { hangOut: g('rest'), busy: g('forage', 'dig', 'haul', 'fling', 'wander', 'groom', 'home', 'step back'),
        hiddenOrPeek: g('hide', 'peek'), reactions: g('startle', 'freeze', 'flee', 'watch', 'threat', 'tumble') }; })(),
    waterDucks: M.ducks - d0, flings };
  if (log) await save(`clips/${log}.log.json`, JSON.stringify(out, null, 1));
  M.onState = null;
  return out;
};

// ─── Scenes: the rare reactions, each set up the same way every time ────────────────────────────────────────────
// Each starts from a fresh load (the seed's own sim), runs the sim to a moment, puts the crab somewhere in a state,
// and records a few seconds.
function stepTo(t) { S.paused = true; while (S.clipT < t - 1e-6) S.stepFrame(); }
function put(x, y, h, state, nerve) {
  const M = L.mind; L.crab.place(x, y, h); M.x = x; M.y = y; M.set(state); M.nerve = nerve; M.moving = false;
  M.refr.fill(-99); M.t = Math.max(M.t, 0);
}
// beach2k: the crab sitting still in its hang-out state, x pt from the screen's left and up pt from its bottom (the
// same place on screen whatever the camera), facing the sea. Its rest goes on (eyes turning, settling lower, a wipe,
// leg shuffles, small turns), but nothing sets it off and it never picks another task: no walking. Clips only.
T.hangOut = function (xPt = 855, upPt = 150) {
  const M = L.mind, REST = CrabMind.S.REST;
  const x = S.VIEW.x + xPt / S.PT_PER_M, y = S.VIEW.y + (S.SCR.h - upPt) / S.PT_PER_M;
  put(x, y, -Math.PI / 2, REST, 0.2);
  M.event = () => false; M.choose = function () { this.set(REST); };
  return { x: +x.toFixed(3), y: +y.toFixed(3), mUpBeach: +(y - S.Y_SHORE).toFixed(3), state: M.name };
};
// When the water first reaches (x, y) (deeper than 2 mm, running up faster than vmin) within 30 s after time t.
function waterAt(x, y, t, depth = 0.002, vmin = 0.05) {
  stepTo(t);
  for (let f = 0; f < 60 * 30; f++) { S.stepFrame(); const p = S.probe(x, y); if (p.h > depth && p.v > vmin) return { t: S.clipT, h: p.h, v: p.v }; }
  return null;
}
T.waterAt = waterAt;
T.SCENES = {
  // A wave catching it late: picking low in the wet band when a run-up comes fast; it freezes, then dashes uphill.
  'late-wave': { secs: 7, async setup() { return waterAt(2.3, 2.12, 20); },
    go(w) { stepTo(w.t - 0.8); put(2.3, 2.12, -Math.PI / 2, 1, 0.1); L.mind.pickOn = 1; }, lead: 1.0 },
  // A tumble: caught low down by a thick, fast run-up (3 cm deep at 0.5 m/s, several times its grip): spun
  // round and slid down, then it rights itself and runs.
  'tumble': { secs: 8, async setup() { return waterAt(2.9, 1.85, 40, 0.02, 0.4); },
    go(w) { stepTo(w.t - 0.1); put(2.9, 1.85, -Math.PI / 2, 1, 0.3); L.mind.pickOn = 1; }, lead: 0.8 },
  // The pointer rushing it: from 60 cm away at about 1 m/s to just short of it, then held there.
  'cursor-rush': { secs: 14, go() { stepTo(30); put(2.35, 2.3, -Math.PI / 2, 1, 0.2);
    const c = L.crab; T.cursorPath({ x0: c.x + 0.6, y0: c.y - 0.25, x1: c.x + 0.08, y1: c.y - 0.06, dur: 0.6, hold: 1.5 }); } },
  // The pointer between it and its burrow, close: the threat stance facing it, then it backs off sideways.
  'cursor-between': { secs: 12, go() { stepTo(30); put(2.3, 2.2, -Math.PI / 2, 1, 0.2);
    const c = L.crab, bx = L.BUR.x, by = L.BUR.y; T.cursorPath({ x0: c.x + 0.5, y0: c.y + 0.3, x1: c.x + (bx - c.x) * 0.45, y1: c.y + (by - c.y) * 0.45, dur: 2.5, hold: 5 }); } },
  // The full burrow cycle: something scares it while foraging: freeze, run home, watch from the mouth, go in,
  // the eyes come up, watch, come out.
  'burrow-cycle': { secs: 34, go() { stepTo(30); put(2.2, 2.22, -Math.PI / 2, 1, 0.3); L.mind.event(7, true); } },
  // Digging (beach2g): resting at the mouth, it goes in to dig, comes out with a load under the body, flings it on
  // the fan, and again, three loads.
  'dig': { secs: 26, go() { stepTo(30); const B = L.BUR; put(B.x, B.my, -Math.PI / 2, 0, 0.1); L.mind.want[1] = 1; L.mind.last = 2; L.mind.more = 3; L.mind.dig(); } },
};
T.scene = async function (name, enc = 'crab-scene-' + name) {
  const sc = T.SCENES[name];
  let w = null;
  if (sc.setup) { w = await sc.setup(); if (!w) return { name, error: 'no water' }; await save(`look/${name}.json`, JSON.stringify(w)); return { name, needsReload: true, w }; }
  sc.go(w);
  return T.run({ secs: sc.secs, enc, log: enc });
};
// The water scenes need the water's time from one load and the clip from a fresh one (the sim only goes forward):
// crabTest.findWater(name) then, after a reload, crabTest.sceneAt(name, w).
T.findWater = async name => T.SCENES[name].setup();
T.sceneAt = async (name, w, enc = 'crab-scene-' + name) => { T.SCENES[name].go(w); return T.run({ secs: T.SCENES[name].secs, enc, log: enc }); };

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
// The burrow at viewing size (a crop round it, as on screen): empty with the crab away, the crab peeking, mid-dig
// (a load coming out, then the fling), each also in grey (made from these by the encoder's tools).
T.burrowStills = async function (name = 'burrow', w = 520, h = 420) {
  S.paused = true; const B = L.BUR, M = L.mind, k = S.canvas.width / S.SCR.w, cw = Math.round(w * k), chh = Math.round(h * k);
  const crop = async (label) => {
    S.render(); const cv = composite(), c = document.createElement('canvas'); c.width = cw; c.height = chh;
    const x = Math.round((B.x - S.VIEW.x) * S.PT_PER_M * k - cw / 2), y = Math.round((B.y - 0.1 - S.VIEW.y) * S.PT_PER_M * k - chh / 2);
    c.getContext('2d').drawImage(cv, x, y, cw, chh, 0, 0, cw, chh); return post(c, `dir=look&name=${name}-${label}.png`);
  };
  const go = (f) => { for (let i = 0; i < f; i++) S.stepFrame(); };
  // Empty: the crab sent off along the band, well away.
  put(B.x + 0.75, B.y - 0.05, -Math.PI / 2, 15, 0.1); M.goTo(B.x + 0.85, B.y - 0.05, 0.1, false); go(30); await crop('empty');
  // Peeking: hidden a while, then the eyes up.
  put(B.x, B.y, -Math.PI / 2, 8, 0.6); M.timer = 2; go(60 * 2.6); await crop('peek');
  // Mid-dig: in the hole digging (sand flicked out), then out with the load, then the fling.
  put(B.x, B.my, -Math.PI / 2, 0, 0.1); M.more = 2; M.dig(); go(60 * 1.6); await crop('dig-in');
  let f = 0; while (M.state !== 13 && f++ < 600) go(1); go(50); await crop('dig-haul');
  f = 0; while (M.state !== 14 && f++ < 600) go(1); go(6); await crop('dig-fling');
};

// ─── beach2m stage 1: the crab dug in, the pit it heaves out of, prints on wet sand (stills) ────────────────────
// A puppet: the mind's choices replaced by a script, for stills only. fn(cmd, t) fills the command every frame.
T.puppet = function (fn) {
  const M = L.mind, cmd = M.cmd;
  M.update = function () { this.t += this.dt; cmd.freeze = 0; cmd.skid = 0; cmd.shuffle = -1; cmd.fling = 0; cmd.spray = 0; fn(cmd, this.t); };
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
// Live marks now: how many cells, and the strongest.
function liveMarks() {
  const t = L.crab.t, MKT = L.MKT; let n = 0, top = 0;
  for (let i = 0; i < MKT.length; i++) if (MKT[i] > -1e8) { const a = L.markAlpha(i, t); if (a > 0.01) { n++; top = Math.max(top, a); } }
  return { n, top: +top.toFixed(2) };
}

// ─── Measures ───────────────────────────────────────────────────────────────────────────────────────────────────
// Every crab cell of every frame is one of the sharp kinds (tile, bare glyph, leg, eye) or empty; the burrow's
// sand counts as bare.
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
  const st = a => { const s = a.slice().sort((x, y) => x - y); return { mean: +(a.reduce((x, y) => x + y, 0) / a.length).toFixed(3), p50: +s[s.length >> 1].toFixed(3), p90: +s[Math.floor(0.9 * s.length)].toFixed(3), max: +s[s.length - 1].toFixed(3) }; };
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
// Hold the crab in one kind of motion for the measures: rest (at the mouth), walk (back and forth along the shore),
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
    M.state = kind === 'dash' ? 6 : kind === 'walk' ? 5 : 0; M.timer = 9; M.moving = kind !== 'rest';
    M.gx = M.x + dir; M.gy = M.y; M.spd = kind === 'dash' ? 0.55 : 0.2; M.run = kind === 'dash';
    th(t, dt);
  };
};

// ─── The old clip script (beach2b to beach2e), as a test mode: walk sideways, every heading, a dash, the threat ──
T.clipMode = function () {
  const C = L.crab, UP = -Math.PI / 2, DEG = Math.PI / 180;
  const cmd = { vx: 0, vy: 0, acc: 1.2, heading: UP, turnK: 55, stand: 0.45, threat: 0, carry: 0.06, freeze: 0, skid: 0,
    eyes: new Float64Array([1, 1]), look: new Float64Array(2), pick: new Float64Array(2), sink: 0, peek: 0, shuffle: -1, tumble: 0 };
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
