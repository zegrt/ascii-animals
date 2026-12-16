# beach3f · Sketch cleanup

Done locally on board e9a5075. Work 19765792265085c969c67125aeb06a8c4eb123fa
compared with fbda640. Only the four files below and this report are committed.
The unchanged test and reference remain untracked. No push.

| Tools/beach-sketch | Before (bytes) | After (bytes) |
|---|---:|---:|
| crab-body.html | 92,242 | 88,899 |
| crab-mind.js | 41,218 | 41,175 |
| crab-flea.js | 9,417 | 9,409 |
| swash-test.html | 120,711 | 120,055 |

The painter consumes one cell before starting another. It now reuses eight
Float32 values (32 bytes, previously 131,072), keeping sample order and rounding.
Rows store primitive indices directly. Removed unused scratch storage, a dead
freeze read, duplicate startup fills and historical notes. Reused stalk offsets
and fall progress. Dye and debug onset now share breaker uniforms.

## Chrome parity

Headless Chrome 159.0.8154.60, local intercepted HTTP, fallback font on both.
Seed 7, DPR 1, 1800×1169, UI off, frozen clock, default warm-up, synchronous
test reads. Stepped and rendered at 60 simulation steps/s. Combined repeat
visits at high tide (600, 15 s), low (0, 1800×1012, 3 s), and no tide
(callManta at zero, 6 s). Standalone water with onset tracing (3 s), crab
with pointer sweep and flea drop (3 s), catch fixture (16 s after setup),
and explicit hungry stalk (3 s, pounce at 0.83 s, eat at 1 s).

Zero mismatches across 40 checkpoints (start, every 90 steps, end) for full
water floats and canvas PNG SHA-256. Serialized crab, mind and flea traces
matched every step, as did sampled visit state and onset fields. driveChecks
passed and a separate 360-step fixed-prey trace matched. Timed loops including
readbacks and tracing took 7.84 s before and 7.71 s after. Single runs exclude
startup and fixture setup. No live pacing, full tide or natural visit wait tested.

## Mechanics observed before editing · suggestions only

1. Test clamping y before choosing the diagonal. At high tide 3.78 s, strand
   aimed 16.6 cm from bottom from 30.3 cm out. goTo clipped to 29 cm, leaving
   21.5 cm sideways for 1.3 cm inland. At 10.45 s the clipped y even reversed
   direction by 4 mm. All stripY draws (10–17 cm) exceed the combined limit.
2. Test reassessing danger when a wave freeze expires. Both high-tide freezes
   fled. FREEZE with wave cause always calls FLEE at expiry, even if dry and
   clear. A hard push can interrupt earlier with TUMBLE. Other freezes resume.
3. Decide whether ordinary rest should allow wandering. REST has no timer
   transition to WANDER. Only AWAY starts it, and carryOn can resume it.
4. Keep the control solve. Arrival copies live water. During visits the same
   waves and legs advance without fin impulses, giving clearance ambient depth
   and drift alongside live depth. Flow debug also compares both fields.
   Keep separate RNG streams and the post-step curl used by dye.
