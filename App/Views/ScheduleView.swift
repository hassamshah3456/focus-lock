import SwiftUI

struct ScheduleView: View {
    @EnvironmentObject var session: SessionManager

    @State private var enabled = FL.defaults.bool(forKey: FL.Key.scheduleOn)
    @State private var start = Date()
    @State private var end = Date()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    Card {
                        Toggle(isOn: $enabled) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Daily block window").font(.subheadline.weight(.semibold))
                                Text("Runs every day on its own, whether or not you open the app.")
                                    .font(.caption).foregroundStyle(Theme.subtle)
                            }
                        }
                    }

                    Card {
                        VStack(spacing: 14) {
                            DatePicker("Starts", selection: $start, displayedComponents: .hourAndMinute)
                            Divider().overlay(Color.white.opacity(0.1))
                            DatePicker("Ends", selection: $end, displayedComponents: .hourAndMinute)
                        }
                        .font(.subheadline)
                    }
                    .opacity(enabled ? 1 : 0.4)
                    .disabled(!enabled)

                    Button {
                        session.applyDailySchedule(
                            enabled: enabled,
                            startMinutes: minutes(from: start),
                            endMinutes: minutes(from: end)
                        )
                    } label: {
                        Text("Save schedule")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Theme.accent, in: Capsule())
                            .foregroundStyle(.black)
                    }

                    if let error = session.lastError {
                        Text(error).font(.footnote).foregroundStyle(Theme.danger)
                    }

                    Card {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Windows must be 15 minutes or longer", systemImage: "clock.badge.exclamationmark")
                                .font(.subheadline.weight(.semibold))
                            Text("That floor comes from iOS, not from this app. An end time earlier than the start time is read as running past midnight.")
                                .font(.caption).foregroundStyle(Theme.subtle)
                        }
                    }
                }
                .padding(20)
            }
            .screenBackground()
            .navigationTitle("Schedule")
        }
        .onAppear(perform: load)
    }

    private func load() {
        let s = FL.defaults.object(forKey: FL.Key.scheduleStart) as? Int ?? 9 * 60
        let e = FL.defaults.object(forKey: FL.Key.scheduleEnd) as? Int ?? 17 * 60
        start = date(fromMinutes: s)
        end = date(fromMinutes: e)
    }

    private func minutes(from date: Date) -> Int {
        let c = Calendar.current.dateComponents([.hour, .minute], from: date)
        return (c.hour ?? 0) * 60 + (c.minute ?? 0)
    }

    private func date(fromMinutes m: Int) -> Date {
        Calendar.current.date(bySettingHour: m / 60, minute: m % 60, second: 0, of: Date()) ?? Date()
    }
}
