import SwiftUI
import FamilyControls

struct OnboardingView: View {
    @EnvironmentObject var session: SessionManager
    @State private var requesting = false

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            Image(systemName: "moon.stars.fill")
                .font(.system(size: 64))
                .foregroundStyle(Theme.accent)

            VStack(spacing: 10) {
                Text("Focus Lock")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                Text("Shut the feeds off for a while. WhatsApp and anything else you mark as essential stays open.")
                    .font(.callout)
                    .foregroundStyle(Theme.subtle)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 32)

            Spacer()

            VStack(alignment: .leading, spacing: 16) {
                bullet("lock.shield.fill", "Uses Apple's Screen Time controls",
                       "Nothing leaves your phone and no account is needed.")
                bullet("bolt.slash.fill", "Blocks the whole app, not one tab",
                       "iOS does not let any app edit another app's screens, so Reels are stopped by shielding Instagram itself.")
                bullet("safari.fill", "Reels and Shorts stripped in Safari",
                       "Turn the Focus Lock blocker on in Settings › Apps › Safari › Extensions.")
            }
            .padding(.horizontal, 28)

            Spacer()

            if let error = session.lastError {
                Text(error)
                    .font(.footnote)
                    .foregroundStyle(Theme.danger)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            Button {
                requesting = true
                Task {
                    await session.requestAuthorization()
                    requesting = false
                }
            } label: {
                Text(requesting ? "Waiting…" : "Allow Screen Time access")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Theme.accent, in: Capsule())
                    .foregroundStyle(.black)
            }
            .disabled(requesting)
            .padding(.horizontal, 28)
            .padding(.bottom, 40)
        }
        .screenBackground()
    }

    private func bullet(_ icon: String, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundStyle(Theme.accent)
                .frame(width: 26)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.subheadline.weight(.semibold))
                Text(detail).font(.caption).foregroundStyle(Theme.subtle)
            }
        }
    }
}
