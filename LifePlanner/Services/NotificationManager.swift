import Foundation
import UserNotifications

@MainActor
final class NotificationManager: ObservableObject {
    @Published private(set) var authorizationStatus: UNAuthorizationStatus = .notDetermined

    private let center: UNUserNotificationCenter
    private static let reminderIdentifier = "life-planner.daily-reminder"

    init(center: UNUserNotificationCenter = .current()) {
        self.center = center
    }

    func refreshStatus() async {
        let settings = await center.notificationSettings()
        authorizationStatus = settings.authorizationStatus
    }

    @discardableResult
    func setDailyReminder(enabled: Bool, at date: Date) async -> Bool {
        guard enabled else {
            center.removePendingNotificationRequests(withIdentifiers: [Self.reminderIdentifier])
            return true
        }

        var settings = await center.notificationSettings()

        if settings.authorizationStatus == .notDetermined {
            do {
                let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
                guard granted else { return false }
            } catch {
                return false
            }
            settings = await center.notificationSettings()
        }

        guard settings.authorizationStatus == .authorized ||
                settings.authorizationStatus == .provisional ||
                settings.authorizationStatus == .ephemeral else {
            return false
        }

        let dateComponents = Calendar.current.dateComponents([.hour, .minute], from: date)
        var triggerComponents = DateComponents()
        triggerComponents.hour = dateComponents.hour
        triggerComponents.minute = dateComponents.minute
        triggerComponents.timeZone = .current

        let content = UNMutableNotificationContent()
        content.title = "Ton point d’équilibre"
        content.body = "Ouvre Life Planner pour choisir ta priorité et souffler un instant."
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerComponents, repeats: true)
        let request = UNNotificationRequest(
            identifier: Self.reminderIdentifier,
            content: content,
            trigger: trigger
        )

        do {
            try await center.add(request)
            await refreshStatus()
            return true
        } catch {
            return false
        }
    }
}
