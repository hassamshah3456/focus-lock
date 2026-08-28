import Foundation
import DeviceActivity
import ManagedSettings

/// Runs outside the app. iOS wakes it when a monitored window opens or closes,
/// which is what makes scheduled blocks and auto-unlock survive the app being
/// force-quit or the phone being restarted.
final class DeviceActivityMonitorExtension: DeviceActivityMonitor {

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        Blocker.apply()
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)

        // A timed session ending clears everything and wipes the deadline.
        // If the app was open it will already have done this and nulled the
        // end date, so the non-nil check keeps the tally from double-counting.
        if activity == .session, SharedState.sessionEnd != nil {
            SharedState.sessionEnd = nil
            SharedState.sessionStart = nil
            SharedState.sessionsCompleted += 1
        }

        // Only lift the shield if nothing else still wants it up.
        let sessionStillRunning = SharedState.isSessionActive
        let scheduleRunning = activity != .dailySchedule
            && FL.defaults.bool(forKey: FL.Key.scheduleOn)
            && isInsideDailyWindow()

        if !sessionStillRunning && !scheduleRunning {
            Blocker.clear()
        }
    }

    private func isInsideDailyWindow() -> Bool {
        let start = FL.defaults.integer(forKey: FL.Key.scheduleStart)
        let end = FL.defaults.integer(forKey: FL.Key.scheduleEnd)
        let c = Calendar.current.dateComponents([.hour, .minute], from: Date())
        let now = (c.hour ?? 0) * 60 + (c.minute ?? 0)
        return start <= end ? (now >= start && now < end) : (now >= start || now < end)
    }
}
