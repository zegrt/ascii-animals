import AppKit
import Metal
import OceanKit
import SwiftUI

/// The `--snapshot-*` flags (Tools/golden.sh's snapshot group): Settings, the welcome, the card and About drawn to a
/// PNG, the menu's outline and the identity probe written as text, then exit. Nothing is shown (each window is built
/// and never ordered in) and nothing is saved. `ASCII_ANIMALS_SNAPSHOT_LIGHT=1` the light look,
/// `ASCII_ANIMALS_SNAPSHOT_HABITAT=ocean|web|meadow` the habitat; each flag's own settings are with it.
enum Snapshot {
    static let env: [String: String] = ProcessInfo.processInfo.environment
    static let light: Bool = env["ASCII_ANIMALS_SNAPSHOT_LIGHT"] != nil
    static let habitat: HabitatKind? = env["ASCII_ANIMALS_SNAPSHOT_HABITAT"].flatMap(HabitatKind.init(rawValue:))
    /// A laptop's screen, drawn at 2x, and its menu bar.
    static let screen = CGSize(width: 1512, height: 982)
    static let scale: CGFloat = 2
    static let menuBar: CGFloat = 33
    static let accent = SIMD3<Float>(0.2, 0.5, 1)

    /// A snapshot run draws its flag and exits, a malformed one exits with an error; anything else returns.
    static func runIfAsked(_ command: LaunchCommand) {
        let renders: [String: (URL) -> Void] = ["--snapshot-settings": settings(to:),
                                                "--snapshot-onboarding": OnboardingController.snapshot(to:),
                                                "--snapshot-whatsnew": WhatsNewCard.snapshot(to:),
                                                "--snapshot-identity": IdentityProbe.run(to:),
                                                "--snapshot-about": AboutWindow.snapshot(to:),
                                                "--snapshot-menu": StatusMenu.snapshot(to:)]
        func refuse(_ why: String) -> Never {
            FileHandle.standardError.write(Data("refused: \(why)\n".utf8))
            exit(1)
        }
        switch command {
        case .launch, .uninstall: return
        case .refuse(let why): refuse(why)
        case .snapshot(let flag, let path):
            guard let render = renders[flag] else { refuse("no snapshot \(flag)") }
            // The energy-test copy writes only inside its folder: anything else is refused before it draws.
            guard let out = Launch.snapshotOutput(path) else {
                refuse("the energy-test copy writes snapshots only inside \(Launch.testFolder?.path ?? "?") (got \(path))")
            }
            NSApp.setActivationPolicy(.prohibited)
            render(out)
            exit(0)
        }
    }

    /// Settings as the window shows them, its preview drawn in line.
    private static func settings(to url: URL) {
        if light { NSApp.appearance = NSAppearance(named: .aqua) }
        let view = NSHostingView(rootView: SettingsView(model: SettingsModel(store: store(), snapshot: true)))
        view.frame.size = view.fittingSize
        if let rep = capture(view, style: [.titled]) { try? rep.representation(using: .png, properties: [:])?.write(to: url) }
    }

    /// The defaults (never this copy's saved settings) with the snapshot's habitat and look, and
    /// `ASCII_ANIMALS_SNAPSHOT_BUTTERFLIES=monarch,white:7` the Meadow's species and count (a Custom line-up). Never saved.
    static func store() -> SettingsStore {
        var s = OceanKit.Settings.defaults
        if let habitat { s.habitat = habitat }
        if light { s.appearance = .light }
        if let b = env["ASCII_ANIMALS_SNAPSHOT_BUTTERFLIES"] {
            let parts = b.split(separator: ":")
            s.meadowButterflies = parts.first.map { $0.split(separator: ",").compactMap { ButterflyKind(key: String($0)) } } ?? []
            if parts.count > 1, let n = Int(parts[1]) { s.meadowCount = n }
        }
        return SettingsStore(transient: s)
    }

    /// `ASCII_ANIMALS_SNAPSHOT_ARRIVAL=before-3.1|3.1`, else a new user's (nothing saved is read).
    static func arrival() -> Arrival {
        env["ASCII_ANIMALS_SNAPSHOT_ARRIVAL"].flatMap(Arrival.init(rawValue:)) ?? .since31
    }

    static func renderer() throws -> OceanRenderer {
        guard let device = MTLCreateSystemDefaultDevice() else { throw RenderError(description: "no Metal device") }
        return try OceanRenderer(device: device)
    }

    static func still(_ s: OceanKit.Settings, size: CGSize, scale: CGFloat, seed: UInt64, renderer: OceanRenderer) throws -> CGImage {
        try StillRenderer.render(settings: s, size: size, scale: scale, warmup: 6, systemIsDark: !light, accent: accent,
                                 seed: seed, renderer: renderer)
    }

    /// `view` drawn by AppKit in a window made for it and never shown.
    static func capture(_ view: NSView, style: NSWindow.StyleMask = .borderless) -> NSBitmapImageRep? {
        let window = NSWindow(contentRect: view.frame, styleMask: style, backing: .buffered, defer: false)
        if style == .borderless {
            window.isOpaque = false
            window.backgroundColor = .clear
        }
        if style.contains(.fullSizeContentView) { window.titlebarAppearsTransparent = true }
        window.contentView = view
        if style != .borderless { window.layoutIfNeeded() }
        view.layoutSubtreeIfNeeded()
        guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return nil }
        view.cacheDisplay(in: view.bounds, to: rep)
        return rep
    }

    /// A screen of `size` at 2x: `desk`, a stand-in menu bar over it (`barAlpha`), then `draw` in points.
    static func screenImage(desk: CGImage, size: CGSize = screen, light: Bool, barAlpha: CGFloat,
                            draw: (CGContext) -> Void) throws -> CGImage {
        let w = Int(size.width * scale), h = Int(size.height * scale)
        guard let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
                                  space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { throw RenderError(description: "no context") }
        ctx.interpolationQuality = .high
        ctx.draw(desk, in: CGRect(x: 0, y: 0, width: w, height: h))
        ctx.scaleBy(x: scale, y: scale)
        ctx.setFillColor(CGColor(gray: light ? 0.92 : 0.12, alpha: barAlpha))
        ctx.fill(CGRect(x: 0, y: size.height - menuBar, width: size.width, height: menuBar))
        draw(ctx)
        guard let image = ctx.makeImage() else { throw RenderError(description: "no image") }
        return image
    }
}
