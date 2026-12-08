// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "AsciiAnimals",
    platforms: [.macOS(.v14)],
    targets: [
        // Pure domain + Metal rendering. No AppKit.
        .target(name: "OceanKit", swiftSettings: [.swiftLanguageMode(.v5)]),
        // The wallpaper app (AppKit host).
        .executableTarget(name: "ASCIIAnimals", dependencies: ["OceanKit"], swiftSettings: [.swiftLanguageMode(.v5)]),
        // Checks: `swift run -c release OceanChecks` exits non-zero on failure.
        // Fixtures/golden: the golden frames' manifests (Tools/golden.sh); the Meadow's sketch fixtures are read from
        // Tools/meadow-sketch/fixtures (Sources/OceanChecks/Fixtures/README.md).
        .executableTarget(name: "OceanChecks", dependencies: ["OceanKit", "Golden"], resources: [.copy("Fixtures")],
                          swiftSettings: [.swiftLanguageMode(.v5)]),
        // The golden frames' cases, input scripts, CPU digests and timelines, shared by OceanTool and OceanChecks.
        .target(name: "Golden", dependencies: ["OceanKit"], swiftSettings: [.swiftLanguageMode(.v5)]),
        // Tooling: stills, the app icon and the golden frames.
        .executableTarget(name: "OceanTool", dependencies: ["OceanKit", "Golden"], swiftSettings: [.swiftLanguageMode(.v5)]),
    ]
)
