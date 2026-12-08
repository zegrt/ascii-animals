import Foundation

// Heap allocations counted through the system allocator's logging hook, for the checks that nothing allocates per
// step or frame once warm.


private typealias MallocLogger = @convention(c) (UInt32, UInt, UInt, UInt, UInt, UInt32) -> Void
nonisolated(unsafe) private let mallocCount: UnsafeMutablePointer<Int> = {
    let p = UnsafeMutablePointer<Int>.allocate(capacity: 1)
    p.pointee = 0
    return p
}()
@inline(never) private func mallocCounter() -> UnsafeMutablePointer<Int> { mallocCount }

// Only the thread that called `allocations` is counted, so a system thread allocating meanwhile can't fail a check.
// Set while counting: the counting thread, as a bit pattern.
nonisolated(unsafe) private let countingThread: UnsafeMutablePointer<UInt> = {
    let p = UnsafeMutablePointer<UInt>.allocate(capacity: 1)
    p.pointee = 0
    return p
}()

// Where counted allocations came from, kept without allocating (a fixed buffer, filled from the logger): the first
// `traceSlots` of them since the last `allocationSites()`, each with its thread and up to `traceDepth` return
// addresses. Read only to explain a failure; it changes no count.
private let traceSlots = 8, traceDepth = 24
nonisolated(unsafe) private let traceState: UnsafeMutablePointer<Int> = {
    // [0] traces kept, [1] logger busy, [2] seen on other threads (not counted), then per slot: main?, depth.
    let p = UnsafeMutablePointer<Int>.allocate(capacity: 3 + 2 * 8)
    p.initialize(repeating: 0, count: 3 + 2 * 8)
    return p
}()
nonisolated(unsafe) private let traceFrames: UnsafeMutablePointer<UnsafeMutableRawPointer?> = {
    let p = UnsafeMutablePointer<UnsafeMutableRawPointer?>.allocate(capacity: 8 * 24)
    p.initialize(repeating: nil, count: 8 * 24)
    return p
}()
@inline(never) private func noteAllocation() {
    let st = traceState
    let main = pthread_main_np() != 0
    let k = st[0]
    guard k < traceSlots, st[1] == 0 else { return }
    st[1] = 1
    st[3 + 2 * k] = main ? 1 : 0
    st[4 + 2 * k] = Int(backtrace(traceFrames + k * traceDepth, Int32(traceDepth)))
    st[0] = k + 1
    st[1] = 0
}
private let countingLogger: MallocLogger = { type, _, _, _, _, _ in
    guard type & 2 != 0 else { return }
    if UInt(bitPattern: pthread_self()) == countingThread.pointee {
        mallocCounter().pointee += 1
        noteAllocation()
    } else {
        traceState[2] += 1  // another thread's: a tally for the report, racy and never counted
    }
}

/// The allocations counted since the last call: where the first few were made (thread, then the frames past the
/// allocator, as symbol+offset), and how many other threads made meanwhile (not counted). Clears what it read.
func allocationSites() -> String {
    let st = traceState
    var out = "\(st[2]) on other threads (not counted)"
    for k in 0..<min(st[0], traceSlots) {
        out += "\n    allocation \(k + 1) (\(st[3 + 2 * k] == 1 ? "main thread" : "another thread")):"
        var shown = 0
        for f in 0..<st[4 + 2 * k] where shown < 10 {
            guard let pc = traceFrames[k * traceDepth + f] else { continue }
            var info = Dl_info()
            var name = "?"
            if dladdr(pc, &info) != 0, let sym = info.dli_sname {
                name = String(cString: sym) + "+\(Int(bitPattern: pc) - Int(bitPattern: info.dli_saddr))"
            }
            if name.contains("noteAllocation") || name.contains("countingLogger") || name.hasPrefix("malloc")
                || name.hasPrefix("_malloc") { continue }
            out += "\n      \(name)"
            shown += 1
        }
    }
    st[0] = 0
    st[2] = 0
    return out
}

/// Allocations seen since the last `allocationSites()` that were not counted (made on other threads); clears nothing.
func allocationsElsewhere() -> Int { traceState[2] }

/// Heap allocations `body` makes, or nil where the allocator can't be watched.
func allocations(_ body: () -> Void) -> Int? {
    guard let sym = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "malloc_logger") else { return nil }
    let slot = sym.assumingMemoryBound(to: MallocLogger?.self)
    guard slot.pointee == nil else { return nil }
    // Every global the logger reads is made now: made inside the logger, it would allocate there and recurse.
    _ = mallocCounter(); _ = traceState; _ = traceFrames
    mallocCount.pointee = 0
    countingThread.pointee = UInt(bitPattern: pthread_self())
    slot.pointee = countingLogger
    body()
    slot.pointee = nil
    countingThread.pointee = 0
    return mallocCount.pointee
}

// ── fixtures ──
