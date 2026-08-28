import SwiftUI

struct HomeView: View {
    @EnvironmentObject var session: SessionManager
    @State private var minutes = 45
    @State private var showEscape = false

    private let choices = [15, 25, 45, 60, 90, 120]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    ring
                        .padding(.top, 12)

                    if session.isActive {
                        activeControls
                    } else {
                        idleControls
                    }

                    if let error = session.lastError {
                        Text(error)
                            .font(.footnote)
                            .foregroundStyle(Theme.danger)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    streak
                }
                .padding(20)
            }
            .screenBackground()
            .navigationTitle("Focus Lock")
        }
        .sheet(isPresented: $showEscape) { EscapeHatchView() }
    }

    // MARK: - Ring

    private var ring: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.07), lineWidth: 16)
            Circle()
                .trim(from: 0, to: session.isActive ? session.progress : 0)
                .stroke(Theme.accent, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.9), value: session.progress)

            VStack(spacing: 6) {
                if session.isActive {
                    Text(session.remainingText)
                        .font(.system(size: 42, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                    Text(session.strict ? "Strict — no early exit" : "Focus in progress")
                        .font(.caption)
                        .foregroundStyle(Theme.subtle)
                } else {
                    Text("\(minutes)")
                        .font(.system(size: 56, weight: .semibold, design: .rounded))
                    Text("minutes")
                        .font(.caption)
                        .foregroundStyle(Theme.subtle)
                }
            }
        }
        .frame(width: 240, height: 240)
    }

    // MARK: - Idle

    private var idleControls: some View {
        VStack(spacing: 18) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                ForEach(choices, id: \.self) { value in
                    Button {
                        minutes = value
                    } label: {
                        Text("\(value)m")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                minutes == value ? Theme.accent : Theme.card,
                                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                            )
                            .foregroundStyle(minutes == value ? .black : .white)
                    }
                }
            }

            Card {
                Toggle(isOn: Binding(
                    get: { session.strict },
                    set: { session.setStrict($0) }
                )) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Strict mode").font(.subheadline.weight(.semibold))
                        Text("Removes the Stop button until the timer runs out.")
                            .font(.caption).foregroundStyle(Theme.subtle)
                    }
                }
            }

            Button {
                session.start(minutes: minutes)
            } label: {
                Text(session.hasNothingSelected ? "Choose apps to block first" : "Start focus")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(session.hasNothingSelected ? Theme.card : Theme.accent, in: Capsule())
                    .foregroundStyle(session.hasNothingSelected ? Theme.subtle : .black)
            }
            .disabled(session.hasNothingSelected)
        }
    }

    // MARK: - Active

    private var activeControls: some View {
        VStack(spacing: 14) {
            if session.canStopEarly {
                Button(role: .destructive) {
                    session.stop()
                } label: {
                    Text("End session")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Theme.card, in: Capsule())
                        .foregroundStyle(Theme.danger)
                }
            } else {
                Card {
                    VStack(alignment: .leading, spacing: 6) {
                        Label("Locked until the timer ends", systemImage: "lock.fill")
                            .font(.subheadline.weight(.semibold))
                        Text("You turned on strict mode. If you genuinely need out, there is an escape hatch — it just costs you some typing.")
                            .font(.caption).foregroundStyle(Theme.subtle)
                    }
                }
                Button("Emergency unlock") { showEscape = true }
                    .font(.footnote)
                    .foregroundStyle(Theme.subtle)
            }
        }
    }

    private var streak: some View {
        Card {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Sessions completed").font(.subheadline.weight(.semibold))
                    Text("Counts only sessions you let run to the end.")
                        .font(.caption).foregroundStyle(Theme.subtle)
                }
                Spacer()
                Text("\(SharedState.sessionsCompleted)")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.accent)
            }
        }
    }
}

/// Strict-mode exit. Deliberately tedious: retype a 40-character code.
struct EscapeHatchView: View {
    @EnvironmentObject var session: SessionManager
    @Environment(\.dismiss) private var dismiss
    @State private var code = EscapeHatchView.makeCode()
    @State private var typed = ""

    static func makeCode() -> String {
        let alphabet = Array("abcdefghijkmnpqrstuvwxyz23456789")
        return String((0..<40).map { _ in alphabet.randomElement()! })
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Type this exactly to unlock early.")
                    .font(.subheadline)
                    .foregroundStyle(Theme.subtle)

                Text(code)
                    .font(.system(.body, design: .monospaced))
                    .multilineTextAlignment(.center)
                    .padding(16)
                    .frame(maxWidth: .infinity)
                    .background(Theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .textSelection(.disabled)

                TextField("Type it here", text: $typed, axis: .vertical)
                    .font(.system(.body, design: .monospaced))
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding(16)
                    .background(Theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                Button {
                    session.forceStop()
                    dismiss()
                } label: {
                    Text("Unlock")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(typed == code ? Theme.danger : Theme.card, in: Capsule())
                        .foregroundStyle(typed == code ? .white : Theme.subtle)
                }
                .disabled(typed != code)

                Spacer()
            }
            .padding(20)
            .screenBackground()
            .navigationTitle("Emergency unlock")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
