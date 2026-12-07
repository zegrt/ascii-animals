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

/// The quick set's every frame, stepped without the GPU: each screen's cells digest as recorded.
private func goldenCPUDigestsMatch() throws {
    var misses: [String] = []
    var frames: Int = 0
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
                    if !recorded.contains(Substring(line)) { misses.append(line) }
                }
            }
        }
    }
    try expect(frames > 1000, "only \(frames) frames in the quick set")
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
