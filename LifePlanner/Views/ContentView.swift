import SwiftUI

struct ContentView: View {
    @State private var selection: PlannerTab = .today

    private enum PlannerTab: String {
        case today
        case vision
        case habits
        case agenda
        case settings
    }

    var body: some View {
        TabView(selection: $selection) {
            TodayView()
                .tag(PlannerTab.today)
                .tabItem { Label("Aujourd’hui", systemImage: "sparkles") }

            VisionView()
                .tag(PlannerTab.vision)
                .tabItem { Label("Vision", systemImage: "orbit") }

            HabitsView()
                .tag(PlannerTab.habits)
                .tabItem { Label("Habitudes", systemImage: "arrow.triangle.2.circlepath") }

            AgendaView()
                .tag(PlannerTab.agenda)
                .tabItem { Label("Agenda", systemImage: "calendar") }

            SettingsView()
                .tag(PlannerTab.settings)
                .tabItem { Label("Réglages", systemImage: "gearshape") }
        }
        .tint(LifePlannerTheme.cyan)
        .background(LifePlannerTheme.background.ignoresSafeArea())
        .toolbarBackground(LifePlannerTheme.background.opacity(0.96), for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .toolbarColorScheme(.dark, for: .tabBar)
        .preferredColorScheme(.dark)
    }
}
