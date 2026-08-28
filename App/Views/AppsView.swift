import SwiftUI
import FamilyControls

struct AppsView: View {
    @EnvironmentObject var session: SessionManager

    @State private var blockedDraft = FamilyActivitySelection()
    @State private var allowedDraft = FamilyActivitySelection()
    @State private var showBlockedPicker = false
    @State private var showAllowedPicker = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {

                    Card {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Blocked during focus")
                                .font(.headline)
                            Text("Pick Instagram, Facebook, YouTube, TikTok, Snapchat, X — whatever pulls you in. Picking a whole category such as Social blocks everything in it.")
                                .font(.caption).foregroundStyle(Theme.subtle)

                            summary(for: session.blocked)

                            Button {
                                blockedDraft = session.blocked
                                showBlockedPicker = true
                            } label: {
                                Label("Choose apps", systemImage: "hand.raised.fill")
                                    .font(.subheadline.weight(.semibold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 13)
                                    .background(Theme.accent, in: Capsule())
                                    .foregroundStyle(.black)
                            }
                        }
                    }

                    Card {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Always allowed")
                                .font(.headline)
                            Text("These stay open even when you block their whole category. Put WhatsApp, Phone, Maps and anything you genuinely need here.")
                                .font(.caption).foregroundStyle(Theme.subtle)

                            summary(for: session.allowed)

                            Button {
                                allowedDraft = session.allowed
                                showAllowedPicker = true
                            } label: {
                                Label("Choose essentials", systemImage: "checkmark.shield.fill")
                                    .font(.subheadline.weight(.semibold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 13)
                                    .background(Theme.card, in: Capsule())
                                    .overlay(Capsule().stroke(Color.white.opacity(0.15)))
                            }
                        }
                    }

                    Card {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Why you pick apps by hand", systemImage: "info.circle")
                                .font(.subheadline.weight(.semibold))
                            Text("Apple never tells an app which other apps you have installed. The picker above runs inside iOS itself, so your app list stays private — which also means Focus Lock cannot pre-tick Instagram for you.")
                                .font(.caption).foregroundStyle(Theme.subtle)
                        }
                    }
                }
                .padding(20)
            }
            .screenBackground()
            .navigationTitle("Blocked")
        }
        .familyActivityPicker(isPresented: $showBlockedPicker, selection: $blockedDraft)
        .familyActivityPicker(isPresented: $showAllowedPicker, selection: $allowedDraft)
        .onChange(of: showBlockedPicker) { _, shown in
            if !shown { session.saveBlocked(blockedDraft) }
        }
        .onChange(of: showAllowedPicker) { _, shown in
            if !shown { session.saveAllowed(allowedDraft) }
        }
    }

    private func summary(for selection: FamilyActivitySelection) -> some View {
        let apps = selection.applicationTokens.count
        let cats = selection.categoryTokens.count
        let webs = selection.webDomainTokens.count
        let parts = [
            apps > 0 ? "\(apps) app\(apps == 1 ? "" : "s")" : nil,
            cats > 0 ? "\(cats) categor\(cats == 1 ? "y" : "ies")" : nil,
            webs > 0 ? "\(webs) website\(webs == 1 ? "" : "s")" : nil
        ].compactMap { $0 }

        return Text(parts.isEmpty ? "Nothing selected yet" : parts.joined(separator: " · "))
            .font(.subheadline.weight(.medium))
            .foregroundStyle(parts.isEmpty ? Theme.subtle : Theme.accent)
    }
}
