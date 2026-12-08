import Foundation
import Golden

/// The golden frames' CPU side and the host's timelines, against the manifests in Fixtures/golden (Tools/golden.sh
/// records them on the owner's Mac). The CPU digests use the OS's maths library (`sin`, `exp`): a macOS update can
/// change them, and re-recording is the director's call.
private func golden(_ file: String) throws -> String {
    guard let url = Bundle.module.url(forResource: file, withExtension: nil, subdirectory: "Fixtures/golden") else {
        throw CheckFailure(detail: "no Fixtures/golden/\(file)")
    }
    return try String(contentsOf: url, encoding: .utf8)
}

/// The quick set's every frame, stepped without the GPU: each screen's cells digest as recorded, and every case in
/// quick.txt runs with its recorded frame count (a case or group gone from the set fails).
private func goldenCPUDigestsMatch() throws {
    var misses: [String] = []
    var frames: Int = 0
    var counts: [String: Int] = [:]
    var recordedOn: Substring = ""
    for group in GoldenMatrix.groups {
        let text: String = try golden("\(group).cpu")
        let recorded: Set<Substring> = Set(text.split(separator: "\n"))
        recordedOn = text.split(separator: "\n").first ?? ""
        for c in GoldenMatrix.quick(group) {
            let run = GoldenRun(c)
            run.run { f in
                for line in run.digests(frame: f) {
                    frames += 1
                    counts[c.name, default: 0] += 1
                    if !recorded.contains(Substring(line)) { misses.append(line) }
                }
            }
        }
    }
    var pinned: [String: Int] = [:]
    for line in try golden("quick.txt").split(separator: "\n") {
        let parts: [Substring] = line.split(separator: " ")
        if parts.count == 2, let n = Int(parts[1]) { pinned[String(parts[0])] = n }
    }
    let names: [String] = Set(pinned.keys).union(counts.keys).sorted()
    let changed: [String] = names.filter { (n: String) -> Bool in pinned[n] != counts[n] }
    let shown: [String] = changed.prefix(4).map { (n: String) -> String in "\(n) \(counts[n] ?? 0), pinned \(pinned[n] ?? 0)" }
    try expect(!pinned.isEmpty && changed.isEmpty, "the quick set's cases differ from quick.txt: \(shown.joined(separator: "; "))")
    try expect(misses.isEmpty, "\(misses.count) of \(frames) frames differ, first \(misses.prefix(3)); "
               + "recorded on \(recordedOn.dropFirst(2)), this Mac \(ProcessInfo.processInfo.operatingSystemVersionString)")
}

/// Each timeline, step by step, as recorded.
private func goldenTimelinesMatch() throws {
    let recorded: [Substring] = try golden("timelines.txt").split(separator: "\n")
    let now: [Substring] = GoldenTimelines.text().split(separator: "\n")
    for (i, line) in now.enumerated() where i >= recorded.count || recorded[i] != line {
        let section: Substring = now[...i].last { $0.hasPrefix("## ") } ?? "?"
        throw CheckFailure(detail: "\(section), now \"\(line)\", recorded \"\(i < recorded.count ? recorded[i] : "nothing")\"")
    }
    try expect(now.count == recorded.count, "\(now.count) lines, recorded \(recorded.count)")
}

func goldenChecks() {
    check("goldenCPUDigestsMatch", goldenCPUDigestsMatch)
    check("goldenTimelinesMatch", goldenTimelinesMatch)
}
