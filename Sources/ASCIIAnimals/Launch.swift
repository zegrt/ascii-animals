import Foundation
import OceanKit

/// This copy's identity and launch plan, decided once from its bundle ID (`AppIdentity`, `LaunchPlan`). Every side
/// effect that reaches past the app's own domain and folders asks here.
enum Launch {
    static let identity = AppIdentity(bundleID: Bundle.main.bundleIdentifier)
    /// A `--snapshot-*` run (a probe or a picture): never a launch energy.sh made, so it never carries a launch id.
    static let snapshotRun: Bool = CommandLine.arguments.contains { (a: String) -> Bool in a.hasPrefix(LaunchCommand.snapshotPrefix) }
    static let plan = LaunchPlan(identity: identity, environment: launchEnvironment)

    /// The environment the plan reads; a snapshot run drops the launch id, so its log lines never pass as a live
    /// launch's evidence.
    static var launchEnvironment: [String: String] {
        var env: [String: String] = ProcessInfo.processInfo.environment
        if snapshotRun { env[LaunchPlan.launchFlag] = nil }
        return env
    }

    /// The energy-test copy's one folder, `build/energy-test` next to its bundle; nil in any other copy.
    static let testFolder: URL? = identity.isEnergyTest ? EnergyTestFolder.url(bundle: Bundle.main.bundleURL) : nil

    /// Where a `--snapshot-*` output may be written: the path as given, or in the energy-test copy only a new or plain
    /// file strictly inside its folder (`EnergyTestFolder.confined`); otherwise nil and nothing is written.
    static func snapshotOutput(_ path: String) -> URL? {
        let url: URL = URL(fileURLWithPath: path)
        guard let folder = testFolder else { return url }
        return EnergyTestFolder.confined(url, to: folder)
    }
}
