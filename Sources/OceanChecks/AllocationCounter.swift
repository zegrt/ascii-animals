import Foundation

// Heap allocations counted through the system allocator's logging hook, for the checks that nothing allocates per
// step or frame once warm. Only the thread that called `allocations` is counted, so a system thread allocating
// meanwhile can't fail a check.

private typealias MallocLogger = @convention(c) (UInt32, UInt, UInt, UInt, UInt, UInt32) -> Void

/// [0] the count, [1] the counting thread as a bit pattern (0: not counting).
nonisolated(unsafe) private let counter: UnsafeMutablePointer<UInt> = {
    let p = UnsafeMutablePointer<UInt>.allocate(capacity: 2)
    p.initialize(repeating: 0, count: 2)
    return p
}()

private let countingLogger: MallocLogger = { type, _, _, _, _, _ in
    if type & 2 != 0 && UInt(bitPattern: pthread_self()) == counter[1] { counter[0] += 1 }
}

/// Heap allocations `body` makes, or nil where the allocator can't be watched.
func allocations(_ body: () -> Void) -> Int? {
    guard let sym = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "malloc_logger") else { return nil }
    let slot = sym.assumingMemoryBound(to: MallocLogger?.self)
    guard slot.pointee == nil else { return nil }
    // Made now: made inside the logger, the global would allocate there and recurse.
    _ = counter
    counter[0] = 0
    counter[1] = UInt(bitPattern: pthread_self())
    slot.pointee = countingLogger
    body()
    slot.pointee = nil
    counter[1] = 0
    return Int(counter[0])
}
