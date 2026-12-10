import CoreGraphics
import CryptoKit
import Foundation
import Metal
import OceanKit

func wallpaperChecks() {
    let stills = URL(fileURLWithPath: "/tmp/ascii-animals-check/Stills", isDirectory: true)
    let a = WallpaperEntry(url: URL(fileURLWithPath: "/System/Library/Desktop Pictures/A.heic"), scaling: 3, allowClipping: true, fillColor: [0, 0, 0, 1])
    let b = WallpaperEntry(url: URL(fileURLWithPath: "/Users/me/Pictures/B.jpg"), scaling: nil, allowClipping: nil, fillColor: nil)
    /// Our file over A on display S.
    let ours = stills.appendingPathComponent(WallpaperMemory.fileName(display: "S", code: WallpaperMemory.code(for: a), slot: "A"))
    /// A memory as 3.0 (or ASCII Sharks) wrote it: the original it saved for each display.
    func saved(_ originals: [String: WallpaperEntry]) throws -> WallpaperMemory {
        try JSONDecoder().decode(WallpaperMemory.self, from: JSONEncoder().encode(["originals": originals]))
    }

    check("wallpaperMemoryIgnoresOwnStills") {
        var m = WallpaperMemory()
        try expect(m.nextStill(on: "S", over: WallpaperEntry(url: ours), stillsFolder: stills) != nil, "ours not applied")
        try expect(m.original(for: "S") == nil && m.covered.isEmpty, "recorded our own still as the person's")
    }
    check("wallpaperSymlinkedStillIsOurs") {
        // /tmp is a symlink to /private/tmp on macOS.
        var m = WallpaperMemory()
        let viaPrivate = URL(fileURLWithPath: "/private/tmp/ascii-animals-check/Stills").appendingPathComponent(ours.lastPathComponent)
        _ = m.nextStill(on: "S", over: WallpaperEntry(url: viaPrivate), stillsFolder: stills)
        try expect(m.original(for: "S") == nil && m.covered.isEmpty, "symlinked still recorded as the person's")
    }
    // Replaces wallpaperMemoryKeepsFirstOriginal (3.0 kept the first original and left any other picture alone).
    check("wallpaperEachOwnWallpaperGoesBack") {
        var m = WallpaperMemory()
        let overA: URL? = m.nextStill(on: "S", over: a, stillsFolder: stills)
        let overB: URL? = m.nextStill(on: "S", over: b, stillsFolder: stills)   // another Space, or the person's new pick
        guard let overA, let overB else { throw CheckFailure(detail: "a wallpaper of the person's got no still") }
        try expect(m.original(for: "S") == b, "B, seen last, isn't the display's wallpaper")
        try expect(m.under(WallpaperEntry(url: overA), on: "S", stillsFolder: stills) == a
                   && m.under(WallpaperEntry(url: overB), on: "S", stillsFolder: stills) == b,
                   "a still doesn't go back to the wallpaper it covers")
    }
    check("wallpaperSameOriginalApplies") {
        var m = WallpaperMemory()
        let first: URL? = m.nextStill(on: "S", over: a, stillsFolder: stills)
        try expect(first != nil && m.nextStill(on: "S", over: a, stillsFolder: stills) == first, "same original refused or given another file")
    }
    check("wallpaperRestoreOnlyWhereOurs") {
        var m = WallpaperMemory()
        _ = m.nextStill(on: "S", over: a, stillsFolder: stills)
        try expect(m.under(WallpaperEntry(url: ours), on: "S", stillsFolder: stills) == a, "no restore over our still")
        try expect(WallpaperMemory.showing(b, stillsFolder: stills) == .own(b) && m.under(b, on: "S", stillsFolder: stills) == nil,
                   "restored over a wallpaper of the person's")
    }
    // Replaces wallpaperRestoreForgets (a restore no longer forgets anything: each file names what it covers).
    check("wallpaperNewChoiceAfterRestoreIsTheirs") {
        var m = WallpaperMemory()
        guard let overA = m.nextStill(on: "S", over: a, stillsFolder: stills) else { throw CheckFailure(detail: "no still over A") }
        // Put back, then the person picks B.
        try expect(m.nextStill(on: "S", over: b, stillsFolder: stills) != nil, "new wallpaper refused after restore")
        try expect(m.original(for: "S") == b, "new wallpaper not taken as the person's")
        try expect(m.under(WallpaperEntry(url: overA), on: "S", stillsFolder: stills) == a, "a still left on another Space lost A")
    }
    // ASCII Sharks, force-quit, can leave its still up; it's never the user's own wallpaper.
    let sharksStills = URL(fileURLWithPath: "/tmp/ascii-animals-check/Sharks/Stills", isDirectory: true)
    let sharksStill = WallpaperEntry(url: sharksStills.appendingPathComponent("still-S-9.png"))
    check("wallpaperSharksStillIsNotTheUsers") {
        var m = WallpaperMemory()
        let none = ForeignStills(folder: sharksStills)
        // Nothing known under it: left alone (it can't be put back), never taken for the person's.
        try expect(m.nextStill(on: "S", over: sharksStill, stillsFolder: stills, foreign: none) == nil, "a still went over an unknown Sharks still")
        try expect(m.original(for: "S") == nil && m.covered.isEmpty, "Sharks' still recorded as the user's")
        // Without the foreign folder it would have been taken for the user's (the old behaviour).
        var old = WallpaperMemory()
        _ = old.nextStill(on: "S", over: sharksStill, stillsFolder: stills)
        try expect(old.original(for: "S") == sharksStill, "control: without Sharks' folder it is taken for the person's")
    }
    check("wallpaperSharksMemoryAdopted") {
        // What Sharks remembered under its still is what our still over it covers, and comes back on restore.
        let foreign = ForeignStills(folder: sharksStills, memory: try saved(["S": a]))
        var m = WallpaperMemory()
        guard let over = m.nextStill(on: "S", over: sharksStill, stillsFolder: stills, foreign: foreign) else {
            throw CheckFailure(detail: "not applied")
        }
        try expect(m.under(WallpaperEntry(url: over), on: "S", stillsFolder: stills, foreign: foreign) == a, "no restore to Sharks' original")
        // Never over a wallpaper the user chose, and Sharks' memory doesn't override ours.
        var mine = WallpaperMemory()
        _ = mine.nextStill(on: "S", over: b, stillsFolder: stills, foreign: foreign)
        _ = mine.nextStill(on: "S", over: sharksStill, stillsFolder: stills, foreign: foreign)
        try expect(mine.original(for: "S") == b, "our own original replaced")
        var fresh = WallpaperMemory()
        try expect(fresh.nextStill(on: "T", over: b, stillsFolder: stills, foreign: foreign) != nil, "first wallpaper refused")
        try expect(fresh.original(for: "T") == b, "the user's wallpaper not recorded")
    }
    check("wallpaperRestoresOverSharksStill") {
        let foreign = ForeignStills(folder: sharksStills, memory: try saved(["S": a]))
        let m = WallpaperMemory()
        try expect(m.under(sharksStill, on: "S", stillsFolder: stills, foreign: foreign) == a, "Sharks' still left up")
        try expect(m.under(b, on: "S", stillsFolder: stills, foreign: foreign) == nil, "restored over the user's wallpaper")
        try expect(m.under(sharksStill, on: "T", stillsFolder: stills, foreign: foreign) == nil, "invented an original")
    }
    check("wallpaperMemoryRoundTrips") {
        var m = WallpaperMemory()
        _ = m.nextStill(on: "S", over: a, stillsFolder: stills)
        _ = m.nextStill(on: "T", over: b, stillsFolder: stills)
        let back = try JSONDecoder().decode(WallpaperMemory.self, from: JSONEncoder().encode(m))
        try expect(back == m, "round trip changed memory")
        // A memory 3.0 wrote reads as its saved originals, and keeps them through a round trip.
        let old: WallpaperMemory = try saved(["S": a])
        let again = try JSONDecoder().decode(WallpaperMemory.self, from: JSONEncoder().encode(old))
        try expect(old.original(for: "S") == a && again == old, "3.0's original lost: \(String(describing: again.original(for: "S")))")
    }
}

// MARK: - r2: the person's own wallpaper always comes back (audit a1 finding 2; finding 10, wallpaper part)

/// A desktop with Spaces: each display has its own Spaces, one in view; reads and sets act on the Space in view.
/// Displays come and go (their Spaces keep their pictures), and read, set and remove can fail on demand.
final class FakeDesktop: DesktopImages {
    struct Failure: Error {}
    private var order: [String] = []
    private var spaces: [String: [WallpaperEntry]] = [:]
    private var inView: [String: Int] = [:]
    private(set) var attached: Set<String> = []
    private(set) var files: Set<URL> = []
    /// Displays whose picture can't be read.
    var unreadable: Set<String> = []
    /// Displays where setting a picture throws.
    var setFails: Set<String> = []
    /// Displays where setting a picture says yes but nothing changes.
    var setIgnored: Set<String> = []
    /// Displays where setting a picture throws after it took effect (or, with `setIgnored`, after doing nothing).
    var setThrowsAfter: Set<String> = []
    /// Runs inside each set that gets as far as the picture (before `setThrowsAfter` throws).
    var onSet: ((String) -> Void)?
    var removeFails = false
    /// Listing a stills folder throws.
    var listFails = false
    /// s1b, delayed landing: on these displays a set shows on read only from the Nth read after it (macOS lands a set
    /// about 0.3 s after the call). Until then the Space shows what it showed.
    var landsAfterReads: [String: Int] = [:]
    /// s1b, delayed landing: on these displays a set shows only once this much (fake) time has passed in `pause`.
    var landsAfterSeconds: [String: TimeInterval] = [:]
    /// Sets not landed yet, by display: the Space, the picture, reads to go and the fake time it lands at.
    private var landing: [String: (space: Int, entry: WallpaperEntry, reads: Int, at: TimeInterval)] = [:]
    /// The fake time `pause` waited in all (never a real wait), and the number of pauses.
    private(set) var waited: TimeInterval = 0
    private(set) var pauses: Int = 0
    /// Work `later` was asked to run, not run yet (`runLater` runs it).
    private(set) var deferred: [(after: TimeInterval, work: () -> Void)] = []

    /// A display with `spaces` Spaces, each showing `picture`, the first in view.
    func attach(_ display: String, spaces count: Int = 1, showing picture: WallpaperEntry) {
        if spaces[display] == nil {
            order.append(display)
            spaces[display] = [WallpaperEntry](repeating: picture, count: count)
            inView[display] = 0
        }
        attached.insert(display)
    }
    func detach(_ display: String) { attached.remove(display) }
    func reattach(_ display: String) { attached.insert(display) }
    func view(space: Int, on display: String) { inView[display] = space }
    func picture(on display: String, space: Int) -> WallpaperEntry { spaces[display]![space] }
    /// The renderer wrote a still.
    func write(_ url: URL) { files.insert(url.standardizedFileURL) }
    func exists(_ url: URL) -> Bool { files.contains(url.standardizedFileURL) }

    var displays: [String] { order.filter { attached.contains($0) } }
    /// Double check recheck: the next read on these displays returns this instead (a read caught mid-landing: the
    /// photo read before a set landed, its options after), once.
    var tornRead: [String: WallpaperEntry] = [:]
    func current(on display: String) -> WallpaperEntry? {
        guard attached.contains(display), !unreadable.contains(display), let s = inView[display] else { return nil }
        if let torn = tornRead.removeValue(forKey: display) { return torn }
        if var l = landing[display] {
            l.reads -= 1
            if l.reads <= 0 && waited >= l.at {
                spaces[display]![l.space] = l.entry
                landing[display] = nil
            } else {
                landing[display] = l
            }
        }
        return spaces[display]?[s]
    }
    func set(_ entry: WallpaperEntry, on display: String) throws {
        guard attached.contains(display), !setFails.contains(display), let s = inView[display] else { throw Failure() }
        if !setIgnored.contains(display) {
            let reads: Int = landsAfterReads[display] ?? 0
            let delay: TimeInterval = landsAfterSeconds[display] ?? 0
            if reads > 0 || delay > 0 {
                landing[display] = (space: s, entry: entry, reads: reads, at: waited + delay)
            } else {
                spaces[display]![s] = entry
            }
        }
        onSet?(display)
        if setThrowsAfter.contains(display) { throw Failure() }
    }
    func stillFiles(in folder: URL) throws -> [URL] {
        if listFails { throw Failure() }
        return files.filter { WallpaperMemory.isOurs($0, stillsFolder: folder) }.sorted { $0.path < $1.path }
    }
    func removeFile(_ url: URL) throws {
        if removeFails { throw Failure() }
        files.remove(url.standardizedFileURL)
    }
    /// Fake time: nothing really waits.
    func pause(_ seconds: TimeInterval) {
        waited += seconds
        pauses += 1
    }
    func later(_ seconds: TimeInterval, _ work: @escaping () -> Void) { deferred.append((after: seconds, work: work)) }
    /// Runs the deferred work, its delay passing in fake time first.
    func runLater() {
        let due: [(after: TimeInterval, work: () -> Void)] = deferred
        deferred = []
        for d in due {
            waited += d.after
            d.work()
        }
    }
}

func wallpaperKeeperChecks() {
    let stills = URL(fileURLWithPath: "/tmp/ascii-animals-check/Stills", isDirectory: true)
    let a = WallpaperEntry(url: URL(fileURLWithPath: "/System/Library/Desktop Pictures/A.heic"), scaling: 3, allowClipping: true, fillColor: [0, 0, 0, 1])
    let b = WallpaperEntry(url: URL(fileURLWithPath: "/Users/me/Pictures/B.jpg"), scaling: nil, allowClipping: nil, fillColor: nil)

    func keeper(_ desk: FakeDesktop, _ memory: WallpaperMemory = WallpaperMemory()) -> WallpaperKeeper {
        WallpaperKeeper(memory: memory, stillsFolder: stills, desktop: desk)
    }
    func isStill(_ e: WallpaperEntry) -> Bool { WallpaperMemory.isOurs(e.url, stillsFolder: stills) }
    /// What the app does when a look changes: render (here: write) a still and put it up.
    @discardableResult
    func applyStill(_ k: WallpaperKeeper, _ desk: FakeDesktop, on display: String) -> URL? {
        guard k.mayApply(on: display) else { return nil }
        let url: URL = k.newStill(for: display)
        desk.write(url)
        return k.commit(url, on: display) ? url : nil
    }
    /// A memory as 3.0 wrote it: the original it saved for each display, no more.
    func legacy(_ originals: [String: WallpaperEntry]) throws -> WallpaperMemory {
        try JSONDecoder().decode(WallpaperMemory.self, from: JSONEncoder().encode(["originals": originals]))
    }
    /// A 3.0 still (`still-<display>-<milliseconds>.png`) left up on a Space.
    func legacyStill(_ desk: FakeDesktop, on display: String, space: Int, millis: Int) throws -> URL {
        let url: URL = stills.appendingPathComponent("still-\(display)-\(millis).png")
        desk.write(url)
        desk.view(space: space, on: display)
        try desk.set(WallpaperKeeper.stillEntry(url), on: display)
        return url
    }

    // 1. The original is never overwritten by our own still: a second restore can't forget it.
    // (Rebuilt: the keeper names the files, `<display>-<code>-<A|B>.png`.)
    check("wallpaperOriginalSurvivesASecondRestore") {
        let desk = FakeDesktop()
        desk.attach("S", spaces: 2, showing: a)
        let k = keeper(desk)
        applyStill(k, desk, on: "S")
        desk.view(space: 1, on: "S")
        applyStill(k, desk, on: "S")   // a look change on Space 2
        k.restoreAll()   // quit, on Space 2
        try expect(desk.picture(on: "S", space: 1) == a, "Space 2 not restored")
        // Next launch, matching on, Space 1 in view: still showing our still from last time.
        desk.view(space: 0, on: "S")
        applyStill(k, desk, on: "S")
        let out: RestoreOutcome = k.restoreAll()   // quit again
        let back: WallpaperEntry = desk.picture(on: "S", space: 0)
        try expect(back == a, "Space 1 kept the habitat after the second restore: \(back.url.lastPathComponent); \(out)")
    }

    // 2. A still on show is never deleted. (Rebuilt: no file is ever deleted; no per-still records.)
    check("wallpaperStillInUseIsNotDeleted") {
        let desk = FakeDesktop()
        desk.attach("S", spaces: 5, showing: a)
        let k = keeper(desk)
        var put: [URL] = []
        for space in 0..<5 {
            desk.view(space: space, on: "S")
            if let url = applyStill(k, desk, on: "S") { put.append(url) }
        }
        try expect(put.count == 5, "only \(put.count) of 5 stills went up")
        desk.view(space: 0, on: "S")
        applyStill(k, desk, on: "S")   // a look change on Space 1 writes the other file
        for space in 0..<5 {
            let shown: WallpaperEntry = desk.picture(on: "S", space: space)
            try expect(desk.exists(shown.url), "Space \(space + 1) shows \(shown.url.lastPathComponent), which was deleted")
        }
        let out: RestoreOutcome = k.restoreAll()
        try expect(out.restored == ["S"] && desk.picture(on: "S", space: 0) == a, "Space 1 not restored: \(out)")

        // Upgrading from 3.0: its stills may be up on other Spaces.
        let old = FakeDesktop()
        old.attach("S", spaces: 5, showing: a)
        for space in 0..<5 { _ = try legacyStill(old, on: "S", space: space, millis: 1_700_000_000_000 + space) }
        let k2 = keeper(old, try legacy(["S": a]))
        old.view(space: 0, on: "S")
        applyStill(k2, old, on: "S")
        for space in 1..<5 {
            let shown: WallpaperEntry = old.picture(on: "S", space: space)
            try expect(old.exists(shown.url), "after the upgrade, Space \(space + 1)'s still \(shown.url.lastPathComponent) was deleted")
        }
        old.view(space: 3, on: "S")
        let up: RestoreOutcome = k2.restoreAll()
        try expect(up.restored == ["S"] && old.picture(on: "S", space: 3) == a, "a 3.0 still not restored: \(up)")
    }

    // 3. Recovery material stays until a restore is verified; uninstall keeps it and says so when a restore failed.
    check("wallpaperRecoveryKeptUntilRestoreVerified") {
        // a. Setting says yes but nothing changes: not restored, original and still kept.
        let desk = FakeDesktop()
        desk.attach("S", showing: a)
        let k = keeper(desk)
        guard let still = applyStill(k, desk, on: "S") else { throw CheckFailure(detail: "no still went up") }
        desk.setIgnored = ["S"]
        let ignored: RestoreOutcome = k.restoreAll()
        try expect(ignored.failed == ["S"] && ignored.restored.isEmpty, "an unchanged picture counted as restored: \(ignored)")
        try expect(desk.exists(still), "the still in use was deleted after a failed restore")
        desk.setIgnored = []
        let retry: RestoreOutcome = k.restoreAll()
        try expect(retry.restored == ["S"] && desk.picture(on: "S", space: 0) == a, "the original was forgotten after a failed restore: \(retry)")

        // b. Uninstall with one display failing (set throws) and one unreadable: keep the material, say so.
        let desk2 = FakeDesktop()
        desk2.attach("S", showing: a)
        desk2.attach("T", showing: b)
        desk2.attach("U", showing: a)
        let k2 = keeper(desk2)
        applyStill(k2, desk2, on: "S")
        applyStill(k2, desk2, on: "T")
        applyStill(k2, desk2, on: "U")
        desk2.setFails = ["S"]
        desk2.unreadable = ["U"]
        let out: RestoreOutcome = k2.restoreAll()
        try expect(out.restored == ["T"], "restored: \(out.restored)")
        try expect(Set(out.failed) == ["S", "U"], "a failed or unreadable display not reported: \(out.failed)")
        try expect(out.keepsRecovery, "uninstall would delete the stills and the memory after a failed restore")
        // (Rebuilt: uninstall says the brief's sentence; it no longer names the picture.)
        let note: String = WallpaperKeeper.uninstallNote(stillsFolder: stills)
        try expect(note == "If a desktop still shows the animals, choose your wallpaper in System Settings, then delete this folder: \(stills.path).",
                   "uninstall says: \(note)")
        try expect(k2.memory.original(for: "S") == a, "the original was forgotten")

        // c. Everything verified on the Space in view: nothing failed, and the still stays for a Space not in view.
        // (Rebuilt: a clean restore no longer deletes the stills.)
        let desk3 = FakeDesktop()
        desk3.attach("S", spaces: 2, showing: a)
        let k3 = keeper(desk3)
        guard let shown = applyStill(k3, desk3, on: "S") else { throw CheckFailure(detail: "no still went up") }
        desk3.view(space: 1, on: "S")
        try desk3.set(WallpaperKeeper.stillEntry(shown), on: "S")   // a Space not in view shows it too
        desk3.view(space: 0, on: "S")
        let clean: RestoreOutcome = k3.restoreAll()
        try expect(clean.restored == ["S"] && clean.failed.isEmpty && !clean.keepsRecovery, "a verified restore failed: \(clean)")
        try expect(desk3.exists(shown), "a clean restore deleted the still a Space not in view shows")
        desk3.view(space: 1, on: "S")
        k3.reconcile(matching: false)
        try expect(desk3.picture(on: "S", space: 1) == a, "the Space not in view didn't get A back on its visit")
    }

    // 4. A display that comes back gets its picture back.
    check("wallpaperDisplayBackGetsItsPicture") {
        let desk = FakeDesktop()
        desk.attach("S", showing: a)
        desk.attach("T", showing: b)
        let k = keeper(desk)
        applyStill(k, desk, on: "S")
        applyStill(k, desk, on: "T")
        desk.detach("T")
        k.restoreAll()   // matching turned off with T unplugged
        try expect(desk.picture(on: "S", space: 0) == a, "S not restored")
        try expect(isStill(desk.picture(on: "T", space: 0)), "control: T kept the still while unplugged")
        desk.reattach("T")
        k.reconcile(matching: false)   // the display comes back
        let back: WallpaperEntry = desk.picture(on: "T", space: 0)
        try expect(back == b, "T came back still showing \(back.url.lastPathComponent)")
        // And after a restart: a fresh keeper on the saved memory, matching off.
        let desk2 = FakeDesktop()
        desk2.attach("T", showing: b)
        let k2 = keeper(desk2)
        applyStill(k2, desk2, on: "T")
        let saved: WallpaperMemory = k2.memory   // killed here: no restore
        let k3 = keeper(desk2, saved)
        k3.reconcile(matching: false)   // launch
        try expect(desk2.picture(on: "T", space: 0) == b, "a restart with matching off left the still up")
    }

    // 5. Still files are unique per display and covered wallpaper, and a refresh never writes the file in view.
    // (Replaces wallpaperStillNamesAreUnique: a new name per still is what the rebuild reverses.)
    check("wallpaperStillFilesAreUniquePerDisplay") {
        let desk = FakeDesktop()
        desk.attach("S", spaces: 2, showing: a)
        desk.view(space: 1, on: "S")
        try desk.set(b, on: "S")
        desk.attach("T", showing: a)
        let k = keeper(desk)
        var names: Set<String> = []
        for i in 0..<10 {
            desk.view(space: i % 2, on: "S")
            for display in ["S", "T"] {
                let before: WallpaperEntry? = desk.current(on: display)
                guard let url = applyStill(k, desk, on: display) else { throw CheckFailure(detail: "no still on \(display)") }
                try expect(before.map { !WallpaperMemory.same($0.url, url) } ?? true, "a refresh rewrote the file in view: \(url.lastPathComponent)")
                names.insert(url.lastPathComponent)
            }
        }
        try expect(names.count == 6, "\(names.count) files for 3 covered wallpapers (S: A and B; T: A)")
        try expect(names.allSatisfy { ($0.hasPrefix("S-") || $0.hasPrefix("T-")) && $0.hasSuffix(".png") }, "a name lost the display or the type")
    }

    // Control: the everyday path (apply, look change, quit) puts the picture back with its options.
    check("wallpaperEverydayRoundTrip") {
        let desk = FakeDesktop()
        desk.attach("S", showing: b)
        let k = keeper(desk)
        applyStill(k, desk, on: "S")
        applyStill(k, desk, on: "S")
        try expect(isStill(desk.picture(on: "S", space: 0)), "no still up")
        let out: RestoreOutcome = k.restoreAll()
        try expect(out.restored == ["S"] && out.failed.isEmpty && desk.picture(on: "S", space: 0) == b, "not restored: \(out)")
        // The user's own picture is never touched by a restore.
        let again: RestoreOutcome = k.restoreAll()
        try expect(again.restored.isEmpty && again.failed.isEmpty, "restored over the user's own picture: \(again)")
    }

    // MARK: fix round 1 (review-r2 @ e004c95)

    // F1 (finding 1). An adopted 3.0 still puts back the picture saved for its display when it was adopted, never
    // what the display's original became later.
    check("wallpaperAdoptedStillKeepsItsOriginal") {
        let desk = FakeDesktop()
        desk.attach("S", spaces: 3, showing: a)
        _ = try legacyStill(desk, on: "S", space: 0, millis: 1_700_000_000_000)
        _ = try legacyStill(desk, on: "S", space: 1, millis: 1_700_000_000_001)
        desk.view(space: 2, on: "S")
        try desk.set(b, on: "S")   // the person's own B on Space 3
        let k = keeper(desk, try legacy(["S": a]))
        desk.view(space: 0, on: "S")
        k.restoreAll()
        try expect(desk.picture(on: "S", space: 0) == a, "Space 1 not restored")
        desk.view(space: 2, on: "S")
        try expect(applyStill(k, desk, on: "S") != nil, "no still went up over B")
        desk.view(space: 1, on: "S")
        k.restoreAll()
        let back: WallpaperEntry = desk.picture(on: "S", space: 1)
        try expect(back == a, "Space 2's 3.0 still was put back to \(back.url.lastPathComponent), not A")
        // No original known for its display (3.0 forgot it): the still stays, and the restore says it failed.
        let lost = FakeDesktop()
        lost.attach("S", showing: a)
        let kept: URL = try legacyStill(lost, on: "S", space: 0, millis: 1_700_000_000_002)
        let k2 = keeper(lost, try legacy([:]))
        let out: RestoreOutcome = k2.restoreAll()
        try expect(out.failed == ["S"] && out.keepsRecovery && lost.exists(kept), "a still with no known original: \(out)")
    }

    // F2 (finding 2). A stills folder that can't be read isn't empty: adoption waits, is retried before anything is
    // deleted, and uninstall keeps recovery while it waits.
    // (Rebuilt: the keeper never lists or deletes; its adoption record, `predatesStillRecords`, is gone.)
    check("wallpaperFailedFolderReadIsNotEmpty") {
        let desk = FakeDesktop()
        desk.attach("S", spaces: 2, showing: a)
        let hidden: URL = try legacyStill(desk, on: "S", space: 1, millis: 1_700_000_000_000)
        desk.view(space: 0, on: "S")
        desk.listFails = true
        let k = keeper(desk, try legacy(["S": a]))
        applyStill(k, desk, on: "S")
        desk.listFails = false
        applyStill(k, desk, on: "S")
        try expect(desk.exists(hidden), "Space 2's 3.0 still was deleted after the folder failed to read once")
        // A restore while the folder still can't be read: Space 2's still stays and goes back to A on its visit.
        desk.listFails = true
        k.restoreAll()
        try expect(desk.exists(hidden), "a restore with the stills folder unread deleted Space 2's 3.0 still")
        desk.view(space: 1, on: "S")
        k.reconcile(matching: false)
        try expect(desk.picture(on: "S", space: 1) == a, "Space 2's 3.0 still didn't go back to A")
        // (Fix round, review-r2-r2 finding 3: the unread-folder uninstall assertion, back in the new model.)
        // Uninstall while the Stills folder can't be read: the folder stays, and the restore data with it, so a
        // reinstall still puts A back under Space 2's 3.0 still.
        try unreadFolderKeepsRestoreData()
    }
    func unreadFolderKeepsRestoreData() throws {
        let fm: FileManager = .default
        let root: URL = wallpaperScratch("unread")
        defer { try? fm.removeItem(at: root) }
        let folder: URL = root.appendingPathComponent("Stills", isDirectory: true)
        try fm.createDirectory(at: folder, withIntermediateDirectories: true)
        let hidden: URL = folder.appendingPathComponent("still-S-1700000000000.png")
        try wallpaperTouch(hidden)
        let settings: Data = try JSONEncoder().encode(try legacy(["S": a]))
        let data: RestoreData = RestoreData.resolve(settings: settings, sharksOwn: nil, sharksCopy: nil, stillsFolder: folder)
        try fm.setAttributes([.posixPermissions: 0o000], ofItemAtPath: folder.path)
        let kept: RestoreData.Kept = data.keepOnUninstall(stillsFolder: folder, sharksStills: root.appendingPathComponent("Sharks"))
        try fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: folder.path)
        try expect(kept.folder, "uninstall would delete a Stills folder it couldn't read")
        let left: Data? = kept.keepsSettings ? settings : nil   // the settings are gone unless uninstall kept them
        let again: RestoreData = RestoreData.resolve(settings: left, sharksOwn: nil, sharksCopy: nil, stillsFolder: folder)
        let under: WallpaperEntry? = again.memory.under(WallpaperKeeper.stillEntry(hidden), on: "S", stillsFolder: folder)
        try expect(under == a, "after uninstall with the Stills folder unread, a reinstall can't put A back: \(kept)")
    }

    // F3 (finding 3). Under an ASCII Sharks still, Sharks' own original comes back, not an Animals original from
    // another Space; and its copied memory stays while a Sharks still is unresolved.
    let sharksStills = URL(fileURLWithPath: "/tmp/ascii-animals-check/Sharks/Stills", isDirectory: true)
    // (Rebuilt: no direct `restoreTarget`; the controls on uninstall's keep-or-discard decision go, since uninstall
    // keeps the Stills folder whenever it holds a file.)
    check("wallpaperSharksUpgraderKeepsSharksOriginal") {
        let copy = ForeignStills(folder: sharksStills, memory: try legacy(["S": a]))
        let sharksStill: URL = sharksStills.appendingPathComponent("still-S-1690000000000.png")
        let desk = FakeDesktop()
        desk.attach("S", spaces: 2, showing: b)   // B: the person's own on Space 1
        desk.write(sharksStill)
        desk.view(space: 1, on: "S")
        try desk.set(WallpaperKeeper.stillEntry(sharksStill), on: "S")   // Sharks, force-quit, left it on Space 2
        let k = WallpaperKeeper(memory: WallpaperMemory(), stillsFolder: stills, foreign: copy, desktop: desk)
        desk.view(space: 0, on: "S")
        applyStill(k, desk, on: "S")   // Animals covers B on Space 1
        desk.view(space: 1, on: "S")
        try expect(applyStill(k, desk, on: "S") != nil, "no still over the Sharks still")
        k.restoreAll()
        let back: WallpaperEntry = desk.picture(on: "S", space: 1)
        try expect(back == a, "Space 2 got \(back.url.lastPathComponent) instead of Sharks' original A")

        // A Sharks still on a Space not in view, no Animals memory: it stays, and goes back to A on its visit.
        let desk2 = FakeDesktop()
        desk2.attach("S", spaces: 2, showing: b)
        desk2.write(sharksStill)
        desk2.view(space: 1, on: "S")
        try desk2.set(WallpaperKeeper.stillEntry(sharksStill), on: "S")
        desk2.view(space: 0, on: "S")
        let k2 = WallpaperKeeper(memory: WallpaperMemory(), stillsFolder: stills, foreign: copy, desktop: desk2)
        let out: RestoreOutcome = k2.restoreAll()
        try expect(out.restored.isEmpty && out.failed.isEmpty && desk2.picture(on: "S", space: 0) == b, "the person's B was touched: \(out)")
        try expect(desk2.exists(sharksStill), "the Sharks still was deleted")
        let k3 = WallpaperKeeper(memory: k2.memory, stillsFolder: stills, foreign: copy, desktop: desk2)   // next launch
        desk2.view(space: 1, on: "S")
        k3.reconcile(matching: false)
        try expect(desk2.picture(on: "S", space: 1) == a, "the hidden Sharks still didn't go back to Sharks' A")
        // (Fix round, review-r2-r2 finding 3: the sole-copy retention assertion, back in the new model.)
        // Uninstall with a Sharks still on a Space not in view, no stills of ours and only the hand-over's copy of
        // Sharks' memory: the copy stays with the Stills folder, and a reinstall puts A back on the visit.
        try soleSharksCopyKept(try JSONEncoder().encode(copy.memory))
    }
    func soleSharksCopyKept(_ copy: Data) throws {
        let fm: FileManager = .default
        let root: URL = wallpaperScratch("sole-copy")
        defer { try? fm.removeItem(at: root) }
        let ours: URL = root.appendingPathComponent("Animals/Stills", isDirectory: true)
        let theirs: URL = root.appendingPathComponent("Sharks/Stills", isDirectory: true)
        try fm.createDirectory(at: ours, withIntermediateDirectories: true)
        try fm.createDirectory(at: theirs, withIntermediateDirectories: true)
        let still: URL = theirs.appendingPathComponent("still-S-1690000000000.png")
        try wallpaperTouch(still)
        let data: RestoreData = RestoreData.resolve(settings: nil, sharksOwn: nil, sharksCopy: copy, stillsFolder: ours)
        let kept: RestoreData.Kept = data.keepOnUninstall(stillsFolder: ours, sharksStills: theirs)
        try expect(kept.folder, "uninstall would discard the only copy of Sharks' original: \(kept)")
        let desk = FakeDesktop()
        desk.attach("S", spaces: 2, showing: b)
        desk.view(space: 1, on: "S")
        try desk.set(WallpaperKeeper.stillEntry(still), on: "S")
        let again: RestoreData = RestoreData.resolve(settings: nil, sharksOwn: nil, sharksCopy: kept.keepsSettings ? copy : nil,
                                                     stillsFolder: ours)   // the reinstall: the settings are gone
        let k = WallpaperKeeper(memory: again.memory, stillsFolder: ours,
                                foreign: ForeignStills(folder: theirs, memory: again.sharks ?? WallpaperMemory()), desktop: desk)
        k.reconcile(matching: false)   // the visit
        let back: WallpaperEntry = desk.picture(on: "S", space: 1)
        try expect(back == a, "after uninstall and a reinstall, the hidden Sharks still went to \(back.url.lastPathComponent), not A")
        // Control: no Sharks still left and no stills of ours: nothing to keep, the folder goes.
        try fm.removeItem(at: still)
        let empty: URL = root.appendingPathComponent("Empty/Stills", isDirectory: true)
        try fm.createDirectory(at: empty, withIntermediateDirectories: true)
        try expect(!data.keepOnUninstall(stillsFolder: empty, sharksStills: theirs).folder, "kept an empty Stills folder with no Sharks still left")
    }

    // F4 (finding 5). A set that throws is read back before anything is deleted.
    // (Rebuilt: no per-still records to keep; the control no longer expects the unselected file deleted.)
    check("wallpaperSetThatThrowsIsReadBack") {
        // It threw after selecting the still: the still is up, so its file stays, and the picture comes back.
        let desk = FakeDesktop()
        desk.attach("S", showing: a)
        desk.setThrowsAfter = ["S"]
        let k = keeper(desk)
        try expect(k.mayApply(on: "S"), "not applied")
        let still: URL = k.newStill(for: "S")
        desk.write(still)
        k.commit(still, on: "S")
        let shown: WallpaperEntry = desk.picture(on: "S", space: 0)
        try expect(WallpaperMemory.same(shown.url, still), "control: the fake shows the still")
        try expect(desk.exists(still), "the still a throwing set selected was deleted")
        desk.setThrowsAfter = []
        k.restoreAll()
        try expect(desk.picture(on: "S", space: 0) == a, "not restored after a set that threw")
        // It threw and the result can't be read: the file stays, and the picture comes back once readable.
        let desk2 = FakeDesktop()
        desk2.attach("S", showing: a)
        desk2.setThrowsAfter = ["S"]
        desk2.onSet = { desk2.unreadable.insert($0) }
        let k2 = keeper(desk2)
        _ = k2.mayApply(on: "S")
        let still2: URL = k2.newStill(for: "S")
        desk2.write(still2)
        k2.commit(still2, on: "S")
        try expect(desk2.exists(still2), "a still whose set threw and can't be read back was dropped")
        desk2.onSet = nil
        desk2.setThrowsAfter = []
        desk2.unreadable = []
        k2.restoreAll()
        try expect(desk2.picture(on: "S", space: 0) == a, "not restored after a set that threw and couldn't be read back")
        // Control: it threw before selecting anything: not up, the person's picture untouched.
        let desk3 = FakeDesktop()
        desk3.attach("S", showing: a)
        desk3.setFails = ["S"]
        let k3 = keeper(desk3)
        _ = k3.mayApply(on: "S")
        let still3: URL = k3.newStill(for: "S")
        desk3.write(still3)
        try expect(!k3.commit(still3, on: "S") && desk3.picture(on: "S", space: 0) == a, "a still that was never selected counted as up")
    }

    // F5 (finding 6). Once uninstall begins, no still goes up and nothing reconciles.
    check("wallpaperNothingChangesOnceUninstallBegins") {
        let desk = FakeDesktop()
        desk.attach("S", showing: a)
        desk.attach("T", showing: b)
        let k = keeper(desk)
        applyStill(k, desk, on: "S")
        _ = k.mayApply(on: "T")
        let rendering: URL = k.newStill(for: "T")   // still rendering when uninstall starts
        desk.write(rendering)
        k.beginUninstall()
        let out: RestoreOutcome = k.restoreAll()
        try expect(out.restored == ["S"], "uninstall's restore: \(out)")
        let late: URL? = applyStill(k, desk, on: "S")
        try expect(late == nil && desk.picture(on: "S", space: 0) == a, "a look change during uninstall put a still up")
        let committed: Bool = k.commit(rendering, on: "T")
        try expect(!committed && desk.picture(on: "T", space: 0) == b, "a still rendered before uninstall went up after it")
        try expect(k.reconcile(matching: false) == nil, "a reconcile ran during uninstall")
    }

    // "Show on all Spaces" is unproven: a still's file stays after a replacement or a restore, even a clean one.
    // (Rebuilt: a clean restore no longer deletes the files.)
    check("wallpaperReplacedStillFileKept") {
        let desk = FakeDesktop()
        desk.attach("S", showing: a)
        let k = keeper(desk)
        guard let first = applyStill(k, desk, on: "S") else { throw CheckFailure(detail: "no still went up") }
        guard let second = applyStill(k, desk, on: "S") else { throw CheckFailure(detail: "no second still") }
        try expect(desk.exists(first), "the replaced still's file was deleted; another Space may show it")
        desk.attach("T", showing: b)
        guard let third = applyStill(k, desk, on: "T") else { throw CheckFailure(detail: "no still on T") }
        desk.setFails = ["T"]
        let partial: RestoreOutcome = k.restoreAll()
        try expect(partial.restored == ["S"] && desk.exists(second) && desk.exists(third), "a file went before everything was back: \(partial)")
        desk.setFails = []
        let clean: RestoreOutcome = k.restoreAll()
        try expect(clean.restored == ["T"] && !clean.keepsRecovery, "not all back: \(clean)")
        let left: [URL] = try desk.stillFiles(in: stills)
        try expect(left.count == 3, "a clean restore left \(left.count) of the 3 stills")
    }

    // MARK: rebuild on the root fix (briefs/r2.md "Rebuild on the root fix", go 2026-11-27)

    /// A refresh as the app runs it: plan, render (here: write), put up. Returns the file written, if any.
    func refresh(_ k: WallpaperKeeper, _ desk: FakeDesktop, on display: String) -> URL? {
        guard k.mayApply(on: display) else { return nil }
        let url: URL = k.newStill(for: display)
        desk.write(url)
        k.commit(url, on: display)
        return url
    }
    func gone(_ desk: FakeDesktop, _ written: [URL]) -> [String] {
        written.filter { !desk.exists($0) }.map { $0.lastPathComponent }
    }

    // R1. No file is deleted by a refresh, a restore, a failed read or uninstall.
    func noFileIsDeleted() throws {
        let desk = FakeDesktop()
        desk.attach("S", spaces: 2, showing: a)
        let k = keeper(desk)
        var written: [URL] = []
        for _ in 0..<3 { if let u = refresh(k, desk, on: "S") { written.append(u) } }
        try expect(gone(desk, written).isEmpty, "a refresh deleted \(gone(desk, written))")
        desk.setIgnored = ["S"]   // a set that says yes and changes nothing
        if let u = refresh(k, desk, on: "S") { written.append(u) }
        desk.setIgnored = []
        try expect(gone(desk, written).isEmpty, "a refresh whose set didn't take deleted \(gone(desk, written))")
        k.restoreAll()   // quit
        try expect(gone(desk, written).isEmpty, "a restore deleted \(gone(desk, written))")
        if let u = refresh(k, desk, on: "S") { written.append(u) }
        desk.unreadable = ["S"]
        _ = refresh(k, desk, on: "S")
        k.restoreAll()
        desk.unreadable = []
        desk.listFails = true
        if let u = refresh(k, desk, on: "S") { written.append(u) }
        desk.listFails = false
        try expect(gone(desk, written).isEmpty, "a failed read deleted \(gone(desk, written))")
        k.beginUninstall()
        k.restoreAll()
        try expect(gone(desk, written).isEmpty, "uninstall deleted \(gone(desk, written))")
        try expect(desk.picture(on: "S", space: 0) == a, "uninstall didn't put A back on the Space in view")
    }
    check("wallpaperNoFileIsDeleted", noFileIsDeleted)

    // R2. The folder holds at most two files per display per covered wallpaper after 100 refreshes.
    func atMostTwoFilesPerCoveredWallpaper() throws {
        let desk = FakeDesktop()
        desk.attach("S", spaces: 2, showing: a)
        desk.view(space: 1, on: "S")
        try desk.set(b, on: "S")   // S covers A on Space 1 and B on Space 2
        desk.attach("T", showing: b)   // T covers B
        let k = keeper(desk)
        for i in 0..<100 {
            desk.view(space: i % 2, on: "S")
            _ = refresh(k, desk, on: "S")
            _ = refresh(k, desk, on: "T")
        }
        let files: [URL] = try desk.stillFiles(in: stills)
        try expect(files.count <= 6, "100 refreshes left \(files.count) files for 3 covered wallpapers")
        try expect(isStill(desk.picture(on: "S", space: 0)) && isStill(desk.picture(on: "S", space: 1))
                   && isStill(desk.picture(on: "T", space: 0)), "a Space didn't get the habitat")
    }
    check("wallpaperAtMostTwoFilesPerCoveredWallpaper", atMostTwoFilesPerCoveredWallpaper)

    // R3. A hidden Space's still restores to its own covered wallpaper on visit.
    func hiddenSpaceRestoresOnVisit() throws {
        let c = WallpaperEntry(url: URL(fileURLWithPath: "/Users/me/Pictures/C.png"), scaling: 1, allowClipping: false, fillColor: nil)
        // The same still on two Spaces (a still on show elsewhere, or "Show on all Spaces"), both over A.
        let desk = FakeDesktop()
        desk.attach("S", spaces: 2, showing: a)
        let k = keeper(desk)
        guard let x = refresh(k, desk, on: "S") else { throw CheckFailure(detail: "no still went up") }
        desk.view(space: 1, on: "S")
        try desk.set(WallpaperKeeper.stillEntry(x), on: "S")
        desk.view(space: 0, on: "S")
        k.restoreAll()   // matching off on Space 1
        try desk.set(c, on: "S")   // the person picks C there
        _ = refresh(k, desk, on: "S")   // matching on again
        k.restoreAll()   // and off
        try expect(desk.picture(on: "S", space: 0) == c, "Space 1 didn't get C back")
        desk.view(space: 1, on: "S")
        k.reconcile(matching: false)   // a visit
        let back: WallpaperEntry = desk.picture(on: "S", space: 1)
        try expect(back == a, "Space 2 got \(back.url.lastPathComponent) on its visit, not its own A")
        // Two Spaces with different pictures each get the habitat, then their own picture back on a visit.
        let desk2 = FakeDesktop()
        desk2.attach("S", spaces: 2, showing: a)
        desk2.view(space: 1, on: "S")
        try desk2.set(b, on: "S")
        let k2 = keeper(desk2)
        desk2.view(space: 0, on: "S")
        _ = refresh(k2, desk2, on: "S")
        desk2.view(space: 1, on: "S")
        _ = refresh(k2, desk2, on: "S")   // a look change on Space 2
        try expect(isStill(desk2.picture(on: "S", space: 1)), "Space 2's own B got no still")
        desk2.view(space: 0, on: "S")
        _ = refresh(k2, desk2, on: "S")
        k2.restoreAll()   // quit on Space 1
        let k3 = keeper(desk2, k2.memory)   // the next launch, matching off
        desk2.view(space: 1, on: "S")
        k3.reconcile(matching: false)
        try expect(desk2.picture(on: "S", space: 0) == a && desk2.picture(on: "S", space: 1) == b,
                   "after a visit: \(desk2.picture(on: "S", space: 0).url.lastPathComponent), \(desk2.picture(on: "S", space: 1).url.lastPathComponent)")
    }
    check("wallpaperHiddenSpaceRestoresOnVisit", hiddenSpaceRestoresOnVisit)

    // R4. A failed read changes nothing: no set, no restore, no forgetting, no file gone; tried again at the next event.
    func failedReadChangesNothing() throws {
        let desk = FakeDesktop()
        desk.attach("S", showing: a)
        let k = keeper(desk)
        guard let first = refresh(k, desk, on: "S") else { throw CheckFailure(detail: "no still went up") }
        let before: WallpaperMemory = k.memory
        desk.unreadable = ["S"]
        try expect(!k.mayApply(on: "S"), "a still was planned over a picture that couldn't be read")
        let out: RestoreOutcome = k.restoreAll()
        desk.unreadable = []
        try expect(out.restored.isEmpty && WallpaperMemory.same(desk.picture(on: "S", space: 0).url, first),
                   "something was set while the picture couldn't be read: \(out)")
        try expect(k.memory == before, "the memory changed on a failed read")
        // The stills folder can't be listed: the still being put up is not lost.
        desk.listFails = true
        let second: URL? = refresh(k, desk, on: "S")
        desk.listFails = false
        try expect(second.map { desk.exists($0) } ?? true, "a still was deleted when the folder couldn't be listed")
        // The read-back fails after a set: the still stays.
        desk.onSet = { desk.unreadable.insert($0) }
        let third: URL? = refresh(k, desk, on: "S")
        desk.onSet = nil
        desk.unreadable = []
        try expect(third.map { desk.exists($0) } ?? true, "a still was deleted when its set couldn't be read back")
        let again: RestoreOutcome = k.restoreAll()   // the next event
        try expect(again.restored == ["S"] && desk.picture(on: "S", space: 0) == a, "not put back once readable: \(again)")
    }
    check("wallpaperFailedReadChangesNothing", failedReadChangesNothing)

    // R5. Upgrades from 3.0 and ASCII Sharks restore their originals; their stills stay on disk.
    func upgradesRestoreTheirOriginals() throws {
        let desk = FakeDesktop()
        desk.attach("S", spaces: 3, showing: a)
        let old0: URL = try legacyStill(desk, on: "S", space: 0, millis: 1_700_000_000_000)
        let old1: URL = try legacyStill(desk, on: "S", space: 1, millis: 1_700_000_000_001)
        desk.view(space: 2, on: "S")
        try desk.set(b, on: "S")   // the person's own B on Space 3
        let k = keeper(desk, try legacy(["S": a]))   // launch, matching on
        _ = refresh(k, desk, on: "S")
        desk.view(space: 0, on: "S")
        _ = refresh(k, desk, on: "S")   // a look change over a 3.0 still
        k.restoreAll()   // matching off
        for space in [1, 2] {
            desk.view(space: space, on: "S")
            k.reconcile(matching: false)
        }
        let shown: [String] = (0..<3).map { desk.picture(on: "S", space: $0).url.lastPathComponent }
        try expect(shown == ["A.heic", "A.heic", "B.jpg"], "after the upgrade, the Spaces show \(shown)")
        try expect(desk.exists(old0) && desk.exists(old1), "a 3.0 still was deleted")
        // ASCII Sharks: its still on Space 2 goes back to what Sharks saved; the person's own B on Space 1 stays theirs.
        let sharksStill: URL = sharksStills.appendingPathComponent("still-S-1690000000000.png")
        let desk2 = FakeDesktop()
        desk2.attach("S", spaces: 2, showing: b)
        desk2.write(sharksStill)
        desk2.view(space: 1, on: "S")
        try desk2.set(WallpaperKeeper.stillEntry(sharksStill), on: "S")
        let sharks = ForeignStills(folder: sharksStills, memory: try legacy(["S": a]))
        let k2 = WallpaperKeeper(memory: WallpaperMemory(), stillsFolder: stills, foreign: sharks, desktop: desk2)
        desk2.view(space: 0, on: "S")
        _ = refresh(k2, desk2, on: "S")
        desk2.view(space: 1, on: "S")
        _ = refresh(k2, desk2, on: "S")
        k2.restoreAll()   // quit on Space 2
        let k3 = WallpaperKeeper(memory: k2.memory, stillsFolder: stills, foreign: sharks, desktop: desk2)
        desk2.view(space: 0, on: "S")
        k3.reconcile(matching: false)   // the next launch, matching off
        let both: [String] = (0..<2).map { desk2.picture(on: "S", space: $0).url.lastPathComponent }
        try expect(both == ["B.jpg", "A.heic"], "after the Sharks upgrade, the Spaces show \(both)")
        try expect(desk2.exists(sharksStill), "the Sharks still was deleted")
    }
    check("wallpaperUpgradesRestoreTheirOriginals", upgradesRestoreTheirOriginals)

    // MARK: fix round (review-r2-r2 @ 08884b3)

    // FR1 (findings 1, 3). Restore data stays with the stills it describes: uninstall with a hidden Space on our still
    // and one on a Sharks still known only from the hand-over's copy, the restore in view failing; reinstall and visit:
    // each Space gets its own wallpaper back.
    func reinstallRestoresKeptStills() throws {
        let fm: FileManager = .default
        let c = WallpaperEntry(url: URL(fileURLWithPath: "/Users/me/Pictures/C.png"), scaling: 1, allowClipping: false, fillColor: nil)
        let root: URL = wallpaperScratch("reinstall")
        defer { try? fm.removeItem(at: root) }
        let ours: URL = root.appendingPathComponent("Animals/Stills", isDirectory: true)
        let theirs: URL = root.appendingPathComponent("Sharks/Stills", isDirectory: true)
        try fm.createDirectory(at: ours, withIntermediateDirectories: true)
        try fm.createDirectory(at: theirs, withIntermediateDirectories: true)
        let sharksStill: URL = theirs.appendingPathComponent("still-S-1690000000000.png")
        try wallpaperTouch(sharksStill)
        let copy: Data = try JSONEncoder().encode(try legacy(["S": c]))   // the hand-over's copy: Sharks saved C
        let desk = FakeDesktop()
        desk.attach("S", spaces: 3, showing: a)
        desk.view(space: 1, on: "S")
        try desk.set(b, on: "S")
        desk.view(space: 2, on: "S")
        try desk.set(WallpaperKeeper.stillEntry(sharksStill), on: "S")
        func launch(settings: Data?, sharksCopy: Data?) -> WallpaperKeeper {
            let data: RestoreData = RestoreData.resolve(settings: settings, sharksOwn: nil, sharksCopy: sharksCopy, stillsFolder: ours)
            return WallpaperKeeper(memory: data.memory, stillsFolder: ours,
                                   foreign: ForeignStills(folder: theirs, memory: data.sharks ?? WallpaperMemory()), desktop: desk)
        }
        let k: WallpaperKeeper = launch(settings: nil, sharksCopy: copy)   // matching on
        for space in [0, 1] {
            desk.view(space: space, on: "S")
            guard let url = applyStill(k, desk, on: "S") else { throw CheckFailure(detail: "no still on Space \(space + 1)") }
            try wallpaperTouch(url)
        }
        // Uninstall on Space 1, its restore failing.
        desk.view(space: 0, on: "S")
        desk.setFails = ["S"]
        k.beginUninstall()
        let out: RestoreOutcome = k.restoreAll()
        try expect(out.failed == ["S"], "control: the restore in view failed: \(out)")
        let settings: Data = try JSONEncoder().encode(k.memory)
        let data: RestoreData = RestoreData.resolve(settings: settings, sharksOwn: nil, sharksCopy: copy, stillsFolder: ours)
        let kept: RestoreData.Kept = data.keepOnUninstall(stillsFolder: ours, sharksStills: theirs)
        try expect(kept.folder, "uninstall didn't keep the Stills folder: \(kept)")
        // The reinstall, matching off: the settings are gone unless uninstall had to keep them.
        desk.setFails = []
        let k2: WallpaperKeeper = launch(settings: kept.keepsSettings ? settings : nil, sharksCopy: kept.keepsSettings ? copy : nil)
        var back: [String] = []
        for space in [0, 1, 2] {
            desk.view(space: space, on: "S")
            k2.reconcile(matching: false)
            back.append(desk.picture(on: "S", space: space).url.lastPathComponent)
        }
        try expect(back == ["A.heic", "B.jpg", "C.png"], "after uninstall and a reinstall, the visits show \(back)")
    }
    check("wallpaperReinstallRestoresKeptStills", reinstallRestoresKeptStills)

    // FR2 (finding 2). Accepting the offer to trash ASCII Sharks never removes a Sharks still a Space may show: its
    // uninstaller deletes its whole support folder (here a fake, on a scratch folder), the still is back at its old
    // path, and the visit restores Sharks' saved original.
    func sharksRemovalKeepsItsStills() throws {
        let fm: FileManager = .default
        let root: URL = wallpaperScratch("handover")
        defer { try? fm.removeItem(at: root) }
        let support: URL = root.appendingPathComponent("ASCII Sharks", isDirectory: true)
        let theirs: URL = support.appendingPathComponent("Stills", isDirectory: true)
        let ours: URL = root.appendingPathComponent("ASCII Animals/Stills", isDirectory: true)
        try fm.createDirectory(at: theirs, withIntermediateDirectories: true)
        try fm.createDirectory(at: ours, withIntermediateDirectories: true)
        let inView: URL = theirs.appendingPathComponent("still-S-1690000000001.png")
        let hidden: URL = theirs.appendingPathComponent("still-S-1690000000000.png")
        let picture: Data = Data("the hidden Space's picture".utf8)
        try wallpaperTouch(inView)
        try picture.write(to: hidden)
        let desk = FakeDesktop()
        desk.attach("S", spaces: 2, showing: WallpaperKeeper.stillEntry(inView))
        desk.view(space: 1, on: "S")
        try desk.set(WallpaperKeeper.stillEntry(hidden), on: "S")
        desk.view(space: 0, on: "S")
        let sharksMemory: Data = try JSONEncoder().encode(try legacy(["S": a]))
        var copied: Data? = nil
        let aside: URL = ours.appendingPathComponent(".sharks-handover", isDirectory: true)
        let finished: Bool = SharksRemoval.run(sharksMemory: sharksMemory, sharksStills: theirs, aside: aside,
                                               keepCopy: { copied = $0 }) {
            // Sharks' own uninstaller: A back on the Space in view, then its whole support folder goes.
            try? desk.set(a, on: "S")
            try? fm.removeItem(at: support)
            return true
        }
        try expect(finished && desk.picture(on: "S", space: 0) == a, "control: the fake uninstaller ran")
        try expect(fm.fileExists(atPath: hidden.path), "the Sharks still a hidden Space shows is gone with Sharks' folder")
        try expect((try? Data(contentsOf: hidden)) == picture, "the Sharks still came back changed")
        try expect(!fm.fileExists(atPath: aside.path), "the copy set aside was left behind")
        guard let copied else { throw CheckFailure(detail: "Sharks' memory wasn't copied") }
        let data: RestoreData = RestoreData.resolve(settings: nil, sharksOwn: nil, sharksCopy: copied, stillsFolder: ours)
        let k = WallpaperKeeper(memory: data.memory, stillsFolder: ours,
                                foreign: ForeignStills(folder: theirs, memory: data.sharks ?? WallpaperMemory()), desktop: desk)
        desk.view(space: 1, on: "S")
        k.reconcile(matching: false)   // the visit, matching off
        let back: WallpaperEntry = desk.picture(on: "S", space: 1)
        try expect(back == a, "the hidden Sharks still went to \(back.url.lastPathComponent), not Sharks' A")
    }
    check("wallpaperSharksRemovalKeepsItsStills", sharksRemovalKeepsItsStills)

    // FR2b (re-check of the fix round, finding 2's open path). ASCII Sharks running at the hand-over: its quit (v2.3)
    // restores the Space in view and forgets that display's original. The hand-over keeps Sharks' saved originals
    // before asking it to quit, so a hidden Space on a Sharks still gets Sharks' original back on its visit, whether
    // the person keeps Sharks or moves it to the Trash.
    func sharksQuitKeepsItsOriginals(trash: Bool) throws {
        let fm: FileManager = .default
        let root: URL = wallpaperScratch("handover-quit")
        defer { try? fm.removeItem(at: root) }
        let support: URL = root.appendingPathComponent("ASCII Sharks", isDirectory: true)
        let theirs: URL = support.appendingPathComponent("Stills", isDirectory: true)
        let ours: URL = root.appendingPathComponent("ASCII Animals/Stills", isDirectory: true)
        try fm.createDirectory(at: theirs, withIntermediateDirectories: true)
        try fm.createDirectory(at: ours, withIntermediateDirectories: true)
        let inView: URL = theirs.appendingPathComponent("still-S-1690000000001.png")
        let hidden: URL = theirs.appendingPathComponent("still-S-1690000000000.png")
        try wallpaperTouch(inView)
        try wallpaperTouch(hidden)
        let encoder: JSONEncoder = JSONEncoder()
        let saved: Data = try encoder.encode(try legacy(["S": a]))   // v2.3's memory: Sharks saved A for display S
        let forgotten: Data = try encoder.encode(try legacy([:]))    // the same after its quit forgot display S
        let desk = FakeDesktop()
        desk.attach("S", spaces: 2, showing: WallpaperKeeper.stillEntry(inView))
        desk.view(space: 1, on: "S")
        try desk.set(WallpaperKeeper.stillEntry(hidden), on: "S")
        desk.view(space: 0, on: "S")
        var sharksOwn: Data? = saved   // Sharks' own settings
        var copy: Data? = nil          // the hand-over's copy, in our settings
        SharksQuit.run(memory: { sharksOwn }, copy: copy, keepCopy: { copy = $0 }) {
            // Sharks, running, is asked to quit: A back on the Space in view, then that display forgotten.
            try? desk.set(a, on: "S")
            sharksOwn = forgotten
        }
        try expect(desk.picture(on: "S", space: 0) == a, "control: the fake quit restored the Space in view")
        if trash {
            let aside: URL = ours.appendingPathComponent(".sharks-handover", isDirectory: true)
            let finished: Bool = SharksRemoval.run(sharksMemory: sharksOwn, copy: copy, sharksStills: theirs,
                                                   aside: aside, keepCopy: { copy = $0 }) {
                try? fm.removeItem(at: support)   // Sharks' uninstaller: its settings and support folder go
                sharksOwn = nil
                return true
            }
            try expect(finished && fm.fileExists(atPath: hidden.path), "control: the hidden Sharks still is back on disk")
        }
        let data: RestoreData = RestoreData.resolve(settings: nil, sharksOwn: sharksOwn, sharksCopy: copy, stillsFolder: ours)
        let k = WallpaperKeeper(memory: data.memory, stillsFolder: ours,
                                foreign: ForeignStills(folder: theirs, memory: data.sharks ?? WallpaperMemory()), desktop: desk)
        desk.view(space: 1, on: "S")
        k.reconcile(matching: false)   // the visit, matching off
        let back: WallpaperEntry = desk.picture(on: "S", space: 1)
        let path: String = trash ? "Sharks moved to the Trash" : "Sharks kept"
        try expect(back == a, "\(path): the hidden Sharks still went to \(back.url.lastPathComponent), not Sharks' A")
    }
    check("wallpaperSharksQuitKeepsItsOriginals") { try sharksQuitKeepsItsOriginals(trash: false) }
    check("wallpaperSharksQuitThenTrashKeepsItsOriginals") { try sharksQuitKeepsItsOriginals(trash: true) }

    // MARK: s1, stop the needless stills (briefs/s1.md): a still is rendered, written and set only when its recipe changes

    /// The fake desk with what each file holds: a render writes its temporary file, a commit moves it over A or B.
    final class FileDesk: DesktopImages {
        let desk: FakeDesktop
        private var contents: [String: String] = [:]
        init(_ desk: FakeDesktop) { self.desk = desk }
        private func key(_ url: URL) -> String { url.standardizedFileURL.path }
        var displays: [String] { desk.displays }
        func current(on display: String) -> WallpaperEntry? { desk.current(on: display) }
        func set(_ entry: WallpaperEntry, on display: String) throws { try desk.set(entry, on: display) }
        func exists(_ url: URL) -> Bool { desk.exists(url) }
        func replace(_ still: URL, with rendered: URL) throws {
            guard desk.exists(rendered) else { throw FakeDesktop.Failure() }
            desk.write(still)
            try desk.removeFile(rendered)
            contents[key(still)] = contents.removeValue(forKey: key(rendered))
        }
        func remove(_ rendered: URL) {
            try? desk.removeFile(rendered)
            contents[key(rendered)] = nil
        }
        func pause(_ seconds: TimeInterval) { desk.pause(seconds) }
        func later(_ seconds: TimeInterval, _ work: @escaping () -> Void) { desk.later(seconds, work) }
        /// What the file holds: the recipe of the render last moved (or written) there.
        func text(at url: URL) -> String? { contents[key(url)] }
        /// The app's render finished: its temporary file holds the recipe.
        func render(_ r: StillRequest) {
            desk.write(r.rendering)
            contents[key(r.rendering)] = r.recipe
        }
    }
    /// A keeper that logs, and a desk that counts sets.
    final class Counted {
        let desk: FakeDesktop = FakeDesktop()
        let files: FileDesk
        let stills: URL
        var sets: Int = 0
        var lines: [String] = []
        var saved: [WallpaperMemory] = []
        init(_ stills: URL) {
            self.stills = stills
            files = FileDesk(desk)
            desk.onSet = { [unowned self] _ in self.sets += 1 }
        }
        func keeper(_ memory: WallpaperMemory = WallpaperMemory()) -> WallpaperKeeper {
            WallpaperKeeper(memory: memory, stillsFolder: stills, desktop: files,
                            save: { [unowned self] m in self.saved.append(m) }, log: { [unowned self] l in self.lines.append(l) })
        }
    }
    /// A request's render finishes (its temporary file is written) and is committed, as the app does.
    @discardableResult
    func finish(_ k: WallpaperKeeper, _ c: Counted, _ r: StillRequest) -> Bool {
        c.files.render(r)
        return k.commit(r)
    }
    /// A refresh with a recipe as the app runs it: ask, render, commit. Returns the A or B file rendered, if any.
    @discardableResult
    func refresh(_ k: WallpaperKeeper, _ c: Counted, on display: String, recipe: String) -> URL? {
        guard let r = k.stillToRender(on: display, recipe: recipe) else { return nil }
        finish(k, c, r)
        return r.still
    }

    // S1. An unchanged scene on the Space in view: no render, no write, no set (and no log line, no memory change).
    check("wallpaperRecipeUnchangedSceneDoesNothing") {
        let c = Counted(stills)
        c.desk.attach("S", spaces: 2, showing: a)
        let k: WallpaperKeeper = c.keeper()
        guard let first = refresh(k, c, on: "S", recipe: "r1") else { throw CheckFailure(detail: "the first still didn't render") }
        try expect(WallpaperMemory.same(c.desk.picture(on: "S", space: 0).url, first) && c.sets == 1, "control: the first still is up with one set")
        c.sets = 0
        let lines: Int = c.lines.count
        let memory: WallpaperMemory = k.memory
        var renders: Int = 0
        for _ in 0..<5 { if refresh(k, c, on: "S", recipe: "r1") != nil { renders += 1 } }
        try expect(renders == 0 && c.sets == 0, "an unchanged scene: \(renders) renders, \(c.sets) sets")
        try expect(c.lines.count == lines, "a skip logged: \(c.lines.suffix(c.lines.count - lines))")
        try expect(k.memory == memory, "a skip changed the memory")
        let files: [URL] = try c.desk.stillFiles(in: stills)
        try expect(files.count == 1, "an unchanged scene wrote \(files.count) files")
    }

    // S2. A relaunch keeps what each file shows: an unchanged scene still does nothing. A memory from before (no
    // recipes) renders once, then nothing.
    check("wallpaperRecipeReusedAfterRelaunch") {
        let c = Counted(stills)
        c.desk.attach("S", showing: a)
        let k: WallpaperKeeper = c.keeper()
        refresh(k, c, on: "S", recipe: "r1")
        guard let last = c.saved.last else { throw CheckFailure(detail: "nothing saved") }
        let data: Data = try JSONEncoder().encode(last)
        let back: WallpaperMemory = try JSONDecoder().decode(WallpaperMemory.self, from: data)
        try expect(back.recipe(of: c.desk.picture(on: "S", space: 0).url) == "r1", "the saved memory lost the recipe")
        c.sets = 0
        let k2: WallpaperKeeper = c.keeper(back)   // the next launch
        let again: URL? = refresh(k2, c, on: "S", recipe: "r1")
        try expect(again == nil && c.sets == 0, "after a relaunch an unchanged scene rendered (\(again?.lastPathComponent ?? "-")), \(c.sets) sets")
        // A 3.1 memory: the same files, no recipes.
        var json: [String: Any] = try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
        json["recipes"] = nil
        let old: WallpaperMemory = try JSONDecoder().decode(WallpaperMemory.self, from: JSONSerialization.data(withJSONObject: json))
        let k3: WallpaperKeeper = c.keeper(old)
        let once: URL? = refresh(k3, c, on: "S", recipe: "r1")
        let twice: URL? = refresh(k3, c, on: "S", recipe: "r1")
        try expect(once != nil && twice == nil, "an old memory: first \(once?.lastPathComponent ?? "no render"), then \(twice?.lastPathComponent ?? "no render")")
    }

    // S3. Our other file already shows the recipe: it goes up without a render. Also on another Space over the same
    // wallpaper (a Space swipe), and logged as the other slot.
    check("wallpaperRecipeOtherSlotReusedWithoutRender") {
        let c = Counted(stills)
        c.desk.attach("S", spaces: 2, showing: a)
        let k: WallpaperKeeper = c.keeper()
        guard let one = refresh(k, c, on: "S", recipe: "r1"),
              let two = refresh(k, c, on: "S", recipe: "r2") else { throw CheckFailure(detail: "control: two stills rendered") }
        try expect(!WallpaperMemory.same(one, two), "control: the two recipes are in the two files")
        c.sets = 0
        let back: URL? = refresh(k, c, on: "S", recipe: "r1")   // the look changed back
        let shown: URL = c.desk.picture(on: "S", space: 0).url
        try expect(back == nil && c.sets == 1 && WallpaperMemory.same(shown, one),
                   "changing back: rendered \(back?.lastPathComponent ?? "nothing"), \(c.sets) sets, shows \(shown.lastPathComponent)")
        try expect(c.lines.last?.contains("other slot") == true && c.lines.last?.contains("S") == true, "not logged as the other slot: \(c.lines.last ?? "-")")
        // Space 2 still shows A: a swipe there sets our file with r1, no render.
        c.sets = 0
        c.desk.view(space: 1, on: "S")
        let swipe: URL? = refresh(k, c, on: "S", recipe: "r1")
        let there: URL = c.desk.picture(on: "S", space: 1).url
        try expect(swipe == nil && c.sets == 1 && WallpaperMemory.same(there, one),
                   "a new Space: rendered \(swipe?.lastPathComponent ?? "nothing"), \(c.sets) sets, shows \(there.lastPathComponent)")
        // A file that's gone is not trusted: it renders again.
        let gone = Counted(stills)
        gone.desk.attach("S", showing: a)
        let kg: WallpaperKeeper = gone.keeper()
        guard let x = refresh(kg, gone, on: "S", recipe: "r1") else { throw CheckFailure(detail: "control: rendered") }
        try gone.desk.removeFile(x)
        let redo: URL? = refresh(kg, gone, on: "S", recipe: "r1")
        try expect(redo != nil, "a missing file was trusted to show its recipe")
    }

    // S4. A scene change: one render, one set, logged with its reason; nothing more until the next change.
    check("wallpaperRecipeSceneChangeRendersOnce") {
        let c = Counted(stills)
        c.desk.attach("S", showing: a)
        let k: WallpaperKeeper = c.keeper()
        refresh(k, c, on: "S", recipe: "r1")
        try expect(c.lines.count == 2 && c.lines[0].contains("first still") && c.lines[1].contains("first still"),
                   "the first still's lines: \(c.lines)")
        c.sets = 0
        c.lines = []
        var renders: Int = 0
        for _ in 0..<3 { if refresh(k, c, on: "S", recipe: "r2") != nil { renders += 1 } }
        try expect(renders == 1 && c.sets == 1, "a scene change: \(renders) renders, \(c.sets) sets")
        try expect(c.lines.count == 2 && c.lines.allSatisfy { $0.contains("scene changed") && $0.contains("S") },
                   "a scene change's lines: \(c.lines)")
        let files: [URL] = try c.desk.stillFiles(in: stills)
        try expect(files.count == 2, "\(files.count) files over one wallpaper")
    }

    // S5. A render that finishes after a newer request (or after a restore) is not committed; the newest is.
    check("wallpaperRecipeSupersededRenderNotCommitted") {
        let c = Counted(stills)
        c.desk.attach("S", showing: a)
        let k: WallpaperKeeper = c.keeper()
        guard let slow = k.stillToRender(on: "S", recipe: "r1") else { throw CheckFailure(detail: "control: r1 planned") }
        guard let fast = k.stillToRender(on: "S", recipe: "r2") else { throw CheckFailure(detail: "control: r2 planned") }
        let newest: Bool = finish(k, c, fast)
        let late: Bool = finish(k, c, slow)   // r1 finishes late (the app's renders run in order; this is the commit's own guard)
        let shown: URL = c.desk.picture(on: "S", space: 0).url
        try expect(newest && !late && c.sets == 1 && WallpaperMemory.same(shown, fast.still) && k.memory.recipe(of: shown) == "r2",
                   "newest up \(newest), late up \(late), \(c.sets) sets, shows \(shown.lastPathComponent) (\(k.memory.recipe(of: shown) ?? "-"))")
        // Late in the other order: the older render finishes first and is refused; the newer one goes up after.
        let c2 = Counted(stills)
        c2.desk.attach("S", showing: a)
        let k2: WallpaperKeeper = c2.keeper()
        guard let older = k2.stillToRender(on: "S", recipe: "r1"), let newer = k2.stillToRender(on: "S", recipe: "r2")
        else { throw CheckFailure(detail: "control: both planned") }
        let olderUp: Bool = finish(k2, c2, older)
        try expect(!olderUp && c2.sets == 0 && c2.desk.picture(on: "S", space: 0) == a, "a superseded render went up")
        let newerUp: Bool = finish(k2, c2, newer)
        try expect(newerUp && k2.memory.recipe(of: c2.desk.picture(on: "S", space: 0).url) == "r2", "the newest render didn't go up")
        // The latest request is a scene already up: a render still on its way for another scene is refused.
        guard let back = k2.stillToRender(on: "S", recipe: "r3") else { throw CheckFailure(detail: "control: r3 planned") }
        let none: StillRequest? = k2.stillToRender(on: "S", recipe: "r2")
        let backUp: Bool = finish(k2, c2, back)
        try expect(none == nil && !backUp && k2.memory.recipe(of: c2.desk.picture(on: "S", space: 0).url) == "r2",
                   "a render for a scene changed back went up")
        // A restore in between: the render on its way is refused.
        guard let during = k2.stillToRender(on: "S", recipe: "r4") else { throw CheckFailure(detail: "control: r4 planned") }
        k2.restoreAll()
        let afterRestore: Bool = finish(k2, c2, during)
        try expect(!afterRestore && c2.desk.picture(on: "S", space: 0) == a, "a render from before a restore went up after it")
        // The same recipe asked twice while it renders: one render.
        let c3 = Counted(stills)
        c3.desk.attach("S", showing: a)
        let k3: WallpaperKeeper = c3.keeper()
        let once: StillRequest? = k3.stillToRender(on: "S", recipe: "r1")
        let twice: StillRequest? = k3.stillToRender(on: "S", recipe: "r1")
        try expect(once != nil && twice == nil, "the same recipe on its way rendered twice")
        if let once {
            try expect(finish(k3, c3, once), "the render on its way didn't go up")
        }
    }

    // S6. The restore, A/B and uninstall rules hold for recipe refreshes: the person's wallpaper goes back, two files.
    check("wallpaperRecipeKeepsRestoreAndTwoFiles") {
        let c = Counted(stills)
        c.desk.attach("S", spaces: 2, showing: a)
        let k: WallpaperKeeper = c.keeper()
        for i in 0..<20 {
            c.desk.view(space: i % 2, on: "S")
            refresh(k, c, on: "S", recipe: "r\(i % 3)")
        }
        let files: [URL] = try c.desk.stillFiles(in: stills)
        try expect(files.count <= 2, "\(files.count) files over one wallpaper")
        let out: RestoreOutcome = k.restoreAll()
        c.desk.view(space: 0, on: "S")
        k.reconcile(matching: false)
        try expect(out.restored == ["S"] && c.desk.picture(on: "S", space: 0) == a && c.desk.picture(on: "S", space: 1) == a,
                   "not restored: \(out)")
        k.beginUninstall()
        let late: StillRequest? = k.stillToRender(on: "S", recipe: "r9")
        try expect(late == nil, "a still was planned during uninstall")
    }

    // S7. The recipe: the same inputs give the same digest and seed; what the still shows changes it; what it doesn't
    // (FPS, pause, speed, the accent while the wake is cyan) doesn't.
    check("wallpaperRecipeDigest") {
        func digest(_ s: OceanKit.Settings, dark: Bool = true, accent: SIMD3<Float> = SIMD3<Float>(0.2, 0.5, 1),
                    size: CGSize = CGSize(width: 1512, height: 982), scale: CGFloat = 2) -> String {
            let theme: ThemeParams = ThemeParams.make(s, systemIsDark: dark, accent: accent)
            return StillRecipe.digest(settings: s, theme: theme, size: size, scale: scale)
        }
        let base: OceanKit.Settings = OceanKit.Settings.defaults
        let d0: String = digest(base)
        try expect(d0.count == 64 && d0 == digest(base), "not stable: \(d0)")
        try expect(StillRecipe.seed(for: d0) == StillRecipe.seed(for: digest(base)) && StillRecipe.seed(for: d0) != 0, "seed not stable")
        var same: OceanKit.Settings = base
        same.fps = 60; same.paused = true; same.speed = 1.5; same.interaction = false; same.sharedOcean = false
        same.lowPowerAnimates = true; same.showMenuBarIcon = false
        try expect(digest(same) == d0, "a setting that doesn't draw changed the recipe")
        try expect(digest(base, accent: SIMD3<Float>(1, 0, 0)) == d0, "the accent changed a cyan wake's recipe")
        var changes: [(String, String)] = []
        var s: OceanKit.Settings = base
        s.sharks = [.classic, .greathammer, .mako, .tiger]; changes.append(("shark order", digest(s)))
        s = base; s.fishDensity = 1.5; changes.append(("fish density", digest(s)))
        s = base; s.appearance = .light; changes.append(("appearance", digest(s)))
        s = base; s.appearance = .system
        let systemLight: String = digest(s, dark: false)
        try expect(digest(s, dark: true) == d0, "system appearance on a dark Mac isn't dark's recipe")
        s = base; s.calm = true; changes.append(("calm", digest(s)))
        s = base; s.grid = false; changes.append(("grid", digest(s)))
        s = base; s.wakeColor = .accent; changes.append(("accent wake", digest(s, accent: SIMD3<Float>(1, 0, 0))))
        s = base; s.habitat = .web; changes.append(("web", digest(s)))
        s = base; s.habitat = .meadow; changes.append(("meadow", digest(s)))
        changes.append(("size", digest(base, size: CGSize(width: 1512, height: 983))))
        changes.append(("scale", digest(base, scale: 1)))
        let web: OceanKit.Settings = { var w = base; w.habitat = .web; return w }()
        s = web; s.webFlies = false; changes.append(("web flies", digest(s)))
        s = web; s.webJumper = false; changes.append(("web jumper", digest(s)))
        s = web; s.webSpiders = Array(web.webSpiders.reversed()); changes.append(("web spiders", digest(s)))
        let meadow: OceanKit.Settings = { var m = base; m.habitat = .meadow; return m }()
        s = meadow; s.meadowCount = 3; changes.append(("meadow count", digest(s)))
        s = meadow; s.meadowButterflies = [.morpho]; changes.append(("meadow species", digest(s)))
        try expect(systemLight == changes[2].1, "system appearance on a light Mac isn't light's recipe")
        for (what, d) in changes { try expect(d != d0, "\(what) didn't change the recipe") }
        let distinct: Set<String> = Set(changes.map { $0.1 })
        try expect(distinct.count == changes.count, "two different scenes share a recipe")
        // The Ocean's settings don't touch the Web's recipe.
        s = web; s.fishDensity = 2; s.sharks = [.nurse]
        try expect(digest(s) == digest(web), "the Ocean's settings changed the Web's recipe")
    }

    /// What the app tells the keeper when a refresh is asked (before its debounce). (f482553 told it nothing.)
    func requested(_ k: WallpaperKeeper, on display: String, recipe: String) { k.refreshRequested(on: display, recipe: recipe) }

    // MARK: s1 fix round 1 (the review's six findings): each check reproduces what the review did

    // F1. A stale callback never clears or blocks a newer request, even one for the same slot and recipe.
    check("wallpaperRecipeStaleCallbackKeepsNewerRequest") {
        // r1.0 is up. r1.2 renders (blocked); r1.4, then r1.2 again, are asked; the first r1.2 fails, r1.4 finishes
        // (superseded), the last r1.2 finishes: it goes up.
        let c = Counted(stills)
        c.desk.attach("S", showing: a)
        let k: WallpaperKeeper = c.keeper()
        refresh(k, c, on: "S", recipe: "r1.0")
        guard let first = k.stillToRender(on: "S", recipe: "r1.2"),
              let middle = k.stillToRender(on: "S", recipe: "r1.4"),
              let last = k.stillToRender(on: "S", recipe: "r1.2") else { throw CheckFailure(detail: "control: three requests") }
        k.discard(first)   // the first r1.2 failed
        let middleUp: Bool = finish(k, c, middle)
        let lastUp: Bool = finish(k, c, last)
        let shown: URL = c.desk.picture(on: "S", space: 0).url
        try expect(!middleUp && lastUp && k.memory.recipe(of: shown) == "r1.2",
                   "a stale failure: superseded up \(middleUp), latest up \(lastUp), shows \(k.memory.recipe(of: shown) ?? "-")")
        // From the original: a restore while r1 renders, matching back on with the same recipe; the old render's
        // discard (the app drops it after a restore) must not clear the new request.
        let c2 = Counted(stills)
        c2.desk.attach("S", showing: a)
        let k2: WallpaperKeeper = c2.keeper()
        guard let old = k2.stillToRender(on: "S", recipe: "r1") else { throw CheckFailure(detail: "control: r1 planned") }
        k2.restoreAll()
        guard let again = k2.stillToRender(on: "S", recipe: "r1") else { throw CheckFailure(detail: "control: r1 planned again") }
        k2.discard(old)   // the render from before the restore finishes and is dropped
        let againUp: Bool = finish(k2, c2, again)
        try expect(againUp && c2.sets == 1, "after a restore: the new request up \(againUp), \(c2.sets) sets")
    }

    // F2. A render never touches the A or B file before its commit passes: the file a Space shows keeps its picture.
    check("wallpaperRecipeRenderLeavesShownFileAlone") {
        let c = Counted(stills)
        c.desk.attach("S", spaces: 2, showing: a)
        let k: WallpaperKeeper = c.keeper()
        guard let one = k.stillToRender(on: "S", recipe: "r1") else { throw CheckFailure(detail: "control: r1 planned") }
        try expect(finish(k, c, one), "control: r1 up on Space 1")
        // Space 2 shows the same original: r2 renders into A (the A over it), then Space 1 (showing A) comes back.
        c.desk.view(space: 1, on: "S")
        guard let two = k.stillToRender(on: "S", recipe: "r2") else { throw CheckFailure(detail: "control: r2 planned") }
        c.desk.view(space: 0, on: "S")
        let up: Bool = finish(k, c, two)   // the render finishes
        let shown: URL = c.desk.picture(on: "S", space: 0).url
        try expect(!up && c.files.text(at: shown) == "r1" && k.memory.recipe(of: shown) == "r1",
                   "Space 1's file was rewritten: up \(up), holds \(c.files.text(at: shown) ?? "-"), recipe \(k.memory.recipe(of: shown) ?? "-")")
        try expect(!c.desk.exists(two.rendering), "a refused render's temporary file stayed")
        // A superseded render leaves the slot alone too.
        guard let r3 = k.stillToRender(on: "S", recipe: "r3"), let r4 = k.stillToRender(on: "S", recipe: "r4")
        else { throw CheckFailure(detail: "control: r3 and r4 planned") }
        let before: String? = c.files.text(at: r3.still)
        let r3Up: Bool = finish(k, c, r3)
        try expect(!r3Up && c.files.text(at: r3.still) == before && !c.desk.exists(r3.rendering),
                   "a superseded render rewrote \(r3.still.lastPathComponent): \(c.files.text(at: r3.still) ?? "-")")
        try expect(finish(k, c, r4), "control: r4 up")
        // A failed render leaves no file behind either.
        guard let r5 = k.stillToRender(on: "S", recipe: "r5") else { throw CheckFailure(detail: "control: r5 planned") }
        c.files.render(r5)
        k.discard(r5)
        try expect(!c.desk.exists(r5.rendering) && c.files.text(at: r5.still) != "r5", "a failed render touched the files")
    }

    // F3. A refresh asked for another recipe drops a render on its way at once: the debounce only delays new work.
    check("wallpaperRecipeRefreshSupersedesAtOnce") {
        let c = Counted(stills)
        c.desk.attach("S", showing: a)
        let k: WallpaperKeeper = c.keeper()
        refresh(k, c, on: "S", recipe: "r1.0")
        var history: [String] = [k.memory.recipe(of: c.desk.picture(on: "S", space: 0).url) ?? "-"]
        c.desk.onSet = { [unowned c] _ in
            c.sets += 1
            history.append(k.memory.recipe(of: c.desk.picture(on: "S", space: 0).url) ?? "-")
        }
        c.sets = 0
        guard let slow = k.stillToRender(on: "S", recipe: "r1.2") else { throw CheckFailure(detail: "control: r1.2 planned") }
        requested(k, on: "S", recipe: "r1.0")   // the look goes back while r1.2 renders: the debounce starts
        let slowUp: Bool = finish(k, c, slow)   // r1.2 finishes before the debounce fires
        refresh(k, c, on: "S", recipe: "r1.0")   // the debounce fires
        try expect(!slowUp && c.sets == 0, "the desktop went \(history.joined(separator: " → ")), \(c.sets) extra sets")
        // The same recipe asked again keeps its render.
        guard let same = k.stillToRender(on: "S", recipe: "r1.6") else { throw CheckFailure(detail: "control: r1.6 planned") }
        requested(k, on: "S", recipe: "r1.6")
        try expect(finish(k, c, same), "a refresh for the same recipe dropped its render")
    }

    // F6. Every set attempt is logged with its display and reason, and what read back.
    check("wallpaperRecipeSetLoggedWithReadBack") {
        let c = Counted(stills)
        c.desk.attach("S", showing: a)
        c.desk.onSet = { [unowned c] d in c.sets += 1; c.desk.unreadable.insert(d) }   // it took, but can't be read back
        let k: WallpaperKeeper = c.keeper()
        refresh(k, c, on: "S", recipe: "r1")
        let set: [String] = c.lines.filter { $0.contains("still set") }
        try expect(c.sets == 1 && set.count == 1 && set[0].contains("S") && set[0].contains("first still") && set[0].contains("read"),
                   "a set that couldn't be read back: \(c.sets) sets, lines \(c.lines)")
        // A set that reads back is logged with it too.
        let c2 = Counted(stills)
        c2.desk.attach("S", showing: a)
        let k2: WallpaperKeeper = c2.keeper()
        refresh(k2, c2, on: "S", recipe: "r1")
        let ok: [String] = c2.lines.filter { $0.contains("still set") }
        try expect(ok.count == 1 && ok[0].contains("reads back"), "a set that read back: \(c2.lines)")
    }

    // MARK: s1b (briefs/s1b.md): the Space in view always matches; restores read back after macOS lands them

    /// The app's response to a desktop event (`WallpaperEvent`), run on the fake: a reconcile, then a refresh to
    /// `recipe` if the event refreshes. Returns whether a refresh ran and the file it rendered, if any.
    func desktopEvent(_ event: WallpaperEvent, _ k: WallpaperKeeper, _ c: Counted, on display: String, matching: Bool,
                      recipe: String) -> (refreshed: Bool, rendered: URL?) {
        if event.reconciles { k.reconcile(matching: matching) }
        guard event.refreshDelay(matching: matching) != nil else { return (refreshed: false, rendered: nil) }
        return (refreshed: true, rendered: refresh(k, c, on: display, recipe: recipe))
    }

    // B1. A Space change onto a Space showing our older still: our file with the current recipe goes up, no render.
    check("wallpaperSpaceChangeShowsCurrentRecipeWithoutRender") {
        let c = Counted(stills)
        c.desk.attach("S", spaces: 2, showing: a)
        let k: WallpaperKeeper = c.keeper()
        guard let old = refresh(k, c, on: "S", recipe: "r1") else { throw CheckFailure(detail: "control: r1 rendered") }
        c.desk.view(space: 1, on: "S")
        _ = desktopEvent(.spaceChanged, k, c, on: "S", matching: true, recipe: "r1")
        guard let current = refresh(k, c, on: "S", recipe: "r2") else { throw CheckFailure(detail: "control: r2 rendered") }
        try expect(WallpaperMemory.same(c.desk.picture(on: "S", space: 0).url, old), "control: the first Space shows the older still")
        c.sets = 0
        c.desk.view(space: 0, on: "S")   // back to the Space with the older still
        let back: (refreshed: Bool, rendered: URL?) = desktopEvent(.spaceChanged, k, c, on: "S", matching: true, recipe: "r2")
        let shown: URL = c.desk.picture(on: "S", space: 0).url
        try expect(back.refreshed && back.rendered == nil && c.sets == 1 && WallpaperMemory.same(shown, current),
                   "the Space change: refreshed \(back.refreshed), rendered \(back.rendered?.lastPathComponent ?? "nothing"), \(c.sets) sets, shows \(shown.lastPathComponent)")
        // A wake refreshes nothing (its behaviour is unchanged).
        c.desk.view(space: 1, on: "S")
        let wake: (refreshed: Bool, rendered: URL?) = desktopEvent(.wake, k, c, on: "S", matching: true, recipe: "r3")
        try expect(!wake.refreshed, "a wake refreshed the still")
    }

    // B2. A Space change onto a Space already showing the current recipe does nothing: no render, no set, no log line.
    check("wallpaperSpaceChangeOntoCurrentDoesNothing") {
        let c = Counted(stills)
        c.desk.attach("S", spaces: 2, showing: a)
        let k: WallpaperKeeper = c.keeper()
        refresh(k, c, on: "S", recipe: "r1")
        c.desk.view(space: 1, on: "S")
        let there: (refreshed: Bool, rendered: URL?) = desktopEvent(.spaceChanged, k, c, on: "S", matching: true, recipe: "r1")
        try expect(there.refreshed, "a Space change with matching on didn't refresh")
        c.sets = 0
        let lines: Int = c.lines.count
        let memory: WallpaperMemory = k.memory
        c.desk.view(space: 0, on: "S")
        let back: (refreshed: Bool, rendered: URL?) = desktopEvent(.spaceChanged, k, c, on: "S", matching: true, recipe: "r1")
        try expect(back.rendered == nil && c.sets == 0 && c.lines.count == lines && k.memory == memory,
                   "a Space showing the current recipe: rendered \(back.rendered?.lastPathComponent ?? "nothing"), \(c.sets) sets, lines \(c.lines.suffix(c.lines.count - lines))")
        // Matching off: a Space change refreshes nothing and the still in view comes down.
        let off: (refreshed: Bool, rendered: URL?) = desktopEvent(.spaceChanged, k, c, on: "S", matching: false, recipe: "r2")
        let shown: WallpaperEntry = c.desk.picture(on: "S", space: 0)
        try expect(!off.refreshed && shown == a, "matching off: refreshed \(off.refreshed), shows \(shown.url.lastPathComponent)")
    }

    // B3. A restore macOS lands late (0.3 s, or a few reads) counts as restored; displays are read back together.
    check("wallpaperRestoreLandingLateCountsAsRestored") {
        for mode in ["seconds", "reads"] {
            let c = Counted(stills)
            c.desk.attach("S", showing: a)
            c.desk.attach("T", showing: b)
            let k: WallpaperKeeper = c.keeper()
            refresh(k, c, on: "S", recipe: "r1")
            refresh(k, c, on: "T", recipe: "r1")
            for d in ["S", "T"] {
                if mode == "seconds" { c.desk.landsAfterSeconds[d] = 0.3 } else { c.desk.landsAfterReads[d] = 4 }
            }
            let out: RestoreOutcome = k.restoreAll()
            let s: WallpaperEntry = c.desk.picture(on: "S", space: 0)
            let t: WallpaperEntry = c.desk.picture(on: "T", space: 0)
            try expect(out.restored == ["S", "T"] && out.failed.isEmpty && s == a && t == b,
                       "\(mode): restored \(out.restored), failed \(out.failed), lines \(c.lines)")
            try expect(c.desk.waited <= WallpaperKeeper.landingWait + 0.001, "\(mode): the restore waited \(c.desk.waited) s")
            try expect(!c.lines.contains { $0.contains("did not read back") }, "\(mode): logged as not restored: \(c.lines)")
        }
    }

    // B4. A restore that never lands still counts as not restored, after about a second at most.
    check("wallpaperRestoreNeverLandingCountsAsNotRestored") {
        let c = Counted(stills)
        c.desk.attach("S", showing: a)
        let k: WallpaperKeeper = c.keeper()
        refresh(k, c, on: "S", recipe: "r1")
        c.desk.setIgnored.insert("S")
        let out: RestoreOutcome = k.restoreAll()
        try expect(out.failed == ["S"] && out.restored.isEmpty, "never landed: restored \(out.restored), failed \(out.failed)")
        let waited: TimeInterval = c.desk.waited
        try expect(waited >= 0.9 && waited <= 1.05, "it read back for \(waited) s before giving up, not about a second")
        try expect(c.lines.contains { $0.contains("did not read back") }, "not logged: \(c.lines)")
        // Nothing to restore: no wait at all.
        let idle = Counted(stills)
        idle.desk.attach("S", showing: a)
        let ki: WallpaperKeeper = idle.keeper()
        let none: RestoreOutcome = ki.restoreAll()
        try expect(none == RestoreOutcome() && idle.desk.pauses == 0, "nothing to restore waited \(idle.desk.pauses) times")
    }

    // B5. A still's set never waits: a set macOS lands late is logged as not landed yet, never as another picture.
    // (Its later read-back lines were retired with the read-back itself: review-s1b finding 2, the director's "ok",
    // 2026-12-10; B7 checks no read-back happens.)
    check("wallpaperStillSetNeverWaitsForLanding") {
        let c = Counted(stills)
        c.desk.attach("S", showing: a)
        c.desk.landsAfterSeconds["S"] = 0.3
        let k: WallpaperKeeper = c.keeper()
        guard let still = refresh(k, c, on: "S", recipe: "r1") else { throw CheckFailure(detail: "control: rendered") }
        try expect(c.desk.pauses == 0 && c.desk.waited == 0, "the set waited: \(c.desk.pauses) pauses")
        try expect(!c.lines.contains { $0.contains("another picture") }, "a set not landed yet logged as another picture: \(c.lines)")
        c.desk.pause(1.0)   // the fake clock passes the landing time
        _ = c.desk.current(on: "S")   // a read shows what has landed
        let shown: URL = c.desk.picture(on: "S", space: 0).url
        try expect(WallpaperMemory.same(shown, still), "after landing: shows \(shown.lastPathComponent)")
        // Landed: an unchanged scene does nothing.
        c.sets = 0
        let again: URL? = refresh(k, c, on: "S", recipe: "r1")
        try expect(again == nil && c.sets == 0, "after landing: rendered \(again?.lastPathComponent ?? "nothing"), \(c.sets) sets")
    }

    // B6 (s1b fix round, review finding 1). A restore right after a still set that hasn't landed yet: the person's
    // picture goes back over it, so the still never ends up showing (quit, matching off, uninstall).
    func restoreBeforeLanding(_ how: String) throws {
        let c = Counted(stills)
        c.desk.attach("S", spaces: 2, showing: a)
        let k: WallpaperKeeper = c.keeper()
        guard refresh(k, c, on: "S", recipe: "r1") != nil else { throw CheckFailure(detail: "\(how): control: r1 rendered") }
        c.desk.view(space: 1, on: "S")
        c.desk.landsAfterSeconds["S"] = 0.3
        c.sets = 0
        _ = desktopEvent(.spaceChanged, k, c, on: "S", matching: true, recipe: "r1")
        let before: WallpaperEntry = c.desk.picture(on: "S", space: 1)
        try expect(c.sets == 1 && before == a, "\(how): control: \(c.sets) sets, Space 1 shows \(before.url.lastPathComponent) before landing")
        switch how {
        case "matching off": k.reconcile(matching: false)
        case "uninstall":
            k.beginUninstall()
            k.restoreAll()
        default: k.restoreAll()
        }
        let waited: TimeInterval = c.desk.waited
        try expect(waited <= WallpaperKeeper.landingWait + 0.001, "\(how): the restore waited \(waited) s")
        c.desk.pause(1.0)   // the fake clock passes the landing time
        _ = c.desk.current(on: "S")   // a read shows what has landed
        let shown: WallpaperEntry = c.desk.picture(on: "S", space: 1)
        try expect(shown == a, "\(how): the still landed after the restore: Space 1 shows \(shown.url.lastPathComponent), lines \(c.lines)")
    }
    check("wallpaperRestoreCoversStillNotLandedYet") {
        var failures: [String] = []
        for how in ["quit", "matching off", "uninstall"] {
            do { try restoreBeforeLanding(how) } catch { failures.append((error as? CheckFailure)?.detail ?? "\(error)") }
        }
        try expect(failures.isEmpty, failures.joined(separator: "; "))
    }

    // B8 (s1 double check, finding 1; the director: "Fix crop first", 2026-12-10). A restore over a still that was
    // set but not read back puts the person's picture again only where it shows the same way: a Space showing the
    // same photo with another crop keeps its crop.
    check("wallpaperRestoreKeepsAnotherSpacesCrop") {
        let c = Counted(stills)
        c.desk.attach("S", spaces: 2, showing: a)
        let cropped = WallpaperEntry(url: a.url, scaling: 1, allowClipping: false, fillColor: [1, 1, 1, 1])
        c.desk.view(space: 1, on: "S")
        try c.desk.set(cropped, on: "S")   // the person's own crop on Space 2
        c.desk.view(space: 0, on: "S")
        c.desk.landsAfterSeconds["S"] = 0.3
        let k: WallpaperKeeper = c.keeper()
        guard refresh(k, c, on: "S", recipe: "r1") != nil else { throw CheckFailure(detail: "control: r1 rendered") }
        c.desk.pause(1.0)   // the still lands on Space 1
        _ = c.desk.current(on: "S")
        let still: WallpaperEntry = c.desk.picture(on: "S", space: 0)
        try expect(!WallpaperMemory.same(still.url, a.url), "control: the still did not land on Space 1")
        c.desk.view(space: 1, on: "S")
        k.restoreAll()
        c.desk.pause(1.0)
        _ = c.desk.current(on: "S")
        let shown: WallpaperEntry = c.desk.picture(on: "S", space: 1)
        try expect(shown == cropped, "Space 2's crop changed: scaling \(String(describing: shown.scaling)), clipping \(String(describing: shown.allowClipping))")
    }

    // B9 (the recheck of B8's fix). A read caught mid-landing (the person's photo with our still's options) still gets
    // the person's picture set again over the still: B8's crop guard never leaves a still up after a restore.
    func restoreOverTornRead(_ how: String) throws {
        let c = Counted(stills)
        let fit = WallpaperEntry(url: a.url, scaling: 1, allowClipping: false, fillColor: [1, 1, 1, 1])
        c.desk.attach("S", showing: fit)
        c.desk.landsAfterSeconds["S"] = 0.3
        let k: WallpaperKeeper = c.keeper()
        guard let still = refresh(k, c, on: "S", recipe: "r1") else { throw CheckFailure(detail: "\(how): control: r1 rendered") }
        let look: WallpaperEntry = WallpaperKeeper.stillEntry(still)
        c.desk.tornRead["S"] = WallpaperEntry(url: fit.url, scaling: look.scaling, allowClipping: look.allowClipping, fillColor: look.fillColor)
        switch how {
        case "matching off": k.reconcile(matching: false)
        case "uninstall":
            k.beginUninstall()
            k.restoreAll()
        default: k.restoreAll()
        }
        c.desk.pause(1.0)
        _ = c.desk.current(on: "S")
        let shown: WallpaperEntry = c.desk.picture(on: "S", space: 0)
        try expect(shown == fit, "\(how): after a mid-landing read the still stayed: shows \(shown.url.lastPathComponent)")
    }
    check("wallpaperRestoreCoversTornReadMidLanding") {
        var failures: [String] = []
        for how in ["quit", "matching off", "uninstall"] {
            do { try restoreOverTornRead(how) } catch { failures.append((error as? CheckFailure)?.detail ?? "\(error)") }
        }
        try expect(failures.isEmpty, failures.joined(separator: "; "))
    }

    // B7 (s1b fix round, review finding 2). A still's set reads nothing back later: no work after the set, no log line
    // after it, also once uninstall began.
    func nothingAfterSet(uninstall: Bool) throws {
        let c = Counted(stills)
        c.desk.attach("S", showing: a)
        c.desk.landsAfterSeconds["S"] = 0.3
        let k: WallpaperKeeper = c.keeper()
        guard refresh(k, c, on: "S", recipe: "r1") != nil else { throw CheckFailure(detail: "control: r1 rendered") }
        if uninstall { k.beginUninstall() }
        let lines: Int = c.lines.count
        let asked: Int = c.desk.deferred.count
        c.desk.runLater()
        c.desk.pause(1.0)
        _ = c.desk.current(on: "S")
        let after: [String] = Array(c.lines.suffix(c.lines.count - lines))
        try expect(asked == 0 && after.isEmpty, "uninstall \(uninstall): \(asked) later read-backs asked, logged after the set: \(after)")
    }
    check("wallpaperStillSetReadsNothingBackLater") {
        var failures: [String] = []
        for uninstall in [false, true] {
            do { try nothingAfterSet(uninstall: uninstall) } catch { failures.append((error as? CheckFailure)?.detail ?? "\(error)") }
        }
        try expect(failures.isEmpty, failures.joined(separator: "; "))
    }

    // F5. The recipe keys only what changes the still's pixels, rendered as the wallpaper renders it (fixed seed).
    check("wallpaperRecipeKeysOnlyWhatDraws") {
        guard let device = MTLCreateSystemDefaultDevice() else { throw CheckFailure(detail: "no Metal device") }
        let r: OceanRenderer = try OceanRenderer(device: device)
        let size: CGSize = CGSize(width: 420, height: 280)
        let red: SIMD3<Float> = SIMD3<Float>(1, 0, 0), blue: SIMD3<Float> = SIMD3<Float>(0, 0, 1)
        func pixels(_ s: OceanKit.Settings, accent: SIMD3<Float> = SIMD3<Float>(0.2, 0.5, 1)) throws -> String {
            let img: CGImage = try StillRenderer.render(settings: s, size: size, scale: 1, warmup: 6, systemIsDark: true,
                                                        accent: accent, seed: 42, renderer: r, failIfDegraded: true)
            return stillPixelHash(img)
        }
        func recipe(_ s: OceanKit.Settings, accent: SIMD3<Float> = SIMD3<Float>(0.2, 0.5, 1)) -> String {
            StillRecipe.digest(settings: s, theme: ThemeParams.make(s, systemIsDark: true, accent: accent), size: size, scale: 1)
        }
        var s: OceanKit.Settings = OceanKit.Settings.defaults
        s.wakeColor = .accent
        // The Ocean draws its wake in the accent: different pixels, different recipes (the control).
        let oceanRed: String = try pixels(s, accent: red), oceanBlue: String = try pixels(s, accent: blue)
        try expect(oceanRed != oceanBlue && recipe(s, accent: red) != recipe(s, accent: blue), "control: the Ocean's accent wake")
        // The Web and the Meadow don't draw the accent (nor the wake colour): same pixels, same recipe.
        for habitat in [HabitatKind.web, HabitatKind.meadow] {
            var h: OceanKit.Settings = s
            h.habitat = habitat
            let pr: String = try pixels(h, accent: red), pb: String = try pixels(h, accent: blue)
            try expect(pr == pb, "control: \(habitat) pixels changed with the accent")
            var cyan: OceanKit.Settings = h
            cyan.wakeColor = .cyan
            let pc: String = try pixels(cyan)
            try expect(pc == pr, "control: \(habitat) pixels changed with the wake colour")
            try expect(recipe(h, accent: red) == recipe(h, accent: blue) && recipe(cyan) == recipe(h, accent: red),
                       "\(habitat): same pixels, different recipes across accents and wake colours")
            // What does draw there keys it: appearance, calm, grid (each changes the pixels and the recipe).
            var light: OceanKit.Settings = h; light.appearance = .light
            var calm: OceanKit.Settings = h; calm.calm = true
            var bare: OceanKit.Settings = h; bare.grid = !h.grid
            for (what, v) in [("light", light), ("calm", calm), ("grid", bare)] {
                let pv: String = try pixels(v, accent: red)
                try expect(pv != pr && recipe(v, accent: red) != recipe(h, accent: red), "\(habitat) \(what): pixels or recipe unchanged")
            }
        }
        // The Ocean's fish density, by the fish it gives: 1.0 and 1.005 both give 85 fish here (same pixels), 1.02
        // gives 87 (different pixels).
        var d0: OceanKit.Settings = OceanKit.Settings.defaults; d0.fishDensity = 1.0
        var d1: OceanKit.Settings = d0; d1.fishDensity = 1.005
        var d2: OceanKit.Settings = d0; d2.fishDensity = 1.02
        let p0: String = try pixels(d0), p1: String = try pixels(d1), p2: String = try pixels(d2)
        try expect(p0 == p1 && p0 != p2, "control: density pixels \(p0 == p1) \(p0 != p2)")
        try expect(recipe(d0) == recipe(d1), "densities 1.0 and 1.005 (85 fish each) have different recipes")
        try expect(recipe(d0) != recipe(d2), "densities 1.0 and 1.02 (85 and 87 fish) share a recipe")
        // At another size the same densities can differ: the count is the still's own.
        let big: CGSize = CGSize(width: 1512, height: 982)
        let bigTheme: ThemeParams = ThemeParams.make(d0, systemIsDark: true, accent: red)
        try expect(StillRecipe.digest(settings: d0, theme: bigTheme, size: big, scale: 2) != StillRecipe.digest(settings: d1, theme: bigTheme, size: big, scale: 2),
                   "at 1512x982 (337 and 339 fish) densities 1.0 and 1.005 share a recipe")
        // The Meadow keys the butterflies a single-screen still draws: past the cap, a higher count draws the same.
        let wide: CGSize = CGSize(width: 2560, height: 1440)
        var m7: OceanKit.Settings = OceanKit.Settings.defaults
        m7.habitat = .meadow; m7.meadowCount = 7
        var m8: OceanKit.Settings = m7; m8.meadowCount = 8
        var m2: OceanKit.Settings = m7; m2.meadowCount = 2
        let wideTheme: ThemeParams = ThemeParams.make(m7, systemIsDark: true, accent: red)
        let r7: String = StillRecipe.digest(settings: m7, theme: wideTheme, size: wide, scale: 2)
        let r8: String = StillRecipe.digest(settings: m8, theme: wideTheme, size: wide, scale: 2)
        let r2: String = StillRecipe.digest(settings: m2, theme: wideTheme, size: wide, scale: 2)
        try expect(r7 == r8, "at 2560x1440 Meadow counts 7 and 8 (12 drawn each) have different recipes")
        try expect(r7 != r2, "at 2560x1440 Meadow counts 7 and 2 share a recipe")
    }

    // F4. On the wallpaper's strict path a render pass Metal didn't give an encoder fails the still; the default path
    // (previews, snapshot, What's New card, OceanTool) still returns what was drawn.
    check("wallpaperStrictStillFailsOnMissingPass") {
        guard let device = MTLCreateSystemDefaultDevice() else { throw CheckFailure(detail: "no Metal device") }
        let size: CGSize = CGSize(width: 420, height: 280)
        var web: OceanKit.Settings = OceanKit.Settings.defaults
        web.habitat = .web
        for (s, pass) in [(OceanKit.Settings.defaults, "ocean compose"), (OceanKit.Settings.defaults, "ocean wake"),
                          (OceanKit.Settings.defaults, "ocean cells"), (web, "canvas compose")] as [(OceanKit.Settings, String)] {
            let r: OceanRenderer = try OceanRenderer(device: device)
            r.droppedPassForChecks = pass
            var strict: String = "returned an image"
            do {
                let img: CGImage = try StillRenderer.render(settings: s, size: size, scale: 1, warmup: 1, systemIsDark: true,
                                                            accent: SIMD3<Float>(1, 0, 0), seed: 42, renderer: r, failIfDegraded: true)
                strict = "returned an image (\(stillPixelHash(img).prefix(12)))"
            } catch { strict = "threw" }
            try expect(strict == "threw", "\(pass) missing: the strict path \(strict)")
            let r2: OceanRenderer = try OceanRenderer(device: device)
            r2.droppedPassForChecks = pass
            let lenient: CGImage? = try? StillRenderer.render(settings: s, size: size, scale: 1, warmup: 1, systemIsDark: true,
                                                              accent: SIMD3<Float>(1, 0, 0), seed: 42, renderer: r2)
            try expect(lenient != nil, "\(pass) missing: the default path didn't return an image")
        }
    }
}

/// A fresh scratch folder for checks that need real files: under the temporary directory, never the person's folders.
func wallpaperScratch(_ name: String) -> URL {
    let url: URL = FileManager.default.temporaryDirectory
        .appendingPathComponent("ascii-animals-check-\(getpid())", isDirectory: true)
        .appendingPathComponent(name, isDirectory: true)
    try? FileManager.default.removeItem(at: url)
    try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    return url
}

/// A real file where a still is.
func wallpaperTouch(_ url: URL) throws { try Data("still".utf8).write(to: url) }

/// A still's pixels, as a hash (equal pixels, equal hash).
func stillPixelHash(_ img: CGImage) -> String {
    let data: Data = (img.dataProvider?.data as Data?) ?? Data()
    return CryptoKit.SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
}
