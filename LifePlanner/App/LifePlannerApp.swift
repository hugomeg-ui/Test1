import SwiftUI

@main
struct LifePlannerApp: App {
    @StateObject private var store = LifePlannerStore()
    @StateObject private var notifications = NotificationManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .environmentObject(notifications)
                .preferredColorScheme(.dark)
        }
    }
}
