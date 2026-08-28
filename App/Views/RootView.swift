import SwiftUI
import FamilyControls

struct RootView: View {
    @EnvironmentObject var session: SessionManager
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            if session.authorization == .approved {
                TabView {
                    HomeView()
                        .tabItem { Label("Focus", systemImage: "moon.stars.fill") }
                    AppsView()
                        .tabItem { Label("Blocked", systemImage: "hand.raised.fill") }
                    ScheduleView()
                        .tabItem { Label("Schedule", systemImage: "clock.fill") }
                    SettingsView()
                        .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                }
            } else {
                OnboardingView()
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { session.refreshAuthorization() }
        }
    }
}
