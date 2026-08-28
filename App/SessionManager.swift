import Foundation
import Combine
import FamilyControls
import ManagedSettings
import DeviceActivity

/// DeviceActivity refuses to monitor a window shorter than 15 minutes,
/// so that is the floor for a focus session too.
let kMinimumSessionMinutes = 15

@MainActor
final class SessionManager: ObservableObject {

    @Published var blocked = SharedState.blocked
    @Published var allowed = SharedState.allowed
    @Published var strict  = SharedState.strict
    @Published var sessionEnd: Date? = SharedState.sessionEnd
    @Published var now = Date()
    @Published var authorization: AuthorizationStatus = AuthorizationCenter.shared.authorizationStatus
    @Published var lastError: String?

    private let center = DeviceActivityCenter()
    private var ticker: AnyCancellable?

    init() {
        ticker = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] date in
                guard let self else { return }
                self.now = date
                // A session that ran out while the app was open ends here.
                if let end = self.sessionEnd, end <= date {
                    self.finish()
                }
            }
    }

    // MARK: - Derived state

    var isActive: Bool {
        guard let end = sessionEnd else { return false }
        return end > now
    }

    var remaining: TimeInterval {
        guard let end = sessionEnd else { return 0 }
        return max(0, end.timeIntervalSince(now))
    }

    var remainingText: String {
        let total = Int(remaining.rounded())
        return String(format: "%02d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60)
    }

    /// Progress 0...1 through the current session, for the ring.
    var progress: Double {
        guard let end = sessionEnd, let start = sessionStart else { return 0 }
        let total = end.timeIntervalSince(start)
        guard total > 0 else { return 0 }
        return min(1, max(0, 1 - remaining / total))
    }

    private var sessionStart: Date? {
        get { SharedState.sessionStart }
        set { SharedState.sessionStart = newValue }
    }

    var blockedCount: Int {
        blocked.applicationTokens.count + blocked.categoryTokens.count + blocked.webDomainTokens.count
    }

    var hasNothingSelected: Bool { blockedCount == 0 }

    /// In strict mode the user gave up the right to stop early.
    var canStopEarly: Bool { !strict }

    // MARK: - Authorization

    func requestAuthorization() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            authorization = AuthorizationCenter.shared.authorizationStatus
            lastError = nil
        } catch {
            authorization = AuthorizationCenter.shared.authorizationStatus
            lastError = "Screen Time access was refused. Open Settings › Screen Time and make sure it is turned on, then try again."
        }
    }

    func refreshAuthorization() {
        authorization = AuthorizationCenter.shared.authorizationStatus
    }

    // MARK: - Persistence passthrough

    func saveBlocked(_ selection: FamilyActivitySelection) {
        blocked = selection
        SharedState.blocked = selection
        if isActive { Blocker.apply() }   // live-update a running session
    }

    func saveAllowed(_ selection: FamilyActivitySelection) {
        allowed = selection
        SharedState.allowed = selection
        if isActive { Blocker.apply() }
    }

    func setStrict(_ value: Bool) {
        strict = value
        SharedState.strict = value
    }

    // MARK: - Session control

    func start(minutes: Int) {
        guard !hasNothingSelected else {
            lastError = "Pick at least one app to block first."
            return
        }
        let minutes = max(kMinimumSessionMinutes, minutes)
        let start = Date()
        let end = start.addingTimeInterval(TimeInterval(minutes * 60))

        sessionStart = start
        sessionEnd = end
        SharedState.sessionEnd = end
        SharedState.strict = strict

        Blocker.apply()
        scheduleAutoUnlock(from: start, to: end)
        lastError = nil
    }

    /// Ends the session early. Refused while strict mode is armed.
    func stop() {
        guard canStopEarly else { return }
        finish()
    }

    /// Strict-mode escape hatch, used only after the user retypes the code.
    func forceStop() {
        finish()
    }

    private func finish() {
        let completed = sessionEnd.map { $0 <= Date() } ?? false
        if completed { SharedState.sessionsCompleted += 1 }

        sessionEnd = nil
        sessionStart = nil
        SharedState.sessionEnd = nil
        Blocker.clear()
        center.stopMonitoring([.session])
    }

    /// The in-app timer only runs while the app is alive. This hands the
    /// same deadline to DeviceActivity so the shield still lifts if the
    /// user force-quits the app or reboots the phone.
    private func scheduleAutoUnlock(from start: Date, to end: Date) {
        let cal = Calendar.current
        let schedule = DeviceActivitySchedule(
            intervalStart: cal.dateComponents([.hour, .minute, .second], from: start.addingTimeInterval(1)),
            intervalEnd:   cal.dateComponents([.hour, .minute, .second], from: end),
            repeats: false
        )
        center.stopMonitoring([.session])
        do {
            try center.startMonitoring(.session, during: schedule)
        } catch {
            // Not fatal: the in-app timer above still ends the session.
            lastError = "Background auto-unlock could not be scheduled (\(error.localizedDescription)). The session still ends on time while the app is running."
        }
    }

    // MARK: - Recurring daily window

    func applyDailySchedule(enabled: Bool, startMinutes: Int, endMinutes: Int) {
        FL.defaults.set(enabled, forKey: FL.Key.scheduleOn)
        FL.defaults.set(startMinutes, forKey: FL.Key.scheduleStart)
        FL.defaults.set(endMinutes, forKey: FL.Key.scheduleEnd)

        center.stopMonitoring([.dailySchedule])
        guard enabled else {
            if !isActive { Blocker.clear() }
            return
        }
        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: startMinutes / 60, minute: startMinutes % 60),
            intervalEnd:   DateComponents(hour: endMinutes / 60,   minute: endMinutes % 60),
            repeats: true
        )
        do {
            try center.startMonitoring(.dailySchedule, during: schedule)
            lastError = nil
        } catch {
            lastError = "That schedule was rejected: \(error.localizedDescription). Windows must be at least 15 minutes long."
        }
    }
}
