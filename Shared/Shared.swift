import Foundation
import FamilyControls
import ManagedSettings
import DeviceActivity

/// Identifiers shared between the app and every extension.
/// These must match the App Group + entitlements in project.yml.
enum FL {
    static let appGroup = "group.com.usmlewise.focuslock"

    enum Key {
        static let blocked      = "blockedSelection"
        static let allowed      = "allowedSelection"
        static let sessionStart = "sessionStartDate"
        static let sessionEnd   = "sessionEndDate"
        static let strict       = "strictMode"
        static let scheduleOn   = "scheduleEnabled"
        static let scheduleStart = "scheduleStartMinutes"
        static let scheduleEnd   = "scheduleEndMinutes"
        static let unlockCode   = "emergencyUnlockCode"
        static let sessionsDone = "sessionsCompleted"
    }

    static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroup) ?? .standard
    }
}

extension ManagedSettingsStore.Name {
    /// One named store for the whole app. Named stores can be cleared
    /// independently of anything else the system is managing.
    static let focusLock = Self("focuslock.main")
}

extension DeviceActivityName {
    /// A one-off timed focus session.
    static let session = Self("focuslock.session")
    /// The repeating daily block window.
    static let dailySchedule = Self("focuslock.daily")
}

// MARK: - Persisted state

/// Thin wrapper over the shared App Group defaults. The app writes it,
/// the extensions read it — they cannot talk any other way.
enum SharedState {

    static func selection(for key: String) -> FamilyActivitySelection {
        guard let data = FL.defaults.data(forKey: key),
              let value = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)
        else { return FamilyActivitySelection() }
        return value
    }

    static func setSelection(_ selection: FamilyActivitySelection, for key: String) {
        guard let data = try? JSONEncoder().encode(selection) else { return }
        FL.defaults.set(data, forKey: key)
    }

    /// Apps and categories the user wants shielded.
    static var blocked: FamilyActivitySelection {
        get { selection(for: FL.Key.blocked) }
        set { setSelection(newValue, for: FL.Key.blocked) }
    }

    /// Apps that stay reachable even when their whole category is blocked.
    /// This is how WhatsApp survives a "block all Social" rule.
    static var allowed: FamilyActivitySelection {
        get { selection(for: FL.Key.allowed) }
        set { setSelection(newValue, for: FL.Key.allowed) }
    }

    /// When the running session began. Kept alongside the end date so the
    /// progress ring can be rebuilt after the app is relaunched mid-session.
    static var sessionStart: Date? {
        get {
            let t = FL.defaults.double(forKey: FL.Key.sessionStart)
            return t > 0 ? Date(timeIntervalSince1970: t) : nil
        }
        set { FL.defaults.set(newValue?.timeIntervalSince1970 ?? 0, forKey: FL.Key.sessionStart) }
    }

    /// When the running session unlocks itself. `nil` means no session.
    static var sessionEnd: Date? {
        get {
            let t = FL.defaults.double(forKey: FL.Key.sessionEnd)
            return t > 0 ? Date(timeIntervalSince1970: t) : nil
        }
        set { FL.defaults.set(newValue?.timeIntervalSince1970 ?? 0, forKey: FL.Key.sessionEnd) }
    }

    /// Strict mode removes the Stop button for the duration of the session.
    static var strict: Bool {
        get { FL.defaults.bool(forKey: FL.Key.strict) }
        set { FL.defaults.set(newValue, forKey: FL.Key.strict) }
    }

    static var sessionsCompleted: Int {
        get { FL.defaults.integer(forKey: FL.Key.sessionsDone) }
        set { FL.defaults.set(newValue, forKey: FL.Key.sessionsDone) }
    }

    static var isSessionActive: Bool {
        guard let end = sessionEnd else { return false }
        return end > Date()
    }
}

// MARK: - Shielding

/// The only place that touches `ManagedSettingsStore`.
/// Called from the app when a session starts, and from the
/// DeviceActivityMonitor extension when a scheduled window opens or closes.
enum Blocker {

    static let store = ManagedSettingsStore(named: .focusLock)

    static func apply() {
        let blocked = SharedState.blocked
        let allowed = SharedState.allowed

        // Individually chosen apps — always shielded, no exemptions needed
        // because the user simply doesn't pick WhatsApp here.
        store.shield.applications = blocked.applicationTokens.isEmpty
            ? nil
            : blocked.applicationTokens

        // Whole categories, minus the apps on the always-allowed list.
        // `except:` is what lets "block all Social" still leave WhatsApp open.
        store.shield.applicationCategories = blocked.categoryTokens.isEmpty
            ? nil
            : .specific(blocked.categoryTokens, except: allowed.applicationTokens)

        store.shield.webDomains = blocked.webDomainTokens.isEmpty
            ? nil
            : blocked.webDomainTokens

        store.shield.webDomainCategories = blocked.categoryTokens.isEmpty
            ? nil
            : .specific(blocked.categoryTokens)
    }

    static func clear() {
        store.clearAllSettings()
    }
}
