import Foundation
import OceanKit

/// Settings persisted in UserDefaults as tolerant JSON.
final class SettingsStore {
    static let key = "settings.v2"
    /// Posted after a change, for those besides `onChange` that follow a setting (the updater's timers).
    static let didChange = Notification.Name("SettingsStore.didChange")
    private let defaults = UserDefaults.standard
    var onChange: ((_ old: Settings, _ new: Settings) -> Void)?

    private(set) var settings: Settings
    /// False for the snapshots and the what's-new preview: changes stay in memory.
    let persists: Bool

    init() {
        settings = SettingsCodec.decode(defaults.data(forKey: SettingsStore.key))
        persists = true
    }

    /// Settings that are never saved (the snapshots).
    init(transient settings: Settings) {
        self.settings = settings.sanitized()
        persists = false
    }

    /// How this person came to 3.1 (`Arrival.decide`), decided at the first launch of 3.1 and, with `keep`, kept. Call
    /// once at launch, after the hand-over (whose taken-over settings count as an earlier version's).
    static func arrival(keep: Bool = true) -> Arrival {
        let d = UserDefaults.standard
        let stored = d.string(forKey: Arrival.key)
        let a = Arrival.decide(stored: stored, savedSettings: d.data(forKey: SettingsStore.key) != nil,
                               onboarded: d.bool(forKey: OnboardingController.seenKey), handedOver: SharksHandover.happened)
        if keep, stored == nil { d.set(a.rawValue, forKey: Arrival.key) }
        return a
    }

    func update(_ body: (inout Settings) -> Void) {
        let old = settings
        var s = settings
        body(&s)
        s = s.sanitized()
        guard s != old else { return }
        settings = s
        if persists { defaults.set(SettingsCodec.encode(s), forKey: SettingsStore.key) }
        onChange?(old, s)
        NotificationCenter.default.post(name: SettingsStore.didChange, object: self)
    }
}
