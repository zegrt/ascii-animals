import CoreGraphics
import CryptoKit
import Foundation
import ImageIO
import Metal
import UniformTypeIdentifiers

/// Renders a warmed-up habitat offscreen: for the system wallpaper, the app
/// icon, the previews and the checks.
public enum StillRenderer {
    /// `settle`: the habitat's still (`settle()`) instead of the warm-up steps. For the Web that is the original's
    /// ?still=1 frame exactly (the settled wall and its 120 steps, nothing more). nil: every habitat but the
    /// Ocean. The Ocean settles (if asked) and then warms up as it always has.
    /// `failIfDegraded`: throw instead of returning a picture drawn with a renderer resource missing (the system
    /// wallpaper's still, which is kept and reused by its recipe); the previews and tools take what was drawn.
    public static func render(settings: Settings, size: CGSize, scale: CGFloat, warmup: Double,
                              systemIsDark: Bool, accent: SIMD3<Float>, seed: UInt64,
                              renderer: OceanRenderer? = nil, settle: Bool? = nil, failIfDegraded: Bool = false) throws -> CGImage {
        guard let device = renderer?.device ?? MTLCreateSystemDefaultDevice() else {
            throw RenderError(description: "no Metal device")
        }
        let r = try renderer ?? OceanRenderer(device: device)
        let vp = try r.makeViewport(pointSize: size, scale: scale)
        let sim = Habitats.make(settings, seed: seed)
        sim.layout(terrain: .single(width: size.width, height: size.height), cell: vp.grid.cell, settings: settings)
        let theme = ThemeParams.make(settings, systemIsDark: systemIsDark, accent: accent)
        let settled = settle ?? (settings.habitat != .ocean)
        if settled { sim.settle() }

        // Step the habitat; the wake only needs the last few seconds (it fades in ~2 s). A settled canvas habitat
        // is already its still.
        let total = settled && sim.kind != .ocean ? 0 : max(1, Int(warmup * 60))
        let wakeFrom = max(0, total - 180)
        var last: MTLCommandBuffer?
        for i in 0..<total {
            sim.step(OceanClock.step)
            if i >= wakeFrom {
                guard let cb = r.queue.makeCommandBuffer() else {
                    // The wake missed a step: the default path draws on, the wallpaper's still fails.
                    if failIfDegraded { throw RenderError(description: "degraded render (no command buffer)") }
                    continue
                }
                vp.encode(habitat: sim, theme: theme, target: nil, commandBuffer: cb)
                cb.commit()
                last = cb
            }
        }
        last?.waitUntilCompleted()
        if failIfDegraded, let last, last.status != .completed {
            throw RenderError(description: "degraded render (a warm-up frame failed: \(last.error.map { String(describing: $0) } ?? "no error"))")
        }

        let image: CGImage = try FrameRecorder.compose(size: size, scale: scale, renderer: r, strict: failIfDegraded) { target, cb in
            vp.encode(habitat: sim, theme: theme, target: target, commandBuffer: cb)
        }
        // A resource failure or a missing pass drew less than the habitat (black, no ground, the Ocean's glyphs, no
        // wake or picture): not a still to keep.
        if failIfDegraded && vp.degraded { throw RenderError(description: "degraded render (a renderer resource or pass failed)") }
        return image
    }

    /// One viewport of an existing world, as it looks right now (no wake history).
    public static func snapshot(_ world: World, viewport: CGRect, cell: CGSize, theme: ThemeParams, scale: CGFloat,
                                renderer r: OceanRenderer) throws -> CGImage {
        let vp = try r.makeViewport(pointSize: viewport.size, scale: scale, cell: cell)
        return try FrameRecorder.compose(size: viewport.size, scale: scale, renderer: r) { target, cb in
            vp.encode(world: world, viewport: viewport, theme: theme, target: target, commandBuffer: cb)
        }
    }

    public static func writePNG(_ image: CGImage, to url: URL) throws {
        guard let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
            throw RenderError(description: "cannot write \(url.path)")
        }
        CGImageDestinationAddImage(dest, image, nil)
        if !CGImageDestinationFinalize(dest) { throw RenderError(description: "cannot write \(url.path)") }
    }
}

/// What a wallpaper still shows, as a digest: the same recipe always renders the same picture (its seed comes from the
/// digest), so a still whose recipe is already up needs no new render, file or set (briefs/s1.md).
public enum StillRecipe {
    /// Bump whenever a still's look changes for the same inputs (a renderer, painter, simulation or warm-up change):
    /// every still renders once more.
    public static let revision = 1

    /// SHA-256, hex, over the still's canonical inputs: the habitat and the sanitized settings its pixels depend on,
    /// the resolved theme (appearance, calm, grid, and for the Ocean the wake colour: the accent only when the wake
    /// follows it), the exact point size and scale, and `revision`. FPS, speed, pause, interaction, the shared layout
    /// and the app's other settings don't draw into a still (a still steps without a pointer; a settled canvas habitat
    /// takes no steps, so the Meadow's speed doesn't show). The Web and the Meadow draw no wake, so neither the wake
    /// colour nor the accent keys them; the Ocean's fish density keys it by the fish it gives at this size.
    public static func digest(settings: Settings, theme: ThemeParams, size: CGSize, scale: CGFloat) -> String {
        CryptoKit.SHA256.hash(data: Data(canonical(settings: settings, theme: theme, size: size, scale: scale).utf8))
            .map { String(format: "%02x", $0) }.joined()
    }

    /// The text `digest` hashes: exact numbers (IEEE bit patterns), every field named.
    static func canonical(settings raw: Settings, theme: ThemeParams, size: CGSize, scale: CGFloat) -> String {
        let s: Settings = raw.sanitized()
        func bits(_ x: Double) -> String { String(x.bitPattern, radix: 16) }
        func bits(_ x: Float) -> String { String(x.bitPattern, radix: 16) }
        var parts: [String] = ["revision=\(revision)", "habitat=\(s.habitat.rawValue)"]
        switch s.habitat {
        case .ocean:
            parts.append("sharks=\(s.sharks.map { $0.rawValue }.joined(separator: ","))")
            parts.append("fish=\(fishCount(density: s.fishDensity, size: size))")
        case .web:
            parts.append("spiders=\(s.webSpiders.map { $0.rawValue }.joined(separator: ","))")
            parts.append("flies=\(s.webFlies ? 1 : 0)")
            parts.append("jumper=\(s.webJumper ? 1 : 0)")
        case .meadow:
            parts.append("butterflies=\(s.meadowButterflies.map { $0.key }.joined(separator: ","))")
            // What a single-screen still draws: the count for its area, at most the cap (counts past it draw the same).
            let drawn: Int = min(MeadowTuning.areaCountLimit,
                                 MeadowTuning.areaCount(s.meadowCount, width: Double(size.width), height: Double(size.height)))
            parts.append("count=\(drawn)")
        }
        parts.append("light=\(theme.light ? 1 : 0)")
        parts.append("brightness=\(bits(theme.brightness))")
        parts.append("accentRate=\(bits(theme.accentRate))")
        parts.append("grid=\(theme.grid ? 1 : 0)")
        if s.habitat == .ocean { parts.append("wake=\(bits(theme.wake.x)),\(bits(theme.wake.y)),\(bits(theme.wake.z))") }
        parts.append("size=\(bits(Double(size.width))),\(bits(Double(size.height)))")
        parts.append("scale=\(bits(Double(scale)))")
        return parts.joined(separator: "|")
    }

    /// The fish the still's single-screen Ocean holds at this density: the only thing density changes in a still
    /// (the world seeds this many; densities that give the same count give the same picture). Counted by the World
    /// itself, so it can't drift from it (the count doesn't depend on the cell).
    static func fishCount(density: Double, size: CGSize) -> Int {
        let world = World(sharks: [], rng: Rng(seed: 1))
        world.resize(width: Double(size.width), height: Double(size.height), cell: CGSize(width: 8, height: 16), density: density)
        return world.fish.count
    }

    /// The still's seed: the digest's first 64 bits (never 0).
    public static func seed(for digest: String) -> UInt64 {
        let v: UInt64 = UInt64(digest.prefix(16), radix: 16) ?? 1
        return v == 0 ? 1 : v
    }
}

/// Renders a continuous run frame by frame (README animations, previews).
public final class FrameRecorder {
    private let renderer: OceanRenderer
    private let viewport: ViewportRenderer
    private let sim: HabitatSim
    private let theme: ThemeParams
    private let size: CGSize
    private let scale: CGFloat

    public init(settings: Settings, size: CGSize, scale: CGFloat, seed: UInt64, warmup: Double,
                systemIsDark: Bool = true, accent: SIMD3<Float> = SIMD3(0.2, 0.5, 1)) throws {
        guard let device = MTLCreateSystemDefaultDevice() else { throw RenderError(description: "no Metal device") }
        renderer = try OceanRenderer(device: device)
        viewport = try renderer.makeViewport(pointSize: size, scale: scale)
        sim = Habitats.make(settings, seed: seed)
        sim.layout(terrain: .single(width: size.width, height: size.height), cell: viewport.grid.cell, settings: settings)
        theme = ThemeParams.make(settings, systemIsDark: systemIsDark, accent: accent)
        self.size = size
        self.scale = scale
        // Warm up with the wake running for the last few seconds.
        let total = max(1, Int(warmup * 60)), wakeFrom = max(0, total - 180)
        for i in 0..<total {
            sim.step(OceanClock.step)
            if i >= wakeFrom, let cb = renderer.queue.makeCommandBuffer() {
                viewport.encode(habitat: sim, theme: theme, target: nil, commandBuffer: cb)
                cb.commit()
            }
        }
    }

    /// The habitat being recorded (for scripted pointer input).
    public var habitat: HabitatSim { sim }

    /// Advance `steps` simulation steps (1/60 s each) and render a frame. `beforeEachStep` runs before every
    /// step (scripted input).
    public func next(steps: Int, beforeEachStep: () -> Void = {}) throws -> CGImage {
        for _ in 0..<steps {
            beforeEachStep()
            sim.step(OceanClock.step)
        }
        return try FrameRecorder.compose(size: size, scale: scale, renderer: renderer) { [viewport, sim, theme] target, cb in
            viewport.encode(habitat: sim, theme: theme, target: target, commandBuffer: cb)
        }
    }

    /// A `size` x `scale` frame: `draw` encodes into the target, then the
    /// pixels are read back.
    /// `strict` (the wallpaper's still): a frame whose read-back sync couldn't be encoded or whose command buffer
    /// failed throws instead of returning what the target holds.
    static func compose(size: CGSize, scale: CGFloat, renderer r: OceanRenderer, strict: Bool = false,
                        draw: (MTLTexture, MTLCommandBuffer) -> Void) throws -> CGImage {
        let w = Int((size.width * scale).rounded()), h = Int((size.height * scale).rounded())
        let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: OceanRenderer.outputFormat, width: w, height: h, mipmapped: false)
        d.usage = .renderTarget
        d.storageMode = .managed
        guard let target = r.device.makeTexture(descriptor: d), let cb = r.queue.makeCommandBuffer() else {
            throw RenderError(description: "no frame target")
        }
        draw(target, cb)
        if let blit = cb.makeBlitCommandEncoder() {
            blit.synchronize(resource: target)
            blit.endEncoding()
        } else if strict {
            throw RenderError(description: "degraded render (no read-back pass)")
        }
        cb.commit()
        cb.waitUntilCompleted()
        if strict, cb.status != .completed {
            throw RenderError(description: "degraded render (the frame failed: \(cb.error.map { String(describing: $0) } ?? "no error"))")
        }

        var bytes = [UInt8](repeating: 0, count: w * h * 4)
        target.getBytes(&bytes, bytesPerRow: w * 4, from: MTLRegionMake2D(0, 0, w, h), mipmapLevel: 0)
        let info = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.noneSkipFirst.rawValue
        guard let provider = CGDataProvider(data: Data(bytes) as CFData),
              let image = CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w * 4,
                                  space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGBitmapInfo(rawValue: info),
                                  provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
        else { throw RenderError(description: "could not make image") }
        return image
    }
}

/// Several viewports of one habitat, captured together (shared-ocean previews).
/// The caller steps the habitat; each capture runs the wake for the steps since
/// the last one.
public final class SceneRecorder {
    private let renderer: OceanRenderer
    private let sim: HabitatSim
    private let views: [(rect: CGRect, vp: ViewportRenderer)]
    private let theme: ThemeParams
    private let scale: CGFloat

    public init(habitat: HabitatSim, viewports: [CGRect], cell: CGSize, scale: CGFloat, theme: ThemeParams) throws {
        guard let device = MTLCreateSystemDefaultDevice() else { throw RenderError(description: "no Metal device") }
        let r = try OceanRenderer(device: device)
        renderer = r
        sim = habitat
        self.theme = theme
        self.scale = scale
        views = try viewports.map { ($0, try r.makeViewport(pointSize: $0.size, scale: scale, cell: cell)) }
    }

    /// Advance the wake only (cheap; for warm-up).
    public func advanceWake() {
        for v in views {
            guard let cb = renderer.queue.makeCommandBuffer() else { continue }
            v.vp.encode(habitat: sim, viewport: v.rect, theme: theme, target: nil, commandBuffer: cb)
            cb.commit()
        }
    }

    /// One image per viewport, in the order given.
    public func capture() throws -> [CGImage] {
        try views.map { v in
            try FrameRecorder.compose(size: v.rect.size, scale: scale, renderer: renderer) { target, cb in
                v.vp.encode(habitat: sim, viewport: v.rect, theme: theme, target: target, commandBuffer: cb)
            }
        }
    }
}
