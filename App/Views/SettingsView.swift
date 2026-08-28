import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var session: SessionManager

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {

                    Card {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("Turn on the Safari blocker", systemImage: "safari.fill")
                                .font(.subheadline.weight(.semibold))
                            Text("Settings › Apps › Safari › Extensions › Focus Lock Reels Blocker.\n\nIt hides Reels, Shorts and Facebook watch feeds on the web and keeps working even when no focus session is running.")
                                .font(.caption).foregroundStyle(Theme.subtle)
                            Button("Open Settings") {
                                if let url = URL(string: UIApplication.openSettingsURLString) {
                                    UIApplication.shared.open(url)
                                }
                            }
                            .font(.subheadline.weight(.semibold))
                        }
                    }

                    Card {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("What this app cannot do", systemImage: "exclamationmark.triangle.fill")
                                .font(.subheadline.weight(.semibold))
                            Text("iOS keeps every app in its own sandbox, so no app — this one included — can reach into Instagram or YouTube and delete the Reels tab. Inside those native apps the only lever Apple gives out is blocking the app as a whole, which is what a focus session does. On the web, the Safari blocker can and does remove the feeds themselves.")
                                .font(.caption).foregroundStyle(Theme.subtle)
                        }
                    }

                    Card {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("Stop yourself deleting the app", systemImage: "lock.shield")
                                .font(.subheadline.weight(.semibold))
                            Text("Removing Focus Lock also removes its blocks. To close that loophole, go to Settings › Screen Time › Content & Privacy Restrictions › App Store, set Deleting Apps to Don't Allow, and put a Screen Time passcode on it that you don't memorise.")
                                .font(.caption).foregroundStyle(Theme.subtle)
                        }
                    }

                    Card {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Focus Lock").font(.subheadline.weight(.semibold))
                            Text("Runs entirely on this device. No account, no analytics, no network calls.")
                                .font(.caption).foregroundStyle(Theme.subtle)
                        }
                    }
                }
                .padding(20)
            }
            .screenBackground()
            .navigationTitle("Settings")
        }
    }
}
