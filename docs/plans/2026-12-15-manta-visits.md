# Manta visits · proposed build order

Director, 15 Dec 2026, after leaving the shadow off — "pln prep and dblchk".
Plan only. Base `beach2x` at `7fd837d`, combined preview in `Tools/beach-sketch/crab-body.html?manta=1&seed=7&dpr=1&ui=0`.
Keep the 3.4 m framing, 90 cm span, reduced wing bend, dimmer skin, drifting light and existing crab.
Keep the scripted pass as a control. No shadow, feeding routine, crab reaction or app changes.

## What the viewer should see

Most of the time the crab has the beach to itself. A manta already swimming enters from either side,
pushes, coasts and banks gently with the deeper strip of water. Its tail takes the bend last. The
water still turns after the tail slips out. A second visit should have a different rhythm and route.

## Checks before building

- The [drone study, Table 1 and Video S1](https://www.mdpi.com/2504-446X/6/5/111) shows directional
  travel. Use the existing roughly four-second cadence as a visual anchor. The [fin study, figure 19](https://www.mdpi.com/2226-4310/3/3/20)
  informs the wake. Neither study sets our visitor frequency, pointer response or scale.
- At 1800 × 1169 the view is 2.208 m tall. Subtract 0.69 m of beach and a full 0.90 m span
  and only 0.618 m remains for the centre to move across shore before margins or waves.
  Start with broad alongshore arcs. Avoid forced U-turns. Recompute clearance for each viewport.
- Evaluating the old distance and track functions gives centre positions (0.168, 0.665) m at 0 s,
  (2.671, 0.714) at 10 s and (4.042, 1.387) at 16 s relative to the view. It starts visible and
  turns shoreward offscreen. The prior combined test measured only 5 mm under some coverage on exit.
  A full straight entry through tail clearance is about 4.3 m, roughly 17 s at 0.25 m/s.
  Capture by actual clearance. These are geometric estimates, not new runtime results.
- In swash-test.html the four strokes, distance, track, positive-x tail scan and PASS_END assume
  a single crossing. HOOK.force samples poses twice per physics frame. Drawing samples again.
  crab-body.html owns HOOK.step and its sensing queue. Repeated pose calls must never advance behavior.

## 1 · Prove travel first, then stop for the director

Proposed opt-in `visits=1` on the combined page. Add a small independent, seeded swimmer state.
Advance once per fixed 1/60 s tick. Share the same two pose snapshots between fin forces and drawing.
Keep stroke shape and thrust timing, generate subsequent strokes continuously and vary glide length
slightly. Smooth heading changes and bank into curvature. Sample the tail along recent positions by
distance and rasterize in either direction. Initialize the stroke and tail history before entry.

Start outside a side edge, choose a forward heading along the deeper band and steer early from
predicted shallow water. Test the swept disc and both fins against bed and live depth, not just the centre.
Use available offscreen simulation space. Skip an entry if room is insufficient. Do not clamp a visible
animal to the frame, teleport it or force an exit by timer. Stop forcing once clear, clear stale glyphs
and let the wake decay. Keep the crab clock, inputs and random sequence independent.

Show two normal-speed, true-brightness clips, one each way, from empty water through the last fading
patch. Same seed twice must reproduce with synchronous sensing. Compare multiple seeds, one surge and
a second aspect ratio. Check both tips at reversal, tail continuity, dry overlap, minimum wet depth,
stuck turns, exit and residual force. Verify old modes against 7fd837d, including crab-only and solo
manta. Check encoded continuity and live frame time separately. Review both with Video Understanding.
No further behavior until the director likes these crossings.

## 2 · Let conditions change the visit

Sample ambient flow ahead of the swimmer without reading back the full grid or taking the crab's
sensing slots. Filter out short fluctuations and its own wake. Let sustained flow alter ground speed
and heading gently. Test opposite currents, still water and a passing breaker against matched controls.
Keep propulsion relative to the water. Test that the manta cannot accelerate from its own wake.

## 3 · Visits and disturbances

Try a seeded 2–6 minute quiet interval after departure, following the earlier rare-visitor concept.
Keep one manta at a time. Provide a test call that skips only the wait. Ignore slow pointer movement.
A fast nearby pass should prompt one bank and stronger stroke toward open water, then recovery.
No repeated panic from a parked pointer. Preserve the crab's pointer behavior.

Check a long unattended run for spacing, repeat paths, stalls, wet clearance, old wake artifacts and
frame cost. Show one uncut visit with quiet time on both sides and a separate slow/fast pointer comparison.
All suggested timings are starting points for review. No merge without the director.

## Step 3 preparation · 16 Dec 2026

Director request “dblchk plan prep and chek again”. Proposed only. Updated base `beach2z-turn` at
`7477bb4`. The first two steps above are historical. Preserve the current 3.4 m composition, eased bank,
stroke, current response, dim skin, drifting patches and crab. Keep the shadow off. Retain 16:9 cropping.

### 3A · Return visits first

Use an opt-in `repeat=1` alongside `manta=1&visits=1` in crab-body.html. Keep the current one-pass URL
for comparison. Let the first visitor arrive after a quiet interval. Start each subsequent 2–6 minute
wait when the entire tail has cleared. Use elapsed simulation time so pause or sleep cannot queue arrivals.
A test call skips the remaining wait only. Ignore it during a crossing. Never queue a second animal.

- Own a separate seeded sequence for waits and derive a distinct route seed per visit. Preserve the first
  route for comparison. Allow consecutive visits from the same side. Keep crab and wave randomness independent.
- Explicitly idle during warm-up and waiting. A null visit currently selects the scripted pass in both draw
  and force. Clear the previous body once, stop fin impulses and leave the water and fading glow running.
- Allocate the survey program, patch and companion water buffers once. Before the first clearance sample
  of every visit, refresh the companion from the current live grid. Advance it only during a crossing in
  normal mode. Reset stroke times, local clock, tail history, current filter and avoidance. Keep the diagnostic
  comparison valid. Check startup cost separately from steady frame rate.
- If depth blocks entry, stay offscreen and try again later with a bounded retry interval. If the viewport
  cannot support a visit, wait for a viable viewport. Never retry every frame or force a shallow crossing.

### 3B · A single response to a nearby swipe

Use read-only pointer samples from the crab host, including presence and timestamps. A new contact,
re-entry or long sample gap resets the previous position. Test the swept pointer segment against the
moving disc and wings so a quick pass between frames registers. Ignore motion over sand and far away.
Tune near distance and speed in world units using slow and fast passes along the same path.

One close fast pass prompts a smooth bank toward open water and a stronger stroke. Blend into the
current stroke without resetting its phase. Keep depth and simulation boundaries authoritative, including
when a wing is above the screen. If there is no turning room, use a small forward surge. Ease back to
cruising. Rearm only after recovery and separation. Preserve the crab's click, hover and flee responses.
Compare against the same pointer disturbance with the startle disabled, since the pointer already moves water.

### Double-checks and delivery

I ran the route initialization from 7477bb4 twice for seeds 7 and 13. Each seed repeated its direction,
phase and frequency exactly. At 1800 × 1012 the nominal centre band is only 6 cm wide, versus 18.8 cm
at 1169. At 651 both skip. These checks cover initialization only. The following are future runtime tests.

1. Replay identical seeds and inputs with synchronous sensing. Check at least three consecutive visits
   at real intervals, then accelerated waits for resource growth, overlap, skipped starts and stale wakes.
   Record wait lengths, sides, route differences, exit, idle GPU work and frame timing on re-entry.
2. Test both directions at 1169 and 1012, plus the 651 skip. Include a breaker, pause/resume and an
   immediate test call after exit. Check no dry coverage, ghost glyphs, leftover force or self-acceleration.
3. Compare slow, fast, distant, parked, repeated and re-entering pointers, including a swipe during a turn.
   Verify at most one response per encounter. Check old modes against 7477bb4. Water interactions can
   change the crab's path, so compare exact traces only where inputs and water are identical.
4. Show one uncut visit with quiet time on both sides, then a matched slow/fast comparison at normal
   brightness and speed. Review using Video Understanding. No app work or merge.
