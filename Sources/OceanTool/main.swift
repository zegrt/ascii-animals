// OceanTool: offline renders.
//   OceanTool still <out.png> <W>x<H> [--scale N] [--light] [--calm] [--seed N] [--warmup S] [--sharks a,b,c]
//                   [--habitat ocean|web|meadow] [--spiders a,b] [--live]
//   OceanTool iconset <dir.iconset>
//   OceanTool frames <dir> <W>x<H> [--seconds S] [--fps F] [--scale N] [--light] [--calm] [--no-grid] [--seed N] [--sharks a,b]
//                    [--habitat ocean|web|meadow] [--spiders a,b] [--warmup S] [--interact]
//     --interact (Web): the parity script (WebScript.swift): the pointer drawn through the near web, a click
//     dropping a fly on it, the pointer held still near the jumper.
//   OceanTool gesture <dir> <name> [<W>x<H>] [--scale N] [--fps F] [--seed N] [--light] [--from X,Y] [--to X,Y]
//     README and site media (Gestures.swift): ocean-move, ocean-click, web-move, web-click, meadow-still or meadow-click,
//     the pointer aimed at what is on screen (800x500 at 2x by default); also writes pointer.txt (the pointer per frame,
//     in pixels) for drawing the cursor on afterwards. ocean-tour, web-tour and meadow-tour are the parts of the
//     README's one take: in from the menu item at --from, out to the menu icon at --to (points).
//   OceanTool bench [--habitat ocean|web|meadow]
//   OceanTool bench --desk [--habitat ocean|web|meadow] [--separate] [--laptop WxH] [--density D] [--seconds S]
//     CPU per second on the owner's desk (Bench.swift): both viewports drawn as the app draws them, at 30 and 15 fps.
//   OceanTool meadow-sheet <out.png> <W>x<H> --sheet flowers|flies [--z Z] [--light] [--calm] [--no-grid] [--seed N] [--scale N]
//     The Meadow sketch's ?sheet=flowers|flies at the same seed and size: one bloom of each kind, or each species at
//     four wing phases at height Z (default 0.5), drawn at load.
//   OceanTool meadow-desk <dir> [--seconds S] [--fps F] [--warmup S] [--seed N] [--scale N] [--light]
//     The Meadow on the owner's desk (MeadowDesk.swift): one scene over the monitor and the laptop below it, each
//     screen drawn as the app draws it and laid out where it is.
//   OceanTool bench --digest [--separate] [--laptop WxH] [--frames N]
//     A fingerprint of every Web canvas over a scripted run on the desk: unchanged digest, unchanged output.
//   OceanTool golden <dir> [--quick] [--group G] [--keep]
//     The golden frames' manifests (GoldenFrames.swift; Tools/golden.sh runs it). --keep writes the PNGs too.
//   OceanTool timelines
//     The host's decisions over scripted sequences (Golden's GoldenTimelines), a line per step.
// A Web still is the original's ?still=1 (settled), unless --live: then the live wall after the warm-up.
import CoreGraphics
import Foundation
import Golden
import ImageIO
import OceanKit

func fail(_ msg: String) -> Never {
    FileHandle.standardError.write((msg + "\n").data(using: .utf8)!)
    exit(2)
}

var args = Array(CommandLine.arguments.dropFirst())
func flag(_ name: String) -> Bool {
    if let i = args.firstIndex(of: name) { args.remove(at: i); return true }
    return false
}
func option(_ name: String) -> String? {
    guard let i = args.firstIndex(of: name), i + 1 < args.count else { return nil }
    let v = args[i + 1]
    args.removeSubrange(i...(i + 1))
    return v
}

/// Option `name` checked by `parse` (ToolInput), or `fallback` when absent; a bad value stops the tool with a message.
func checked<T>(_ name: String, _ fallback: String, _ what: String, _ parse: (String) -> T?) -> T {
    let text = option(name) ?? fallback
    guard let v = parse(text) else { fail("bad \(name) \(text): \(what)") }
    return v
}
func checkedSize(_ text: String) -> CGSize {
    guard let v = ToolInput.size(text) else { fail("bad size \(text): W x H, each 1…\(Int(ToolInput.maxSide))") }
    return v
}
let secondsRule = "0…\(Int(ToolInput.maxSeconds)) s"
let fpsRule = "1, 2, 3, 4, 5, 6, 10, 12, 15, 20, 30 or 60"
let scaleRule = "above 0, the image at most \(Int(ToolInput.maxSide)) px each way"

guard let command = args.first else { fail("usage: OceanTool still|iconset ...") }
args.removeFirst()

/// `--habitat` and `--spiders` into `s`.
func habitatOptions(_ s: inout Settings) {
    if let h = option("--habitat") {
        guard let kind = HabitatKind(rawValue: h) else { fail("unknown habitat \(h)") }
        s.habitat = kind
    }
    if let list = option("--spiders") { s.webSpiders = list.split(separator: ",").compactMap { SpiderKind(rawValue: String($0)) } }
}

switch command {
case "still":
    var s = Settings.defaults
    if flag("--light") { s.appearance = .light }
    if flag("--calm") { s.calm = true }
    let seed = UInt64(option("--seed") ?? "1") ?? 1
    let warmup = checked("--warmup", "6", secondsRule, ToolInput.seconds)
    let scaleText = option("--scale") ?? "2"
    if let list = option("--sharks") { s.sharks = list.split(separator: ",").compactMap { SharkKind(rawValue: String($0)) } }
    habitatOptions(&s)
    let live = flag("--live")
    guard args.count == 2 else { fail("usage: OceanTool still <out.png> <W>x<H>") }
    let size = checkedSize(args[1])
    guard let scale = ToolInput.scale(scaleText, for: size) else { fail("bad --scale \(scaleText): \(scaleRule)") }
    let img = try StillRenderer.render(settings: s.sanitized(), size: size, scale: scale,
                                       warmup: warmup, systemIsDark: true, accent: SIMD3(0.2, 0.5, 1), seed: seed,
                                       settle: s.habitat != .ocean && !live)
    try StillRenderer.writePNG(img, to: URL(fileURLWithPath: args[0]))
    print("wrote \(args[0]) \(img.width)x\(img.height)")

case "frames":
    var s = Settings.defaults
    if flag("--light") { s.appearance = .light }
    if flag("--calm") { s.calm = true }
    if flag("--no-grid") { s.grid = false }
    let seed = UInt64(option("--seed") ?? "1") ?? 1
    let seconds = checked("--seconds", "6", secondsRule, ToolInput.seconds)
    let fps = checked("--fps", "20", fpsRule, ToolInput.fps)
    let frameWarmup = checked("--warmup", "8", secondsRule, ToolInput.seconds)
    let interact = flag("--interact")
    let scaleText = option("--scale") ?? "1"
    if let list = option("--sharks") { s.sharks = list.split(separator: ",").compactMap { SharkKind(rawValue: String($0)) } }
    habitatOptions(&s)
    guard args.count == 2 else { fail("usage: OceanTool frames <dir> <W>x<H> [--fps 10|12|15|20|30|60]") }
    let size = checkedSize(args[1])
    guard let scale = ToolInput.scale(scaleText, for: size) else { fail("bad --scale \(scaleText): \(scaleRule)") }
    let dir = URL(fileURLWithPath: args[0], isDirectory: true)
    try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    let rec = try FrameRecorder(settings: s.sanitized(), size: size, scale: scale, seed: seed,
                                warmup: frameWarmup)
    let count = Int(seconds * Double(fps))
    let script = interact ? (rec.habitat as? WebSim).map { WebScript(world: $0.world) } : nil
    if interact && script == nil { fail("--interact needs --habitat web") }
    for i in 0..<count {
        let img = try rec.next(steps: 60 / fps) { script?.step() }
        try StillRenderer.writePNG(img, to: dir.appendingPathComponent(String(format: "f%04d.png", i)))
    }
    if let script { for e in script.events { print(e) } }
    print("wrote \(count) frames to \(dir.path)")

case "gesture":
    /// An `X,Y` option in points.
    func point(_ name: String) -> (Double, Double)? {
        guard let v = option(name) else { return nil }
        let p = v.split(separator: ",").compactMap { Double($0) }
        guard p.count == 2 else { fail("bad \(name): X,Y in points") }
        return (p[0], p[1])
    }
    guard args.count >= 2, let g = Gesture(rawValue: args[1]) else {
        fail("usage: OceanTool gesture <dir> \(Gesture.allCases.map(\.rawValue).joined(separator: "|")) [<W>x<H>]")
    }
    let size = checkedSize(args.count > 2 ? args[2] : "800x500")
    let fps = checked("--fps", "12", fpsRule, ToolInput.fps)
    guard let scale = ToolInput.scale(option("--scale") ?? "2", for: size) else { fail("bad --scale: \(scaleRule)") }
    try Gesture.run(g, out: URL(fileURLWithPath: args[0], isDirectory: true), size: size, scale: scale, fps: fps,
                    seed: UInt64(option("--seed") ?? "5") ?? 5, light: flag("--light"),
                    from: point("--from"), to: point("--to"))

case "crossing":
    // The user's desk: 2560x1440 monitor above an 1800x1169 laptop, offset 375 pt.
    guard args.count == 1 else { fail("usage: OceanTool crossing <dir> [--seed N]") }
    let seed = UInt64(option("--seed") ?? "5") ?? 5
    try Crossing.run(out: URL(fileURLWithPath: args[0], isDirectory: true),
                     screens: [CGRect(x: 0, y: 0, width: 2560, height: 1440), CGRect(x: 375, y: 1440, width: 1800, height: 1169)],
                     seed: seed, seconds: 9, fps: 15)

case "meadow-sheet":
    var s = Settings.defaults
    s.habitat = .meadow
    if flag("--light") { s.appearance = .light }
    if flag("--calm") { s.calm = true }
    if flag("--no-grid") { s.grid = false }
    let seed = UInt64(option("--seed") ?? "4242") ?? 4242
    let scaleText = option("--scale") ?? "1"
    let z = checked("--z", "0.5", "0…1", ToolInput.unit)
    guard let sheet = option("--sheet").flatMap(MeadowWorld.Sheet.init(rawValue:)) else { fail("--sheet flowers|flies") }
    guard args.count == 2 else { fail("usage: OceanTool meadow-sheet <out.png> <W>x<H> --sheet flowers|flies") }
    let size = checkedSize(args[1])
    guard size.width >= 16 && size.height >= 16 && size.width <= 8192 && size.height <= 8192 else { fail("bad size \(args[1]): 16…8192 each way") }
    guard let scale = ToolInput.scale(scaleText, for: size) else { fail("bad --scale \(scaleText): \(scaleRule)") }
    let cell = GridSpec.cell(forWidth: size.width)
    let sim = MeadowSim(settings: s.sanitized(), seed: seed)
    sim.layout(terrain: .single(width: size.width, height: size.height), cell: cell, settings: s)
    sim.world.showSheet(sheet, z: z)
    let theme = ThemeParams.make(s, systemIsDark: true, accent: SIMD3(0.2, 0.5, 1))
    let rec = try SceneRecorder(habitat: sim, viewports: [CGRect(origin: .zero, size: size)], cell: cell, scale: scale, theme: theme)
    guard let img = try rec.capture().first else { fail("no image") }
    try StillRenderer.writePNG(img, to: URL(fileURLWithPath: args[0]))
    print("wrote \(args[0]) \(img.width)x\(img.height)")

case "meadow-desk":
    let seed = UInt64(option("--seed") ?? "4242") ?? 4242
    let seconds = checked("--seconds", "0", secondsRule, ToolInput.seconds)
    let fps = checked("--fps", "15", fpsRule, ToolInput.fps)
    let warmup = checked("--warmup", "0.0167", secondsRule, ToolInput.seconds)
    let scale = checked("--scale", "0.5", scaleRule) { ToolInput.scale($0, for: MeadowDesk.size) }
    let light = flag("--light")
    guard args.count == 1 else {
        fail("usage: OceanTool meadow-desk <dir> [--seconds S] [--fps 15|30|60] [--warmup S] [--seed N] [--scale N] [--light]")
    }
    try MeadowDesk.run(out: URL(fileURLWithPath: args[0], isDirectory: true), seed: seed, seconds: seconds, fps: fps,
                       warmup: warmup, scale: scale, light: light)

case "golden":
    let quick = flag("--quick"), keep = flag("--keep")
    let groups = option("--group").map { [$0] } ?? GoldenMatrix.groups
    guard args.count == 1, groups.allSatisfy(GoldenMatrix.groups.contains) else {
        fail("usage: OceanTool golden <dir> [--quick] [--group \(GoldenMatrix.groups.joined(separator: "|"))] [--keep]")
    }
    try GoldenFrames.run(out: URL(fileURLWithPath: args[0], isDirectory: true), groups: groups, quick: quick, keep: keep)

case "timelines":
    print(GoldenTimelines.text(), terminator: "")

case "iconset":
    guard args.count == 1 else { fail("usage: OceanTool iconset <dir.iconset>") }
    try IconMaker.write(to: URL(fileURLWithPath: args[0]))

case "bench":
    var s = Settings.defaults
    habitatOptions(&s)
    let separate = flag("--separate")
    let laptop = checkedSize(option("--laptop") ?? "1800x1169")
    if let d = option("--density"), let v = Double(d) { s.fishDensity = v }
    if flag("--desk") {
        let seconds = checked("--seconds", "20", "above 0, at most \(Int(ToolInput.maxSeconds)) s") { t in
            ToolInput.seconds(t).flatMap { $0 > 0 ? $0 : nil }
        }
        try Bench.run(s.sanitized(), laptop: laptop, separate: separate, seconds: seconds)
        break
    }
    if flag("--digest") {
        s.habitat = .web
        Bench.digest(s, laptop: laptop, separate: separate, frames: checked("--frames", "900", "1…1000000", ToolInput.count))
        break
    }
    if s.habitat == .web || s.habitat == .meadow {
        // Simulation per step and painting per frame (one 1800 x 1169 screen, its cell canvas), the demo wall.
        let size = CGSize(width: 1800, height: 1169)
        let cell = GridSpec.cell(forWidth: 1800)
        let grid = GridSpec.make(viewportSize: size, cell: cell)
        let sim = Habitats.make(s.sanitized(), seed: 1) as! CellPainter
        sim.layout(terrain: .single(width: 1800, height: 1169), cell: cell, settings: s)
        let canvas = CellCanvas(cols: grid.cols, rows: grid.rows)
        let viewport = CGRect(origin: .zero, size: size)
        for _ in 0..<600 { sim.step(OceanClock.step) }
        for light in [false, true] {
            var ts = s
            ts.appearance = light ? .light : .dark
            let theme = ThemeParams.make(ts, systemIsDark: true, accent: .zero)
            var stepT = 0.0, paintT = 0.0, worstPaint = 0.0
            let frames = 1800
            for _ in 0..<frames {
                var t0 = DispatchTime.now().uptimeNanoseconds
                sim.step(OceanClock.step)
                stepT += Double(DispatchTime.now().uptimeNanoseconds - t0)
                t0 = DispatchTime.now().uptimeNanoseconds
                canvas.clear()
                sim.paint(viewport: viewport, grid: grid, theme: theme, into: canvas)
                let p = Double(DispatchTime.now().uptimeNanoseconds - t0)
                paintT += p
                worstPaint = max(worstPaint, p)
            }
            let what: String
            if let web = sim as? WebSim {
                what = String(format: "webs %d  weavers %d  flies %d", web.world.webs.count, web.world.weavers.count, web.world.swarm.flies.count)
            } else if let meadow = sim as? MeadowSim {
                what = String(format: "butterflies %d  flowers %d", meadow.world.flies.count, meadow.world.flowers.all.count)
            } else { what = "" }
            print(String(format: "%@ %@  %@  sim %.1f µs/step = %.3f ms per simulated second (%.2f%% of a core at 60 steps/s)  paint %.3f ms/frame (worst %.3f; clear included)  grid %dx%d",
                         s.habitat.rawValue, light ? "light" : "dark", what,
                         stepT / Double(frames) / 1000, stepT / Double(frames) * 60 / 1e6, stepT / Double(frames) * 60 / 1e7, paintT / Double(frames) / 1e6, worstPaint / 1e6,
                         grid.cols, grid.rows))
        }
        break
    }
    // Simulation + packing cost per simulated second at the built-in display's size.
    let w = World(sharks: Settings.defaults.sharks, rng: Rng(seed: 1))
    let cell = GridSpec.cell(forWidth: 1800)
    w.resize(width: 1800, height: 1169, cell: cell, density: 1)
    let grid = GridSpec.make(viewportSize: CGSize(width: 1800, height: 1169), cell: cell)
    let u = UnsafeMutableRawPointer.allocate(byteCount: FrameLayout.bytes, alignment: 16)
    let g = UnsafeMutablePointer<UInt8>.allocate(capacity: grid.cols * grid.rows * 4)
    let theme = ThemeParams.make(.defaults, systemIsDark: true, accent: .zero)
    for _ in 0..<600 { w.step(OceanClock.step) }
    var t0 = Date()
    for _ in 0..<1800 { w.step(OceanClock.step) }
    let sim = Date().timeIntervalSince(t0) / 30
    t0 = Date()
    for _ in 0..<450 { FramePacker.pack(world: w, grid: grid, pixelSize: CGSize(width: 3600, height: 2338), scale: 2, theme: theme, clearWake: false, uniforms: u, fishGrid: g) }
    let packPerFrame = Date().timeIntervalSince(t0) / 450
    print(String(format: "fish %d  sim %.2f ms per simulated second (%.2f%% of a core)  pack %.3f ms/frame", w.fish.count, sim * 1000, sim * 100, packPerFrame * 1000))

default:
    fail("unknown command \(command)")
}
