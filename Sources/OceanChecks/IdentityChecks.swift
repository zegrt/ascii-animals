import Foundation
import OceanKit

/// The energy-test copy (`AppIdentity`, `LaunchPlan`): decided from the bundle ID alone; the app people install
/// never takes its path, and it never reaches the updater, the hand-over, the uninstaller, the system wallpaper or a
/// login item. Tools/build.sh and Tools/energy.sh name the same identity.
func identityChecks() {
    let real: String = Handover.animalsBundleID
    let test: String = AppIdentity.energyTestBundleID
    let devFlags: [String: String] = [LaunchPlan.quietFlag: "1", LaunchPlan.previewFlag: "1", LaunchPlan.builtInOnlyFlag: "1"]

    check("identityFromBundleIDAlone") {
        try expect(AppIdentity(bundleID: real) == .real, "the app")
        try expect(AppIdentity(bundleID: test) == .energyTest, "the energy-test copy")
        try expect(AppIdentity(bundleID: nil) == .other, "a bare binary")
        let spellings: [String] = [test.uppercased(), test + ".plist", " " + test, test + "x", "local.ascii-animals.energy"]
        for s in spellings {
            try expect(AppIdentity(bundleID: s) == .other, "only the exact test ID is the test copy: \(s)")
        }
        try expect(test.lowercased() != real.lowercased() && !test.hasPrefix(real), "the test ID is not the app's in any case")
        try expect(AppIdentity.energyTestExecutable != "ASCIIAnimals" && AppIdentity.energyTestName != "ASCII Animals",
                   "its own executable and name")
    }

    check("identityTestCopyReachesNothingOutside") {
        let envs: [[String: String]] = [[:], devFlags, ["ASCII_ANIMALS_NO_HANDOVER": "1"]]
        for env in envs {
            let p = LaunchPlan(bundleID: test, environment: env)
            try expect(!p.startsUpdates, "no updater (\(env))")
            try expect(!p.runsHandover, "no hand-over or watcher (\(env))")
            try expect(!p.offersUninstall, "no uninstaller (\(env))")
            try expect(!p.matchesSystemWallpaper, "no system wallpaper, no wallpaperMemory.v1 (\(env))")
            try expect(!p.changesLoginItem, "no login item (\(env))")
            try expect(p.greeting != .asSaved, "no welcome or card from saved flags (\(env))")
            try expect(p.reportsFrameRate, "logs its frame rate (\(env))")
        }
        try expect(!Handover.enabled(bundleID: test, environment: [:]), "Handover.enabled agrees")
        try expect(AppIdentity.energyTest.folderName == "ASCII Animals Energy Test", "its own folder name (its log lives in build/energy-test)")
    }

    check("identityRealAppUnchanged") {
        let envs: [[String: String]] = [[:], devFlags]
        for env in envs {
            let p = LaunchPlan(bundleID: real, environment: env)
            try expect(p.startsUpdates && p.runsHandover && p.offersUninstall && p.matchesSystemWallpaper && p.changesLoginItem,
                       "the app keeps everything (\(env))")
            try expect(p.greeting == .asSaved && !p.transientSettings && !p.builtInDisplayOnly && !p.reportsFrameRate,
                       "the app ignores the developer flags (\(env))")
        }
        try expect(!LaunchPlan(bundleID: real, environment: ["ASCII_ANIMALS_NO_HANDOVER": "1"]).runsHandover, "opt-out kept")
        try expect(AppIdentity.real.folderName == "ASCII Animals", "the app's folders unchanged")
        let bare = LaunchPlan(bundleID: nil, environment: devFlags)
        try expect(!bare.runsHandover && bare.startsUpdates && bare.greeting == .asSaved, "a bare binary as before")
    }

    check("identityTestCopyModes") {
        let quiet = LaunchPlan(bundleID: test, environment: [:])
        try expect(quiet.greeting == .quiet && !quiet.transientSettings && !quiet.builtInDisplayOnly, "default: quiet, saved in its domain")
        let preview = LaunchPlan(bundleID: test, environment: [LaunchPlan.previewFlag: "1"])
        try expect(preview.greeting == .whatsNewPreview && preview.transientSettings, "preview: the card, settings in memory")
        let both = LaunchPlan(bundleID: test, environment: [LaunchPlan.previewFlag: "1", LaunchPlan.quietFlag: "1"])
        try expect(both.greeting == .quiet && !both.transientSettings, "quiet wins over the preview")
        let notOne = LaunchPlan(bundleID: test, environment: [LaunchPlan.previewFlag: "yes", LaunchPlan.builtInOnlyFlag: "true"])
        try expect(notOne.greeting == .quiet && !notOne.builtInDisplayOnly, "flags count only as 1")
        let calibrate = LaunchPlan(bundleID: test, environment: [LaunchPlan.builtInOnlyFlag: "1"])
        try expect(calibrate.builtInDisplayOnly && calibrate.greeting == .quiet, "calibration: built-in display only, quiet")
    }

    check("identityExplicitZeroFlags") {
        // energy.sh sets every flag on each launch, to 1 or 0; 0 must mean off whatever else is set.
        let zeros: [String: String] = [LaunchPlan.quietFlag: "0", LaunchPlan.previewFlag: "0", LaunchPlan.builtInOnlyFlag: "0"]
        let measure = LaunchPlan(bundleID: test, environment: zeros.merging([LaunchPlan.quietFlag: "1"]) { (_: String, b: String) -> String in b })
        try expect(measure.greeting == .quiet && !measure.builtInDisplayOnly && !measure.transientSettings, "measure: quiet, every display")
        let preview = LaunchPlan(bundleID: test, environment: zeros.merging([LaunchPlan.previewFlag: "1"]) { (_: String, b: String) -> String in b })
        try expect(preview.greeting == .whatsNewPreview && preview.transientSettings && !preview.builtInDisplayOnly, "preview: the card")
        let calibrate = LaunchPlan(bundleID: test, environment: zeros.merging([LaunchPlan.quietFlag: "1", LaunchPlan.builtInOnlyFlag: "1"]) { (_: String, b: String) -> String in b })
        try expect(calibrate.greeting == .quiet && calibrate.builtInDisplayOnly, "calibrate: quiet, built-in only")
    }

    check("identityTestFolderContainment") {
        let f: String = "/x/build/energy-test"
        let inside: [String] = [f + "/a.txt", f + "/app/ascii-animals.log", f + "/run/top.txt"]
        for p in inside { try expect(EnergyTestFolder.contains(p, in: f), "inside: \(p)") }
        try expect(EnergyTestFolder.contains(f + "/a.txt", in: f + "/"), "a trailing slash on the folder")
        let outside: [String] = [f, f + "/", f + "2/a.txt", "/x/build/a.txt", f + "/../a.txt", f + "/./a.txt", f + "//a.txt",
                                 f + "/a/../../a.txt", "a.txt", "", "/tmp/a.txt"]
        for p in outside { try expect(!EnergyTestFolder.contains(p, in: f), "outside: '\(p)'") }
        try expect(!EnergyTestFolder.contains(f + "/a.txt", in: "build/energy-test"), "a relative folder never contains")
        let bundle: URL = URL(fileURLWithPath: "/x/build/ASCII Animals Test.app")
        try expect(EnergyTestFolder.url(bundle: bundle).path == f, "build/energy-test next to the test bundle")
    }

    // The test copy's `--snapshot-*` outputs: only plain files strictly inside its folder, links resolved. Built in a
    // scratch folder of its own, removed after.
    func identitySnapshotOutputsConfined() throws {
        let fm = FileManager.default
        let root: URL = fm.temporaryDirectory.appendingPathComponent("OceanChecks-confined-\(UUID().uuidString)")
        defer { try? fm.removeItem(at: root) }
        let folder: URL = root.appendingPathComponent("build/energy-test")
        try fm.createDirectory(at: folder.appendingPathComponent("sub"), withIntermediateDirectories: true)
        try fm.createDirectory(at: root.appendingPathComponent("build/energy-test2"), withIntermediateDirectories: true)
        try Data().write(to: folder.appendingPathComponent("plain.png"))
        guard let real: String = EnergyTestFolder.realPath(folder.path) else { throw CheckFailure(detail: "no scratch folder") }
        func allowed(_ path: String) -> Bool { EnergyTestFolder.confined(URL(fileURLWithPath: path), to: folder) != nil }
        try expect(allowed(folder.path + "/out.png") && allowed(folder.path + "/plain.png") && allowed(folder.path + "/sub/out.png"),
                   "inside: a new file, an existing plain one, one in a subfolder")
        try expect(EnergyTestFolder.confined(URL(fileURLWithPath: folder.path + "/out.png"), to: folder)?.path == real + "/out.png",
                   "the output's real path")
        let escapes: [String] = [folder.path + "/../escape.txt", root.path + "/build/escape.txt", real + "2/escape.txt",
                                 NSTemporaryDirectory() + "escape.txt", NSHomeDirectory() + "/Library/escape.txt",
                                 "relative-escape.txt", folder.path, real + "/.", folder.path + "/sub", folder.path + "/missing/out.png"]
        let leaked: [String] = escapes.filter(allowed)
        try expect(leaked.isEmpty, "outside it, its parent, a sibling, TMPDIR, ~/Library, relative, itself, a folder, no parent: \(leaked)")
        try fm.createSymbolicLink(atPath: folder.path + "/dir-link", withDestinationPath: root.path + "/build")
        try fm.createSymbolicLink(atPath: folder.path + "/file-link", withDestinationPath: root.path + "/build/escape.txt")
        try expect(!allowed(folder.path + "/dir-link/escape.txt") && !allowed(folder.path + "/file-link"),
                   "through a link out of the folder (a folder link, a file link): refused")
    }
    check("identitySnapshotOutputsConfined", identitySnapshotOutputsConfined)

    // The command line (`LaunchCommand`, which main.swift switches on): any `--snapshot-` argument is a snapshot run,
    // drawn or refused, so a malformed or retired one never reaches the uninstaller or a launch.
    func identitySnapshotCommandLine() throws {
        let bin: String = "/scratch/ASCIIAnimals"
        let cases: [([String], LaunchCommand)] = [
            ([], .launch),
            (["--uninstall"], .uninstall(yes: false)),
            (["--uninstall", "--yes"], .uninstall(yes: true)),
            (["--uninstall", "--snapshot-about", "a.png"], .snapshot(flag: "--snapshot-about", output: "a.png")),
            (["--snapshot-menu", "m.txt", "--uninstall", "--yes"], .snapshot(flag: "--snapshot-menu", output: "m.txt")),
            (["--uninstall", "--snapshot-about"], .refuse("--snapshot-about needs an output file")),
            (["--snapshot-about", "--uninstall", "--yes"], .refuse("--snapshot-about needs an output file")),
            (["--snapshot-whatsnew-probe", "p.txt"], .refuse("unknown snapshot flag --snapshot-whatsnew-probe")),
            (["--uninstall", "--yes", "--snapshot-", "x.png"], .refuse("unknown snapshot flag --snapshot-")),
            (["--snapshot-about", "a.png", "--snapshot-menu", "m.txt"], .refuse("one snapshot at a time")),
        ]
        for (args, want) in cases {
            let got: LaunchCommand = LaunchCommand.parse([bin] + args)
            try expect(got == want, "\(args): \(got), not \(want)")
            let prefixed: Bool = args.contains { (a: String) -> Bool in a.hasPrefix(LaunchCommand.snapshotPrefix) }
            let ordinary: Bool = got == .launch || got == .uninstall(yes: true) || got == .uninstall(yes: false)
            try expect(prefixed != ordinary, "\(args): a snapshot run (Launch.snapshotRun) never launches or uninstalls")
        }
        for flag in LaunchCommand.snapshots {
            try expect(LaunchCommand.parse([bin, flag, "out"]) == .snapshot(flag: flag, output: "out"), "\(flag) draws")
        }
    }
    check("identitySnapshotCommandLine", identitySnapshotCommandLine)

    check("identityEnergyLogShapes") {
        // energy.sh's selftest parses these exact lines; a change here must change it too.
        let quiet = LaunchPlan(bundleID: test, environment: [LaunchPlan.quietFlag: "1", LaunchPlan.previewFlag: "0", LaunchPlan.builtInOnlyFlag: "0",
                                                             LaunchPlan.launchFlag: "0a1b2c3d4e5f6789"])
        try expect(EnergyLog.plan(pid: 501, quiet) == "energy-plan: pid=501 launch=0a1b2c3d4e5f6789 greeting=quiet builtInOnly=0 fps=setting area=full", EnergyLog.plan(pid: 501, quiet))
        let noID = LaunchPlan(bundleID: test, environment: [LaunchPlan.quietFlag: "1"])
        try expect(EnergyLog.plan(pid: 501, noID) == "energy-plan: pid=501 launch=none greeting=quiet builtInOnly=0 fps=setting area=full", EnergyLog.plan(pid: 501, noID))
        var inputs = PowerInputs()
        inputs.lowPowerMode = false
        inputs.onBattery = false
        let displays: [EnergyLog.Display] = [EnergyLog.Display(id: 1, builtIn: true, fps: 29.84, hz: 120),
                                             EnergyLog.Display(id: 2, builtIn: false, fps: 29.6, hz: 100)]
        let line: String = EnergyLog.reading(pid: 501, launch: "0a1b2c3d4e5f6789", mode: .live(fps: 30), setting: 30, habitat: "meadow", count: 7,
                                             attached: 2, displays: displays, inputs: inputs)
        let want: String = "energy: pid=501 launch=0a1b2c3d4e5f6789 mode=live30 setting=30 habitat=meadow count=7 attached=2 drawn=2 "
            + "displays=1:b:29.8:120,2:e:29.6:100 lowPower=false battery=false thermal=nominal"
        try expect(line == want, line)
        let none: String = EnergyLog.reading(pid: 501, launch: nil, mode: .still, setting: 30, habitat: "meadow", count: 7,
                                             attached: 2, displays: [], inputs: inputs)
        try expect(none.contains(" launch=none mode=still ") && none.contains(" drawn=0 displays=none "), none)
        try expect(EnergyLog.cardShown(pid: 501, launch: "0a1b2c3d4e5f6789") == "energy-card: pid=501 launch=0a1b2c3d4e5f6789 shown", "the preview card's line")
        try expect(EnergyLog.cardShown(pid: 501, launch: nil) == "energy-card: pid=501 launch=none shown", "a card with no launch id")
        let root: URL = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let energy: String = (try? String(contentsOf: root.appendingPathComponent("Tools/energy.sh"), encoding: .utf8)) ?? ""
        try expect(energy.contains("displays=1:b:29.8:120,2:e:29.6:100 lowPower=false battery=false thermal=nominal"),
                   "energy.sh's selftest uses the same reading shape")
        try expect(energy.contains("energy-plan: pid=") && energy.contains("energy-card: pid="), "energy.sh reads the plan and card lines")
        try expect(energy.contains("energy: pid=$pid launch=$launch mode=") && energy.contains("--env \"\(LaunchPlan.launchFlag)=$LAUNCH_ID\""),
                   "energy.sh passes a launch id and its selftest reads it back")
    }

    // The preview's log handoff: the card's own lines (EnergyLog, stamped as Log writes them) read by energy.sh's
    // parsers (`ENERGY_DRY=1 Tools/energy.sh card-log`, which writes nothing), field by field.
    func identityCardLogReachesEnergySh() throws {
        let fm = FileManager.default
        let root: URL = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let log: URL = fm.temporaryDirectory.appendingPathComponent("OceanChecks-card-\(UUID().uuidString).log")
        defer { try? fm.removeItem(at: log) }
        let id: String = "0a1b2c3d4e5f6789"
        let stamp: String = ISO8601DateFormatter().string(from: Date())
        let lines: [String] = [EnergyLog.cardShown(pid: 501, launch: id),
                               EnergyLog.cardDrawn(pid: 501, launch: id, share: 0.9768, width: 460, height: 333),
                               EnergyLog.cardClosed(pid: 501, launch: id, reason: .timeout, after: 20.4),
                               EnergyLog.cardDrawn(pid: 501, launch: nil, share: 0.5, width: 1, height: 1)]
        try lines.map { (m: String) -> String in LogEntries.entry(stamp: stamp, message: m) }.joined().write(to: log, atomically: true, encoding: .utf8)
        func parsed(_ launch: String) throws -> String {
            let p = Process()
            let out = Pipe()
            p.executableURL = URL(fileURLWithPath: "/bin/bash")
            p.arguments = [root.appendingPathComponent("Tools/energy.sh").path, "card-log", log.path, "501", launch]
            p.environment = ["ENERGY_DRY": "1", "PATH": ProcessInfo.processInfo.environment["PATH"] ?? "/usr/bin:/bin:/usr/sbin:/sbin"]
            p.standardOutput = out
            p.standardError = out
            try p.run()
            p.waitUntilExit()
            let text: String = String(decoding: out.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
            guard p.terminationStatus == 0 else { throw CheckFailure(detail: "energy.sh card-log: \(text)") }
            return text
        }
        let this: String = try parsed(id)
        try expect(this == "shown: yes\ndrawn: 0.977 460x333\nclosed: timeout 20\n", "this launch's card: \(this)")
        let other: String = try parsed("ffffffffffffffff")
        try expect(other == "shown: no\ndrawn: \nclosed: \n", "another launch's: \(other)")
    }
    check("identityCardLogReachesEnergySh", identityCardLogReachesEnergySh)

    check("identityEnergyFPSAndArea") {
        // The two measuring flags: the energy-test copy takes them; the app people install (and a bare binary) never.
        let flags: [String: String] = [LaunchPlan.fpsFlag: "25", LaunchPlan.areaFlag: "quarter"]
        let screen: CGRect = CGRect(x: 0, y: 0, width: 1512, height: 982)
        let others: [String?] = [real, nil]
        for other in others {
            let p = LaunchPlan(bundleID: other, environment: flags)
            let name: String = other ?? "a bare binary"
            try expect(p.energyFPS == nil && !p.quarterArea, "\(name) ignores both flags")
            try expect(p.fps(setting: 30) == 30 && p.desktopFrame(screen) == screen, "\(name): the setting, the whole display")
        }
        let t = LaunchPlan(bundleID: test, environment: flags)
        try expect(t.energyFPS == 25 && t.fps(setting: 30) == 25 && t.quarterArea, "the test copy takes both")
        let quarter: CGRect = t.desktopFrame(screen)
        try expect(quarter == CGRect(x: 378, y: 246, width: 756, height: 491), "centred, half width and height: \(quarter)")
        let off = LaunchPlan(bundleID: test, environment: [LaunchPlan.fpsFlag: "0", LaunchPlan.areaFlag: "full"])
        try expect(off.energyFPS == nil && !off.quarterArea && off.fps(setting: 15) == 15, "0 and full: the setting, full screen")
        let bad: [String] = ["", "121", "+25", "25.0", " 25", "x", "1000"]
        for b in bad { try expect(LaunchPlan.validFPS(b) == nil, "refused fps '\(b)'") }
        try expect(LaunchPlan.validFPS("1") == 1 && LaunchPlan.validFPS("120") == 120, "1 to 120")
        var env: [String: String] = flags
        env[LaunchPlan.launchFlag] = "0a1b2c3d4e5f6789"
        let line: String = EnergyLog.plan(pid: 501, LaunchPlan(bundleID: test, environment: env))
        try expect(line == "energy-plan: pid=501 launch=0a1b2c3d4e5f6789 greeting=quiet builtInOnly=0 fps=25 area=quarter", line)
    }

    check("identityLaunchID") {
        // Each energy.sh launch passes its own id; only the energy-test copy takes it, and only a plain one.
        let env: (String) -> [String: String] = { (v: String) -> [String: String] in [LaunchPlan.launchFlag: v] }
        try expect(LaunchPlan(bundleID: test, environment: env("0a1b2c3d4e5f6789")).launchID == "0a1b2c3d4e5f6789", "the test copy takes a plain id")
        try expect(LaunchPlan(bundleID: real, environment: env("0a1b2c3d4e5f6789")).launchID == nil, "the app people install never takes one")
        try expect(LaunchPlan(bundleID: test, environment: [:]).launchID == nil, "no id: none")
        let bad: [String] = ["", "short", "has space x", "a=b-c-d-e", "0a1b2c3d\n4e5f", String(repeating: "a", count: 65), "élan-élan"]
        for b in bad { try expect(LaunchPlan(bundleID: test, environment: env(b)).launchID == nil, "refused id '\(b)'") }
    }

    check("identityToolsAgree") {
        let root: URL = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        guard let build = try? String(contentsOf: root.appendingPathComponent("Tools/build.sh"), encoding: .utf8),
              let energy = try? String(contentsOf: root.appendingPathComponent("Tools/energy.sh"), encoding: .utf8) else {
            throw CheckFailure(detail: "Tools/build.sh or Tools/energy.sh not found next to the sources")
        }
        let idLine: String = "TEST_ID=\"\(test)\""
        let exeLine: String = "TEST_EXE=\"\(AppIdentity.energyTestExecutable)\""
        let nameLine: String = "TEST_NAME=\"\(AppIdentity.energyTestName)\""
        for (name, text) in [("build.sh", build), ("energy.sh", energy)] {
            try expect(text.contains(idLine) && text.contains(exeLine) && text.contains(nameLine), "\(name) names the same identity")
        }
        try expect(energy.contains("REAL_ID=\"\(real)\""), "energy.sh knows the ID it refuses")
    }
}
